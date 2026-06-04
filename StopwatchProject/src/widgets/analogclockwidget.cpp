#include "analogclockwidget.h"

#include <QPainter>
#include <QPaintEvent>
#include <QSizePolicy>
#include <QtMath>

namespace {

/// Two-pi constant expressed as qreal.
constexpr qreal kTwoPi = 2.0 * M_PI;

/// Convert a stopwatch elapsed-time value into a "second hand" angle in
/// radians. The second hand sweeps one full revolution per 60 seconds,
/// so we use millisecond resolution for smooth motion.
inline qreal secondHandAngleRadians(qint64 ms)
{
    const qreal seconds = static_cast<qreal>(ms % 60000) / 1000.0;
    return (seconds / 60.0) * kTwoPi;
}

/// Minute hand angle (one revolution per 60 minutes).
inline qreal minuteHandAngleRadians(qint64 ms)
{
    const qreal minutes = static_cast<qreal>((ms / 60000) % 60);
    return (minutes / 60.0) * kTwoPi;
}

/// Hour hand angle (one revolution per 12 hours).
inline qreal hourHandAngleRadians(qint64 ms)
{
    const qreal hours = static_cast<qreal>((ms / 3600000) % 12);
    return (hours / 12.0) * kTwoPi;
}

} // namespace

AnalogClockWidget::AnalogClockWidget(QWidget *parent)
    : QWidget(parent)
{
    setMinimumSize(150, 150);
    setSizePolicy(QSizePolicy::Expanding, QSizePolicy::Expanding);
    // A transparent background lets the parent theme show through.
    setAttribute(Qt::WA_TranslucentBackground, false);
}

AnalogClockWidget::~AnalogClockWidget() = default;

qint64 AnalogClockWidget::elapsedMs() const noexcept
{
    return m_elapsedMs;
}

void AnalogClockWidget::setElapsedMs(qint64 ms)
{
    if (ms < 0) {
        ms = 0;
    }
    if (m_elapsedMs == ms) {
        return;
    }
    m_elapsedMs = ms;
    emit elapsedMsChanged();
    update();
}

void AnalogClockWidget::setFaceColor(QColor c)    { m_faceColor = c;    update(); }
void AnalogClockWidget::setFrameColor(QColor c)   { m_frameColor = c;   update(); }
void AnalogClockWidget::setHourHandColor(QColor c)   { m_hourHandColor = c;   update(); }
void AnalogClockWidget::setMinuteHandColor(QColor c) { m_minuteHandColor = c; update(); }
void AnalogClockWidget::setSecondHandColor(QColor c) { m_secondHandColor = c; update(); }
void AnalogClockWidget::setMarkerColor(QColor c)  { m_markerColor = c;  update(); }

QSize AnalogClockWidget::sizeHint() const
{
    return QSize(320, 320);
}

void AnalogClockWidget::paintEvent(QPaintEvent * /*event*/)
{
    QPainter painter(this);
    painter.setRenderHint(QPainter::Antialiasing, true);

    const QRectF rect = this->rect();
    // Use a square area centered in the widget.
    const qreal side = qMin(rect.width(), rect.height());
    const QRectF faceRect(rect.center().x() - side / 2.0,
                          rect.center().y() - side / 2.0,
                          side, side);

    const qreal radius = faceRect.width() / 2.0;

    // --- Face ---------------------------------------------------------------
    painter.setBrush(m_faceColor);
    painter.setPen(QPen(m_frameColor, qMax(2.0, radius * 0.02)));
    painter.drawEllipse(faceRect);

    // --- Markers ------------------------------------------------------------
    painter.setPen(m_markerColor);
    const int  totalMarkers  = 60;
    const qreal markerInner  = radius * 0.92;
    const qreal majorInner   = radius * 0.85;
    for (int i = 0; i < totalMarkers; ++i) {
        const qreal angle = (static_cast<qreal>(i) / totalMarkers) * kTwoPi;
        const QPointF outerPt(faceRect.center().x() + qCos(angle) * markerInner,
                              faceRect.center().y() + qSin(angle) * markerInner);
        const bool major = (i % 5) == 0;
        const qreal inner = major ? majorInner : (radius * 0.89);
        const QPointF innerPt(faceRect.center().x() + qCos(angle) * inner,
                              faceRect.center().y() + qSin(angle) * inner);
        const qreal w = major ? qMax(2.0, radius * 0.025)
                              : qMax(1.0, radius * 0.012);
        painter.setPen(QPen(m_markerColor, w));
        painter.drawLine(innerPt, outerPt);
    }
    painter.setPen(m_markerColor);

    // --- Hands --------------------------------------------------------------
    const QPointF center = faceRect.center();

    // Hour hand (shortest, thickest)
    {
        const qreal angle = hourHandAngleRadians(m_elapsedMs) - M_PI_2; // 0 rad = 3 o'clock
        const qreal len = radius * 0.55;
        const QPointF tip(center.x() + qCos(angle) * len,
                          center.y() + qSin(angle) * len);
        painter.setPen(QPen(m_hourHandColor, qMax(4.0, radius * 0.05),
                            Qt::SolidLine, Qt::RoundCap));
        painter.drawLine(center, tip);
    }
    // Minute hand
    {
        const qreal angle = minuteHandAngleRadians(m_elapsedMs) - M_PI_2;
        const qreal len = radius * 0.78;
        const QPointF tip(center.x() + qCos(angle) * len,
                          center.y() + qSin(angle) * len);
        painter.setPen(QPen(m_minuteHandColor, qMax(3.0, radius * 0.035),
                            Qt::SolidLine, Qt::RoundCap));
        painter.drawLine(center, tip);
    }
    // Second hand (sweeps smoothly)
    {
        const qreal angle = secondHandAngleRadians(m_elapsedMs) - M_PI_2;
        const qreal len   = radius * 0.88;
        const qreal tail  = radius * 0.15;
        const QPointF tip (center.x() + qCos(angle) * len,
                           center.y() + qSin(angle) * len);
        const QPointF back(center.x() - qCos(angle) * tail,
                           center.y() - qSin(angle) * tail);
        painter.setPen(QPen(m_secondHandColor, qMax(2.0, radius * 0.018),
                            Qt::SolidLine, Qt::RoundCap));
        painter.drawLine(back, tip);
    }

    // --- Center hub ---------------------------------------------------------
    painter.setBrush(m_secondHandColor);
    painter.setPen(Qt::NoPen);
    const qreal hubR = qMax(3.0, radius * 0.035);
    painter.drawEllipse(center, hubR, hubR);
}
