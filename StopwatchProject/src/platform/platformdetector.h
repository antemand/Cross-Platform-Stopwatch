#ifndef PLATFORMDETECTOR_H
#define PLATFORMDETECTOR_H

#include <QObject>
#include <QString>
#include <QtGlobal>
#include <QtQmlIntegration/qqmlintegration.h>

/**
 * @brief Detects the current operating system / deployment target.
 *
 * Wraps the Qt preprocessor macros (Q_OS_WIN, Q_OS_LINUX, Q_OS_ANDROID)
 * into a small, type-safe, runtime-queryable API.
 *
 * The "Embedded" value is used for embedded Linux / automotive systems and
 * is selected at build time via the STOPWATCH_PLATFORM_EMBEDDED macro.
 */
class PlatformDetector
{
    Q_GADGET
    // QML value-type / gadget names must start with a lowercase letter.
    QML_NAMED_ELEMENT(platformDetector)
    QML_UNCREATABLE("PlatformDetector exposes static helpers only")

    Q_PROPERTY(QString name READ nameString CONSTANT)
    Q_PROPERTY(bool isDesktop READ isDesktop CONSTANT)
    Q_PROPERTY(bool isMobile  READ isMobile  CONSTANT)
    Q_PROPERTY(bool isEmbedded READ isEmbedded CONSTANT)

public:
    /// The list of supported platforms.
    enum class Platform {
        Unknown = 0,
        Windows = 1,
        Linux   = 2,
        Android = 3,
        Embedded = 4
    };
    Q_ENUM(Platform)

    /// Returns the current platform.
    static Platform currentPlatform();

    /// Returns a human-readable name (e.g. "Windows", "Android").
    static QString nameString();

    /// Returns true for desktop platforms (Windows / Linux desktop).
    static bool isDesktop();

    /// Returns true for mobile platforms (Android / iOS — Android today).
    static bool isMobile();

    /// Returns true for embedded / automotive targets.
    static bool isEmbedded();

    /// Returns the preferred UI implementation for the current platform.
    /// "qml"     → QQuickPaintedItem analog clock
    /// "widgets" → QWidget analog clock
    static QString preferredUiBackend();
};

#endif // PLATFORMDETECTOR_H
