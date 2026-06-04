#ifndef STOPWATCHCONTROLLER_H
#define STOPWATCHCONTROLLER_H

#include <QObject>
#include <QString>
#include <QtQmlIntegration/qqmlintegration.h>

class StopwatchModel;

/**
 * @brief Bridge between the StopwatchModel and the UI layers.
 *
 * StopwatchController exposes a QML-friendly façade around the model:
 *  - Properties that auto-notify QML (timeString, running, elapsedMs).
 *  - Q_INVOKABLE methods callable directly from QML.
 *  - Pre-formatted time string in HH:MM:SS.mmm.
 *
 * The controller is the single point of contact between UI and business
 * logic. It does not perform any timing on its own — it delegates to the
 * model.
 *
 * The class is registered as a QML element type for type-safe
 * QML<->C++ interop. It is exposed to QML at runtime via the
 * `stopwatch` context property (set in main.cpp), so QML code
 * accesses it as `stopwatch.start()` / `stopwatch.timeString`.
 */
class StopwatchController : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("StopwatchController is created in C++ and exposed "
                    "to QML as the 'stopwatch' context property")

    Q_PROPERTY(QString timeString READ timeString NOTIFY timeChanged)
    Q_PROPERTY(bool    running    READ running    NOTIFY runningChanged)
    Q_PROPERTY(qint64  elapsedMs  READ elapsedMs  NOTIFY timeChanged)

public:
    explicit StopwatchController(StopwatchModel *model, QObject *parent = nullptr);
    ~StopwatchController() override;

    /// Returns the elapsed time formatted as "HH:MM:SS.mmm".
    QString timeString() const;

    /// Returns true while the stopwatch is running.
    bool running() const;

    /// Returns the elapsed time in milliseconds.
    qint64 elapsedMs() const;

    /// Provides direct access to the underlying model (for testing / Widgets).
    StopwatchModel *model() const noexcept;

public slots:
    void start();
    void stop();
    void reset();

    /// Convenience: toggle between running and stopped.
    void toggle();

signals:
    void timeChanged();
    void runningChanged();

private:
    StopwatchModel *m_model {nullptr};
};

#endif // STOPWATCHCONTROLLER_H
