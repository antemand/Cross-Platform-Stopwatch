// main.cpp
// -------------------------------------------------------------------------
// Entry point for the Cross-Platform Stopwatch.
//
// On desktop-class platforms (Windows, Linux desktop) the application
// starts a QApplication so it can host both QWidget and QML content.
// On mobile / embedded platforms (Android, Embedded Linux) the
// application is built with QGuiApplication + QML only (Widgets are
// not available on those targets in this project).
// -------------------------------------------------------------------------

#include "controllers/stopwatchcontroller.h"
#include "models/stopwatchmodel.h"
#include "platform/platformdetector.h"
#include "qmlitems/analogclockqml.h"

#include <QCoreApplication>
#include <QGuiApplication>
#include <QApplication>
#include <QVariant>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QSurfaceFormat>
#include <QTimer>
#include <QtQml>

#include <memory>

#if defined(Q_OS_ANDROID) || defined(STOPWATCH_PLATFORM_EMBEDDED)
using StopwatchApp = QGuiApplication;
#else
using StopwatchApp = QApplication;
#endif

// -------------------------------------------------------------------------
// Bridge the StopwatchController into QML as a context property.
// On desktop we also wire up the QWidget analog clock; on mobile the
// QML clock is sufficient.
// -------------------------------------------------------------------------
int main(int argc, char *argv[])
{
    // High-DPI scaling is enabled by default in Qt 6; nothing extra needed.

    StopwatchApp app(argc, argv);

    QCoreApplication::setOrganizationName(QStringLiteral("StopwatchProject"));
    QCoreApplication::setOrganizationDomain(QStringLiteral("stopwatchproject.example"));
    QCoreApplication::setApplicationName(QStringLiteral("Stopwatch"));
    QCoreApplication::setApplicationVersion(QStringLiteral("1.0.0"));

    // Use a modern Quick Controls style that adapts to light/dark themes.
    QQuickStyle::setStyle(QStringLiteral("Fusion"));

    // ---- Backend (Model + Controller) ----
    auto *model      = new StopwatchModel(&app);
    auto *controller = new StopwatchController(model, &app);

    // ---- QML engine ----
    QQmlApplicationEngine engine;

    // Expose the controller as a context property so QML can use
    // `stopwatch.start()`, `stopwatch.timeString`, etc.
    engine.rootContext()->setContextProperty(QStringLiteral("stopwatch"), controller);

    // Expose platform info to QML for adaptive layout decisions.
    engine.rootContext()->setContextProperty(
        QStringLiteral("platformInfo"),
        QVariant::fromValue(PlatformDetector::currentPlatform()));

    engine.loadFromModule(QStringLiteral("Stopwatch"), QStringLiteral("Main"));

    if (engine.rootObjects().isEmpty()) {
        return -1;
    }

    return app.exec();
}
