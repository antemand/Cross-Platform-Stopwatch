#ifndef STOPWATCHMODEL_H
#define STOPWATCHMODEL_H

#include <QObject>
#include <QElapsedTimer>
#include <QTimer>
#include <QtQmlIntegration/qqmlintegration.h>

/**
 * @brief Pure time-measurement logic.
 *
 * The StopwatchModel owns all state and timing logic for the stopwatch.
 * It deliberately knows nothing about QML, Widgets, or any UI concerns.
 * UI layers must interact with it through signals and the public methods
 * declared here.
 *
 * Implementation notes:
 *  - QElapsedTimer provides monotonic, high-resolution timing.
 *  - QTimer drives UI refresh at a smooth rate (default 33 ms ≈ 30 Hz).
 *  - Elapsed time is stored in milliseconds to avoid floating-point drift.
 */
class StopwatchModel : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("StopwatchModel is exposed through StopwatchController")

    Q_PROPERTY(bool running READ isRunning NOTIFY runningStateChanged)
    Q_PROPERTY(qint64 elapsedMs READ elapsedMilliseconds NOTIFY elapsedTimeChanged)

public:
    /// Update interval for the internal QTimer (in milliseconds).
    static constexpr int kDefaultTickIntervalMs = 33;

    explicit StopwatchModel(QObject *parent = nullptr);
    ~StopwatchModel() override;

    /// Returns true while the stopwatch is actively measuring time.
    bool isRunning() const noexcept;

    /// Returns the accumulated elapsed time in milliseconds.
    qint64 elapsedMilliseconds() const noexcept;

public slots:
    /// Begins (or resumes) time measurement. No-op if already running.
    void start();

    /// Pauses time measurement, preserving accumulated elapsed time.
    void stop();

    /// Stops the stopwatch and clears accumulated time back to 0.
    void reset();

signals:
    /// Emitted whenever the elapsed time changes (during updates, start, reset).
    void elapsedTimeChanged();

    /// Emitted whenever the running state toggles.
    void runningStateChanged();

private slots:
    /// Internal tick that re-emits elapsedTimeChanged while running.
    void onTick();

private:
    bool         m_running {false};
    qint64       m_accumulatedMs {0};
    QElapsedTimer m_timer;
    QTimer       m_updateTimer;
};

#endif // STOPWATCHMODEL_H
