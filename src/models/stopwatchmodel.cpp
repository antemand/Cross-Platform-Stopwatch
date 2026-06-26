#include "stopwatchmodel.h"

StopwatchModel::StopwatchModel(QObject *parent)
    : QObject(parent)
{
    // The update timer is *not* single-shot; it keeps firing while running.
    m_updateTimer.setTimerType(Qt::PreciseTimer);
    m_updateTimer.setInterval(kDefaultTickIntervalMs);
    connect(&m_updateTimer, &QTimer::timeout, this, &StopwatchModel::onTick);
}

StopwatchModel::~StopwatchModel()
{
    // Defensive: stop the timer to avoid callbacks after destruction.
    if (m_updateTimer.isActive()) {
        m_updateTimer.stop();
    }
}

bool StopwatchModel::isRunning() const noexcept
{
    return m_running;
}

qint64 StopwatchModel::elapsedMilliseconds() const noexcept
{
    if (m_running) {
        return m_accumulatedMs + m_timer.elapsed();
    }
    return m_accumulatedMs;
}

void StopwatchModel::start()
{
    if (m_running) {
        return;
    }
    m_timer.start();
    m_running = true;
    m_updateTimer.start();

    emit runningStateChanged();
    emit elapsedTimeChanged();
}

void StopwatchModel::stop()
{
    if (!m_running) {
        return;
    }
    // Capture the time the timer has accumulated since the last start.
    m_accumulatedMs += m_timer.elapsed();
    m_running = false;
    m_updateTimer.stop();

    emit runningStateChanged();
    emit elapsedTimeChanged();
}

void StopwatchModel::reset()
{
    const bool wasRunning = m_running;

    if (m_running) {
        m_updateTimer.stop();
    }
    m_running = false;
    m_accumulatedMs = 0;
    m_timer.invalidate();

    emit runningStateChanged();
    emit elapsedTimeChanged();
    Q_UNUSED(wasRunning);
}

void StopwatchModel::onTick()
{
    // Cheap, signal-only tick so QML and Widgets can repaint smoothly.
    emit elapsedTimeChanged();
}
