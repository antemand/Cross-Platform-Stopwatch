cmake_minimum_required(VERSION 3.21)

project(Stopwatch
    VERSION 1.0.0
    DESCRIPTION "Cross-Platform Stopwatch built with Qt 6, C++17, QML and Widgets"
    LANGUAGES CXX
)

# ---------------------------------------------------------------------------
# Global C++ settings
# ---------------------------------------------------------------------------
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

# Ensure out-of-source builds
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_BINARY_DIR)
    message(FATAL_ERROR "In-source builds are not allowed. Use -B <build-dir>.")
endif()

# ---------------------------------------------------------------------------
# Find Qt 6
#
# IMPORTANT: This is the ONLY Qt-related path discovery in the project.
# The location of Qt is whatever the active Qt6 toolchain file
# (CMAKE_PREFIX_PATH / Qt6_DIR) provides.
# ---------------------------------------------------------------------------
find_package(Qt6 6.5 REQUIRED COMPONENTS
    Core
    Gui
    Widgets
    Quick
    QuickControls2
    Qml
    Test
)

qt_standard_project_setup(REQUIRES 6.5)

# Suppress QTP0004 warning: relative QML imports ("pages", "components", "themes")
# in Main.qml are intentional and do not need separate qmldir files.
if(COMMAND qt_policy)
    qt_policy(SET QTP0004 OLD)
endif()

# Option to include the QWidget-based analog clock.
# Disable on QML-only targets (mobile / embedded) to avoid dead code.
option(BUILD_WIDGET_CLOCK "Build QWidget-based analog clock" ON)

# ---------------------------------------------------------------------------
# Sources / headers
# ---------------------------------------------------------------------------
set(STOPWATCH_MODEL_SOURCES
    src/models/stopwatchmodel.h
    src/models/stopwatchmodel.cpp
)

set(STOPWATCH_CONTROLLER_SOURCES
    src/controllers/stopwatchcontroller.h
    src/controllers/stopwatchcontroller.cpp
)

set(STOPWATCH_PLATFORM_SOURCES
    src/platform/platformdetector.h
    src/platform/platformdetector.cpp
)

set(STOPWATCH_WIDGET_SOURCES
    src/widgets/analogclockwidget.h
    src/widgets/analogclockwidget.cpp
)

set(STOPWATCH_QML_ITEM_SOURCES
    src/qmlitems/analogclockqml.h
    src/qmlitems/analogclockqml.cpp
)

# ---------------------------------------------------------------------------
# Stopwatch executable
# ---------------------------------------------------------------------------
qt_add_executable(Stopwatch
    src/main.cpp
    ${STOPWATCH_MODEL_SOURCES}
    ${STOPWATCH_CONTROLLER_SOURCES}
    ${STOPWATCH_PLATFORM_SOURCES}
    ${STOPWATCH_QML_ITEM_SOURCES}
)

# Only include widget sources when BUILD_WIDGET_CLOCK is enabled.
if(BUILD_WIDGET_CLOCK)
    target_sources(Stopwatch PRIVATE ${STOPWATCH_WIDGET_SOURCES})
endif()

# ---------------------------------------------------------------------------
# QML module
# C++ headers with QML_ELEMENT classes are listed in SOURCES so the
# auto-generated qmltyperegistrations.cpp can resolve them.
# ---------------------------------------------------------------------------
set(STOPWATCH_QML_FILES
    qml/Main.qml
    qml/pages/StopwatchPage.qml
    qml/pages/SettingsPage.qml
    qml/components/DigitalDisplay.qml
    qml/components/ControlPanel.qml
    qml/components/StartButton.qml
    qml/components/StopButton.qml
    qml/components/ResetButton.qml
    qml/themes/DarkTheme.qml
    qml/themes/LightTheme.qml
)

qt_add_qml_module(Stopwatch
    URI Stopwatch
    VERSION 1.0
    QML_FILES ${STOPWATCH_QML_FILES}
    SOURCES
        src/models/stopwatchmodel.h
        src/models/stopwatchmodel.cpp
        src/controllers/stopwatchcontroller.h
        src/controllers/stopwatchcontroller.cpp
        src/platform/platformdetector.h
        src/platform/platformdetector.cpp
        src/qmlitems/analogclockqml.h
        src/qmlitems/analogclockqml.cpp
    RESOURCES
        resources/icons/play.svg
        resources/icons/stop.svg
        resources/icons/reset.svg
        resources/icons/clock.svg
)

# ---------------------------------------------------------------------------
# Link libraries
# ---------------------------------------------------------------------------
target_link_libraries(Stopwatch PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Qml
)

# Qt6::Widgets is only needed when the widget clock is enabled.
if(BUILD_WIDGET_CLOCK)
    target_link_libraries(Stopwatch PRIVATE Qt6::Widgets)
endif()

# ---------------------------------------------------------------------------
# Include directories
# ---------------------------------------------------------------------------
target_include_directories(Stopwatch PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
    ${CMAKE_CURRENT_SOURCE_DIR}/src/models
    ${CMAKE_CURRENT_SOURCE_DIR}/src/controllers
    ${CMAKE_CURRENT_SOURCE_DIR}/src/platform
    ${CMAKE_CURRENT_SOURCE_DIR}/src/widgets
    ${CMAKE_CURRENT_SOURCE_DIR}/src/qmlitems
)

# ---------------------------------------------------------------------------
# Platform configuration
# ---------------------------------------------------------------------------
if(WIN32)
    message(STATUS "Configuring for Windows (MSVC / MinGW)")
elseif(UNIX AND NOT APPLE)
    message(STATUS "Configuring for Linux (GCC / Clang)")
elseif(APPLE)
    message(STATUS "Configuring for macOS")
endif()

if(ANDROID)
    set_target_properties(Stopwatch PROPERTIES
        QT_ANDROID_PACKAGE_NAME "com.example.stopwatch"
        QT_ANDROID_APP_NAME "Stopwatch"
    )
endif()

# ---------------------------------------------------------------------------
# Install rules
#
# Goal: produce a self-contained folder that can be double-clicked
# (or zipped + shipped) on BOTH Windows and Linux. Layout:
#
# Windows:
#   <prefix>/Stopwatch(.exe)         <- executable
#   <prefix>/*.dll | *.so            <- Qt runtime libraries
#   <prefix>/qml/...                 <- QML modules
#   <prefix>/plugins/platforms/...   <- Qt platform plugin
#   <prefix>/plugins/...             <- other Qt plugins
#
# Linux:
#   <prefix>/bin/Stopwatch           <- executable
#   <prefix>/lib/...                 <- Qt runtime libraries
#   <prefix>/qml/...                 <- QML modules
#   <prefix>/plugins/platforms/...   <- Qt platform plugin
# ---------------------------------------------------------------------------
include(GNUInstallDirs)

if(WIN32)
    set(STOPWATCH_INSTALL_BINDIR .)
else()
    set(STOPWATCH_INSTALL_BINDIR bin)
endif()

install(TARGETS Stopwatch
    RUNTIME DESTINATION ${STOPWATCH_INSTALL_BINDIR}
    BUNDLE  DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
)

# ---------------------------------------------------------------------------
# Qt 6 modern deployment (REQUIRED for QML + plugin correctness)
#
# This generates an install script that copies every Qt runtime DLL/SO,
# every required QML import (QtQuick, QtQuick.Controls, etc.),
# every required Qt plugin (platforms, imageformats, ...), and a qt.conf
# next to the installed binary.
# ---------------------------------------------------------------------------
include(Qt6DeploySupport OPTIONAL RESULT_VARIABLE _stopwatch_deploy_support)

if(_stopwatch_deploy_support)
    qt_generate_deploy_app_script(
        TARGET Stopwatch
        OUTPUT_SCRIPT deploy_script
        NO_UNSUPPORTED_PLATFORM_ERROR
        NO_TRANSLATIONS
    )
    install(SCRIPT ${deploy_script})
    message(STATUS "Qt6DeploySupport: enabled (modern install-time deployment).")
else()
    if(COMMAND qt_generate_deploy_qml_app_script)
        qt_generate_deploy_qml_app_script(
            TARGET Stopwatch
            OUTPUT_SCRIPT deploy_script
            NO_UNSUPPORTED_PLATFORM_ERROR
            NO_TRANSLATIONS
        )
        install(SCRIPT ${deploy_script})
        message(STATUS "Qt6DeploySupport: not found, using legacy qt_generate_deploy_qml_app_script.")
    else()
        message(WARNING
            "Qt6 deployment tooling not found. After `cmake --install`, "
            "you will need to run windeployqt (Windows) or linuxdeployqt "
            "(Linux) manually to copy the Qt runtime next to the binary."
        )
    endif()
endif()

# ---------------------------------------------------------------------------
# Double-click distributable targets
#
#   cmake --build . --target deploy_windows
#       -> runs cmake --install + windeployqt and assembles
#          build/install/windows/...
#
#   cmake --build . --target appimage
#       -> runs packaging/linux/make_appimage.sh and produces
#          build/install/linux/Stopwatch.AppImage
# ---------------------------------------------------------------------------
set(STOPWATCH_DEPLOY_ROOT "${CMAKE_BINARY_DIR}/install")

if(WIN32)
    set(STOPWATCH_DEPLOY_DIR "${STOPWATCH_DEPLOY_ROOT}/windows")
elseif(UNIX AND NOT APPLE)
    set(STOPWATCH_DEPLOY_DIR "${STOPWATCH_DEPLOY_ROOT}/linux")
else()
    set(STOPWATCH_DEPLOY_DIR "${STOPWATCH_DEPLOY_ROOT}/other")
endif()

# --- Windows double-click deploy folder ------------------------------------
if(WIN32)
    # Locate windeployqt dynamically from the active Qt6 toolchain.
    get_target_property(_qt6_qmake_loc Qt6::qmake IMPORTED_LOCATION)
    get_filename_component(_qt6_bin_dir "${_qt6_qmake_loc}" DIRECTORY)
    get_filename_component(_qt6_prefix   "${_qt6_bin_dir}" DIRECTORY)
    set(_windeployqt_exe "${_qt6_bin_dir}/windeployqt.exe")

    add_custom_target(deploy_windows
        COMMAND
            ${CMAKE_COMMAND} -E remove_directory
                "${STOPWATCH_DEPLOY_DIR}"
        COMMAND
            ${CMAKE_COMMAND} -E make_directory
                "${STOPWATCH_DEPLOY_DIR}"
        COMMAND
            ${CMAKE_COMMAND} --install . --prefix "${STOPWATCH_DEPLOY_DIR}"
        COMMAND
            "${_windeployqt_exe}"
                --dir "${STOPWATCH_DEPLOY_DIR}"
                --qmldir "${CMAKE_SOURCE_DIR}/qml"
                --no-translations
                --no-system-d3d-compiler
                --no-opengl-sw
                "${STOPWATCH_DEPLOY_DIR}/Stopwatch.exe"
        WORKING_DIRECTORY "${CMAKE_BINARY_DIR}"
        COMMENT "Deploying Stopwatch to ${STOPWATCH_DEPLOY_DIR} (Qt deploy + windeployqt)"
        VERBATIM
    )

    if(NOT TARGET deploy)
        add_custom_target(deploy
            COMMAND ${CMAKE_COMMAND} --build "${CMAKE_BINARY_DIR}" --target deploy_windows
            COMMENT "Building platform-specific deploy bundle"
        )
    endif()
endif()

# --- Linux AppImage --------------------------------------------------------
option(BUILD_APPIMAGE "Build a portable AppImage on Linux (requires linuxdeployqt + appimagetool in PATH)" ON)

if(UNIX AND NOT APPLE AND BUILD_APPIMAGE)
    set(_appimage_script "${CMAKE_SOURCE_DIR}/packaging/linux/make_appimage.sh")

    add_custom_target(appimage
        COMMAND
            ${CMAKE_COMMAND} -E make_directory "${STOPWATCH_DEPLOY_ROOT}/linux"
        COMMAND
            ${CMAKE_COMMAND} --install . --prefix "${STOPWATCH_DEPLOY_DIR}"
        COMMAND
            ${CMAKE_COMMAND} -E env
                STOPWATCH_SOURCE_DIR="${CMAKE_SOURCE_DIR}"
                STOPWATCH_BUILD_DIR="${CMAKE_BINARY_DIR}"
                STOPWATCH_APPIMAGE_OUTPUT="${STOPWATCH_DEPLOY_DIR}/Stopwatch.AppImage"
                bash "${_appimage_script}"
        WORKING_DIRECTORY "${CMAKE_BINARY_DIR}"
        COMMENT "Building AppImage into ${STOPWATCH_DEPLOY_DIR}/Stopwatch.AppImage"
        VERBATIM
    )

    if(NOT TARGET deploy)
        add_custom_target(deploy
            COMMAND ${CMAKE_COMMAND} --build "${CMAKE_BINARY_DIR}" --target appimage
            COMMENT "Building platform-specific deploy bundle"
        )
    endif()
endif()

# ---------------------------------------------------------------------------
# Tests
# ---------------------------------------------------------------------------
enable_testing()
add_subdirectory(tests)