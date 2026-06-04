#include "platformdetector.h"

#include <QString>

// An embedded / automotive build is signalled at compile time, e.g.
//   cmake -DSTOPWATCH_PLATFORM_EMBEDDED=ON
#if defined(STOPWATCH_PLATFORM_EMBEDDED)
#  define STOPWATCH_TARGET_EMBEDDED 1
#endif

PlatformDetector::Platform PlatformDetector::currentPlatform()
{
#if defined(Q_OS_ANDROID)
    return Platform::Android;
#elif defined(Q_OS_WIN)
    return Platform::Windows;
#elif defined(Q_OS_LINUX)
#  if defined(STOPWATCH_TARGET_EMBEDDED)
    return Platform::Embedded;
#  else
    return Platform::Linux;
#  endif
#else
    return Platform::Unknown;
#endif
}

QString PlatformDetector::nameString()
{
    switch (currentPlatform()) {
    case Platform::Windows:  return QStringLiteral("Windows");
    case Platform::Linux:    return QStringLiteral("Linux");
    case Platform::Android:  return QStringLiteral("Android");
    case Platform::Embedded: return QStringLiteral("Embedded / Automotive");
    case Platform::Unknown:
    default:                 return QStringLiteral("Unknown");
    }
}

bool PlatformDetector::isDesktop()
{
    const auto p = currentPlatform();
    return p == Platform::Windows || p == Platform::Linux;
}

bool PlatformDetector::isMobile()
{
    return currentPlatform() == Platform::Android;
}

bool PlatformDetector::isEmbedded()
{
    return currentPlatform() == Platform::Embedded;
}

QString PlatformDetector::preferredUiBackend()
{
    // Desktop-class systems get the QWidget clock; mobile / embedded get
    // the QML clock. This can be overridden by main() for hybrid builds.
    return isDesktop() ? QStringLiteral("widgets")
                       : QStringLiteral("qml");
}
