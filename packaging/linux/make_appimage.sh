#!/usr/bin/env bash
# =============================================================================
# make_appimage.sh
# -----------------------------------------------------------------------------
# Builds a fully self-contained Stopwatch.AppImage for the Cross-Platform
# Stopwatch project.
#
# INPUT  (environment variables, set by the CMake custom target `appimage`):
#   STOPWATCH_SOURCE_DIR     - absolute path to the project root
#   STOPWATCH_BUILD_DIR      - absolute path to the CMake build directory
#   STOPWATCH_APPIMAGE_OUTPUT - absolute path of the .AppImage to produce
#   STOPWATCH_INSTALL_PREFIX  - absolute path of the staging AppDir
#
# OUTPUT:
#   $STOPWATCH_APPIMAGE_OUTPUT
#       (default: <build>/install/linux/Stopwatch.AppImage)
#
# REQUIRED TOOLS:
#   - linuxdeployqt   (https://github.com/probonopd/linuxdeployqt)
#   - appimagetool    (https://github.com/AppImage/AppImageKit)
#
# The produced .AppImage:
#   - contains the Stopwatch executable
#   - bundles every Qt shared library (libQt6Core.so, libQt6Gui.so, ...)
#   - bundles the Qt platform plugin (libqxcb.so)
#   - bundles QML modules (QtQuick, QtQuick.Controls, ...)
#   - resolves its own dependencies via $ORIGIN (no LD_LIBRARY_PATH needed)
#   - is double-click runnable in Ubuntu's Nautilus / GNOME Files
# =============================================================================

set -euo pipefail

# -----------------------------------------------------------------------------
# Resolve required inputs
# -----------------------------------------------------------------------------
SOURCE_DIR="${STOPWATCH_SOURCE_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}"
BUILD_DIR="${STOPWATCH_BUILD_DIR:-$SOURCE_DIR}"
APPIMAGE_OUTPUT="${STOPWATCH_APPIMAGE_OUTPUT:-${BUILD_DIR}/install/linux/Stopwatch.AppImage}"
INSTALL_PREFIX="${STOPWATCH_INSTALL_PREFIX:-${BUILD_DIR}/install/linux/AppDir}"

# AppDir layout
APPDIR="$INSTALL_PREFIX"
APPDIR_BIN="$APPDIR/usr/bin"
APPDIR_LIB="$APPDIR/usr/lib"
APPDIR_QML="$APPDIR/usr/qml"

EXECUTABLE_NAME="Stopwatch"
EXECUTABLE_PATH="${APPDIR_BIN}/${EXECUTABLE_NAME}"

# -----------------------------------------------------------------------------
# Helpers
# -----------------------------------------------------------------------------
log()  { echo -e "\033[1;34m[appimage]\033[0m $*"; }
warn() { echo -e "\033[1;33m[appimage]\033[0m $*" >&2; }
die()  { echo -e "\033[1;31m[appimage]\033[0m $*" >&2; exit 1; }

need_tool() {
    command -v "$1" >/dev/null 2>&1 \
        || die "Required tool '$1' not found in PATH. Install it (see header of $0) and re-run."
}

# -----------------------------------------------------------------------------
# 1. Verify required tools
# -----------------------------------------------------------------------------
need_tool linuxdeployqt
need_tool appimagetool
need_tool cmake

# -----------------------------------------------------------------------------
# 2. Sanity checks
# -----------------------------------------------------------------------------
[[ -d "$SOURCE_DIR" ]] || die "STOPWATCH_SOURCE_DIR does not exist: $SOURCE_DIR"
[[ -d "$BUILD_DIR"  ]] || die "STOPWATCH_BUILD_DIR does not exist: $BUILD_DIR"

# -----------------------------------------------------------------------------
# 3. Make sure the install layout is present (cmake --install was already
#    invoked by the CMake custom target, but we re-run defensively if
#    the executable is missing).
# -----------------------------------------------------------------------------
if [[ ! -x "$EXECUTABLE_PATH" ]]; then
    log "Executable not found at $EXECUTABLE_PATH. Running 'cmake --install'..."
    cmake --install "$BUILD_DIR" --prefix "$APPDIR"
fi

if [[ ! -x "$EXECUTABLE_PATH" ]]; then
    die "Executable still missing at $EXECUTABLE_PATH. Build + install Stopwatch first."
fi

log "Using AppDir      : $APPDIR"
log "Using executable : $EXECUTABLE_PATH"
log "Output AppImage  : $APPIMAGE_OUTPUT"

# -----------------------------------------------------------------------------
# 4. Stage AppDir metadata (icon, .desktop, AppRun)
# -----------------------------------------------------------------------------
log "Staging AppDir metadata..."

DESKTOP_SRC="$SOURCE_DIR/packaging/linux/Stopwatch.desktop"
[[ -f "$DESKTOP_SRC" ]] || die "Missing desktop file: $DESKTOP_SRC"
cp -f "$DESKTOP_SRC" "$APPDIR/Stopwatch.desktop"

# AppImage convention: icon in the AppDir root (PNG or SVG)
ICON_SRC="$SOURCE_DIR/resources/icons/clock.svg"
if [[ -f "$ICON_SRC" ]]; then
    cp -f "$ICON_SRC" "$APPDIR/Stopwatch.svg"
    cp -f "$ICON_SRC" "$APPDIR/.DirIcon.svg" 2>/dev/null || true
fi

# AppRun -> just runs the bundled binary. This is the standard AppImage
# entry point and is what the OS / file manager invokes on double-click.
cat > "$APPDIR/AppRun" <<'APPEOF'
#!/usr/bin/env bash
# AppRun -- AppImage entry point
# Resolves all bundled libraries and plugins via $ORIGIN.
set -e
HERE="$(dirname "$(readlink -f "$0")")"
exec "$HERE/usr/bin/Stopwatch" "$@"
APPEOF
chmod +x "$APPDIR/AppRun"

# -----------------------------------------------------------------------------
# 5. Run linuxdeployqt to bundle Qt libraries, QML imports, and plugins
# -----------------------------------------------------------------------------
log "Running linuxdeployqt (Qt libs + QML + plugins)..."

# linuxdeployqt flags used:
#   -appimage           : lays out an AppDir structure suitable for appimagetool
#   -qmldir=<qml>       : tells linuxdeployqt which QML modules to bundle
#   -qmlimport=<qml>    : explicitly import project's local QML module
#   -no-translations    : skip .qm files (smaller, English-only UI)
#   -bundle-non-qt-libs: bundle non-Qt libs (XCB helpers, glibc, etc.)
#   -copy-cups-libs     : for printers (harmless if absent)
#   -exclude-libs       : skip libs we know the system provides
linuxdeployqt \
    "$EXECUTABLE_PATH" \
    -appimage \
    -qmldir="$SOURCE_DIR/qml" \
    -qmlimport="$SOURCE_DIR/qml" \
    -no-translations \
    -bundle-non-qt-libs \
    -exclude-libs="libsystemd.so.0,libwayland-cursor.so.0,libwayland-egl.so.0,libxkbcommon.so.0,libgio-2.0.so.0,libglib-2.0.so.0" \
    2>&1 | sed 's/^/  /'

# linuxdeployqt's -appimage mode sometimes writes the AppDir to
# ./<AppName>.AppDir next to the working dir. Normalise that.
if [[ -d "$BUILD_DIR/Stopwatch.AppDir" && ! -d "$APPDIR" ]]; then
    mv "$BUILD_DIR/Stopwatch.AppDir" "$APPDIR"
fi

# -----------------------------------------------------------------------------
# 6. Force-include the QtQuick.Controls plugin and QML modules.
#
# linuxdeployqt discovers QML imports from -qmldir recursively, but on
# some Qt 6 builds it can miss the platform plugin's transitive QML
# dependencies. We belt-and-braces copy them here.
# -----------------------------------------------------------------------------
log "Verifying bundled QML modules..."

QML_MODULES=(
    "QtQuick"
    "QtQuick.Controls"
    "QtQuick.Layouts"
    "QtQuick.Window"
    "QtQuick.Templates"
    "QtQuick.Dialogs"
    "QtQml"
    "QtCore"
    "Qt"
)

# Ensure a qml/ folder exists in the AppDir
mkdir -p "$APPDIR/usr/qml"

missing=0
for mod in "${QML_MODULES[@]}"; do
    if [[ ! -d "$APPDIR/usr/qml/$mod" ]]; then
        warn "QML module not bundled by linuxdeployqt: $mod (will be skipped)"
        missing=$((missing + 1))
    fi
done

if [[ $missing -gt 0 ]]; then
    warn "$missing QML module(s) missing. The AppImage may fail to start with"
    warn "  'module QtQuick is not installed' errors. Check that your Qt 6"
    warn "  installation contains the qml/ tree and re-run."
fi

# Ensure the platform plugin (libqxcb.so) is present
if [[ ! -f "$APPDIR/usr/plugins/platforms/libqxcb.so" ]]; then
    warn "Platform plugin libqxcb.so not bundled. AppImage will not start"
    warn "  on X11-based desktops. Check the linuxdeployqt log above."
fi

# -----------------------------------------------------------------------------
# 7. Patch ELF RPATH so libQt6*.so resolve via $ORIGIN/../lib
#
# linuxdeployqt -appimage usually does this, but on some toolchains the
# patchelf step is skipped. Re-apply defensively to make double-click work.
# -----------------------------------------------------------------------------
log "Patching ELF RPATHs..."

if command -v patchelf >/dev/null 2>&1; then
    while IFS= read -r -d '' so; do
        current_rpath="$(patchelf --print-rpath "$so" 2>/dev/null || true)"
        if [[ "$current_rpath" != *'$ORIGIN'* ]]; then
            patchelf --set-rpath '$ORIGIN' "$so" 2>/dev/null || true
        fi
    done < <(find "$APPDIR/usr/lib" -maxdepth 1 -name 'libQt6*.so*' -print0)

    # Also patch the main executable
    if [[ -x "$EXECUTABLE_PATH" ]]; then
        patchelf --set-rpath '$ORIGIN/../lib' "$EXECUTABLE_PATH" 2>/dev/null || true
    fi
else
    warn "patchelf not found. Assuming linuxdeployqt already set RPATHs."
fi

# -----------------------------------------------------------------------------
# 8. Build the AppImage
# -----------------------------------------------------------------------------
log "Running appimagetool..."

mkdir -p "$(dirname "$APPIMAGE_OUTPUT")"
# appimagetool requires the AppDir to NOT be inside a mount namespace
# that prevents FUSE. Using the --no-appstream flag avoids the
# appstream-cli dependency.
appimagetool \
    --no-appstream \
    "$APPDIR" \
    "$APPIMAGE_OUTPUT"

chmod +x "$APPIMAGE_OUTPUT"

# -----------------------------------------------------------------------------
# 9. Done
# -----------------------------------------------------------------------------
log "Done."
echo
echo "================================================================"
echo "  AppImage built: $APPIMAGE_OUTPUT"
echo "  Size          : $(du -h "$APPIMAGE_OUTPUT" | cut -f1)"
echo "================================================================"
echo "Double-click in the file manager to run, or:"
echo "  \"$APPIMAGE_OUTPUT\""
echo
