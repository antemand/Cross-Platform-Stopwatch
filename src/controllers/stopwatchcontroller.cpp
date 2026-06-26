#include "stopwatchcontroller.h"
#include "models/stopwatchmodel.h"

#include <QString>
#include <QTime>

StopwatchController::StopwatchController(StopwatchModel *model, QObject *parent)
    : QObject(parent)
    , m_model(model)
{
    // Re-emit model signals as controller signals so QML can bind once.
    if (m_model) {
        connect(m_model, &StopwatchModel::elapsedTimeChanged,
                this, &StopwatchController::timeChanged);
        connect(m_model, &StopwatchModel::runningStateChanged,
                this, &StopwatchController::runningChanged);
    }
}

StopwatchController::~StopwatchController() = default;

QString StopwatchController::timeString() const
{
    if (!m_model) {
        return QStringLiteral("00:00:00.000");
    }
    // Use QTime to format the milliseconds into HH:MM:SS.mmm cleanly.
    // Note: QString::asprintf was removed in Qt 6.4, so we use chained arg()
    // formatting instead.
    const qint64 ms = m_model->elapsedMilliseconds();
    const int hours   = static_cast<int>( ms / (1000LL * 60LL * 60LL));
    const int minutes = static_cast<int>((ms / (1000LL * 60LL)) % 60LL);
    const int seconds = static_cast<int>((ms /  1000LL)        % 60LL);
    const int millis  = static_cast<int>( ms                  % 1000LL);

    return QStringLiteral("%1:%2:%3.%4")
        .arg(hours,   2, 10, QLatin1Char('0'))
        .arg(minutes, 2, 10, QLatin1Char('0'))
        .arg(seconds, 2, 10, QLatin1Char('0'))
        .arg(millis,  3, 10, QLatin1Char('0'));
}

bool StopwatchController::running() const
{
    return m_model ? m_model->isRunning() : false;
}

qint64 StopwatchController::elapsedMs() const
{
    return m_model ? m_model->elapsedMilliseconds() : 0;
}

StopwatchModel *StopwatchController::model() const noexcept
{
    return m_model;
}

void StopwatchController::start()
{
    if (m_model) {
        m_model->start();
    }
}

void StopwatchController::stop()
{
    if (m_model) {
        m_model->stop();
    }
}

void StopwatchController::reset()
{
    if (m_model) {
        m_model->reset();
    }
}

void StopwatchController::toggle()
{
    if (!m_model) {
        return;
    }
    if (m_model->isRunning()) {
        m_model->stop();
    } else {
        m_model->start();
    }
}
