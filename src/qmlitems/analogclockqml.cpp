#include "analogclockqml.h"

#include <QPainter>
#include <QtMath>
#include <QVariantMap>

namespace {

constexpr qreal kTwoPi = 2.0 * M_PI;

inline qreal secondHandAngleRadians(qint64 ms)
{
    const qreal seconds = static_cast<qreal>(ms % 60000) / 1000.0;
    return (seconds / 60.0) * kTwoPi;
}

inline qreal minuteHandAngleRadians(qint64 ms)
{
    const qreal minutes = static_cast<qreal>((ms / 60000) % 60);
    return (minutes / 60.0) * kTwoPi;
}

inline qreal hourHandAngleRadians(qint64 ms)
{
    const qreal hours = static_cast<qreal>((ms / 3600000) % 12);
    return (hours / 12.0) * kTwoPi;
}

} // namespace

AnalogClockQml::AnalogClockQml(QQuickItem *parent)
    : QQuickPaintedItem(parent)
{
    setColor(QColor(Qt::transparent));
    setAntialiasing(true);
    // Note: QQuickPaintedItem::FramebufferObject was removed in Qt 6.4.
    // Image-based rendering (the default) is the only option in Qt 6.5+.
}

AnalogClockQml::~AnalogClockQml() = default;

void AnalogClockQml::paint(QPainter *painter)
{
    if (!painter) {
        return;
    }
    painter->setRenderHint(QPainter::Antialiasing, true);

    const QRectF rect = this->boundingRect();
    const qreal side = qMin(rect.width(), rect.height());
    const QRectF faceRect(rect.center().x() - side / 2.0,
                          rect.center().y() - side / 2.0,
                          side, side);

    const qreal radius = faceRect.width() / 2.0;

    // --- Face ---
    painter->setBrush(m_faceColor);
    painter->setPen(QPen(m_frameColor, qMax(2.0, radius * 0.02)));
    painter->drawEllipse(faceRect);

    // --- Markers ---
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
        painter->setPen(QPen(m_markerColor, w));
        painter->drawLine(innerPt, outerPt);
    }

    // --- Hands ---
    const QPointF center = faceRect.center();

    // Hour hand
    {
        const qreal angle = hourHandAngleRadians(m_elapsedMs) - M_PI_2;
        const qreal len = radius * 0.55;
        const QPointF tip(center.x() + qCos(angle) * len,
                          center.y() + qSin(angle) * len);
        painter->setPen(QPen(m_hourHandColor, qMax(4.0, radius * 0.05),
                             Qt::SolidLine, Qt::RoundCap));
        painter->drawLine(center, tip);
    }
    // Minute hand
    {
        const qreal angle = minuteHandAngleRadians(m_elapsedMs) - M_PI_2;
        const qreal len = radius * 0.78;
        const QPointF tip(center.x() + qCos(angle) * len,
                          center.y() + qSin(angle) * len);
        painter->setPen(QPen(m_minuteHandColor, qMax(3.0, radius * 0.035),
                             Qt::SolidLine, Qt::RoundCap));
        painter->drawLine(center, tip);
    }
    // Second hand
    {
        const qreal angle = secondHandAngleRadians(m_elapsedMs) - M_PI_2;
        const qreal len   = radius * 0.88;
        const qreal tail  = radius * 0.15;
        const QPointF tip (center.x() + qCos(angle) * len,
                           center.y() + qSin(angle) * len);
        const QPointF back(center.x() - qCos(angle) * tail,
                           center.y() - qSin(angle) * tail);
        painter->setPen(QPen(m_secondHandColor, qMax(2.0, radius * 0.018),
                             Qt::SolidLine, Qt::RoundCap));
        painter->drawLine(back, tip);
    }

    // --- Center hub ---
    painter->setBrush(m_secondHandColor);
    painter->setPen(Qt::NoPen);
    const qreal hubR = qMax(3.0, radius * 0.035);
    painter->drawEllipse(center, hubR, hubR);
}

qint64 AnalogClockQml::elapsedMs() const noexcept
{
    return m_elapsedMs;
}

void AnalogClockQml::setElapsedMs(qint64 ms)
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

void AnalogClockQml::setFaceColor(QColor c)      { m_faceColor = c;      update(); }
void AnalogClockQml::setFrameColor(QColor c)     { m_frameColor = c;     update(); }
void AnalogClockQml::setHourHandColor(QColor c)  { m_hourHandColor = c;  update(); }
void AnalogClockQml::setMinuteHandColor(QColor c){ m_minuteHandColor = c;update(); }
void AnalogClockQml::setSecondHandColor(QColor c){ m_secondHandColor = c;update(); }
void AnalogClockQml::setMarkerColor(QColor c)    { m_markerColor = c;    update(); }

QVariant AnalogClockQml::theme() const
{
    QVariantMap m;
    m.insert(QStringLiteral("faceColor"),       m_faceColor);
    m.insert(QStringLiteral("frameColor"),      m_frameColor);
    m.insert(QStringLiteral("hourHandColor"),   m_hourHandColor);
    m.insert(QStringLiteral("minuteHandColor"), m_minuteHandColor);
    m.insert(QStringLiteral("secondHandColor"), m_secondHandColor);
    m.insert(QStringLiteral("markerColor"),     m_markerColor);
    return m;
}

void AnalogClockQml::setTheme(const QVariant &theme)
{
    // Accept either a QObject* (e.g. Themes.DarkTheme) or a plain
    // QVariantMap with the same keys as our theme singletons.
    if (theme.canConvert<QVariantMap>()) {
        const QVariantMap m = theme.toMap();
        if (m.contains(QStringLiteral("clockFace")))         setFaceColor(QColor(m.value(QStringLiteral("clockFace")).toString()));
        if (m.contains(QStringLiteral("clockFrame")))        setFrameColor(QColor(m.value(QStringLiteral("clockFrame")).toString()));
        if (m.contains(QStringLiteral("clockHourHand")))     setHourHandColor(QColor(m.value(QStringLiteral("clockHourHand")).toString()));
        if (m.contains(QStringLiteral("clockMinuteHand")))   setMinuteHandColor(QColor(m.value(QStringLiteral("clockMinuteHand")).toString()));
        if (m.contains(QStringLiteral("clockSecondHand")))   setSecondHandColor(QColor(m.value(QStringLiteral("clockSecondHand")).toString()));
        if (m.contains(QStringLiteral("clockMarkers")))      setMarkerColor(QColor(m.value(QStringLiteral("clockMarkers")).toString()));
        emit themeChanged();
        return;
    }
    if (theme.metaType().id() == QMetaType::QObjectStar) {
        QObject *obj = theme.value<QObject *>();
        if (obj) {
            const QMetaObject *mo = obj->metaObject();
            for (const auto &key : { QStringLiteral("clockFace"),
                                     QStringLiteral("clockFrame"),
                                     QStringLiteral("clockHourHand"),
                                     QStringLiteral("clockMinuteHand"),
                                     QStringLiteral("clockSecondHand"),
                                     QStringLiteral("clockMarkers") }) {
                // Look up the Q_PROPERTY value by name
                const int idx = mo->indexOfProperty(key.toUtf8().constData());
                if (idx >= 0) {
                    const QVariant v = mo->property(idx).read(obj);
                    const QColor c = v.value<QColor>();
                    if (!c.isValid()) continue;
                    if (key == QStringLiteral("clockFace"))        setFaceColor(c);
                    else if (key == QStringLiteral("clockFrame"))  setFrameColor(c);
                    else if (key == QStringLiteral("clockHourHand"))   setHourHandColor(c);
                    else if (key == QStringLiteral("clockMinuteHand")) setMinuteHandColor(c);
                    else if (key == QStringLiteral("clockSecondHand")) setSecondHandColor(c);
                    else if (key == QStringLiteral("clockMarkers"))    setMarkerColor(c);
                }
            }
            emit themeChanged();
        }
    }
}
