#ifndef ANALOGCLOCKQML_H
#define ANALOGCLOCKQML_H

#include <QQuickPaintedItem>
#include <QQuickItem>
#include <QColor>
#include <QVariantMap>
#include <QtQmlIntegration/qqmlintegration.h>

/**
 * @brief QML-friendly analog stopwatch face, drawn via QPainter.
 *
 * AnalogClockQml is the QQuickPaintedItem equivalent of
 * AnalogClockWidget. It renders the same visual layout but is designed
 * to be embedded in QML scenes for mobile (Android) and embedded
 * (automotive Linux) targets.
 *
 * The class deliberately keeps zero time-measurement state. The QML
 * side simply assigns @ref elapsedMs on every update.
 */
class AnalogClockQml : public QQuickPaintedItem
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(qint64 elapsedMs READ elapsedMs WRITE setElapsedMs NOTIFY elapsedMsChanged)
    Q_PROPERTY(QColor faceColor      READ faceColor      WRITE setFaceColor)
    Q_PROPERTY(QColor frameColor     READ frameColor     WRITE setFrameColor)
    Q_PROPERTY(QColor hourHandColor  READ hourHandColor  WRITE setHourHandColor)
    Q_PROPERTY(QColor minuteHandColor READ minuteHandColor WRITE setMinuteHandColor)
    Q_PROPERTY(QColor secondHandColor READ secondHandColor WRITE setSecondHandColor)
    Q_PROPERTY(QColor markerColor    READ markerColor    WRITE setMarkerColor)

    /// Convenience: assign a theme object (with the same color names
    /// as DarkTheme / LightTheme) and all colors are applied at once.
    Q_PROPERTY(QVariant theme READ theme WRITE setTheme NOTIFY themeChanged)

public:
    explicit AnalogClockQml(QQuickItem *parent = nullptr);
    ~AnalogClockQml() override;

    void paint(QPainter *painter) override;

    qint64 elapsedMs() const noexcept;
    void   setElapsedMs(qint64 ms);

    QColor faceColor()      const noexcept { return m_faceColor; }
    QColor frameColor()     const noexcept { return m_frameColor; }
    QColor hourHandColor()  const noexcept { return m_hourHandColor; }
    QColor minuteHandColor() const noexcept { return m_minuteHandColor; }
    QColor secondHandColor() const noexcept { return m_secondHandColor; }
    QColor markerColor()    const noexcept { return m_markerColor; }

    void setFaceColor(QColor c);
    void setFrameColor(QColor c);
    void setHourHandColor(QColor c);
    void setMinuteHandColor(QColor c);
    void setSecondHandColor(QColor c);
    void setMarkerColor(QColor c);

    /// Returns a QVariantMap snapshot of the current colors (the
    /// "theme" property). QML can read this and re-assign it to apply
    /// the same theme to other components.
    QVariant theme() const;

    /// Accepts either a QObject* (a Theme singleton) or a QVariantMap
    /// with the same keys as the theme singletons (clockFace, etc.).
    void setTheme(const QVariant &theme);

signals:
    void elapsedMsChanged();
    void themeChanged();

private:
    qint64 m_elapsedMs {0};
    QColor m_faceColor      {QColor(245, 245, 245)};
    QColor m_frameColor     {QColor(60, 60, 60)};
    QColor m_hourHandColor  {QColor(40, 40, 40)};
    QColor m_minuteHandColor{QColor(40, 40, 40)};
    QColor m_secondHandColor{QColor(220, 50, 47)};
    QColor m_markerColor    {QColor(120, 120, 120)};
};

#endif // ANALOGCLOCKQML_H
