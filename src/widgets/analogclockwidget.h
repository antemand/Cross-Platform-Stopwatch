#ifndef ANALOGCLOCKWIDGET_H
#define ANALOGCLOCKWIDGET_H

#include <QWidget>
#include <QColor>

/**
 * @brief A pure-QWidget analog stopwatch face, drawn with QPainter.
 *
 * The widget is purely visual: it does not own timing logic. It reads
 * its state from @ref setElapsedMs() and repaints whenever the value
 * changes (or when the widget is resized).
 *
 * Visual elements:
 *  - Outer circular frame
 *  - 60 second / minute markers
 *  - Hour, minute and second hands
 *  - Center hub
 *
 * Designed for desktop targets (Windows 11, Linux desktop).
 */
class AnalogClockWidget : public QWidget
{
    Q_OBJECT
    Q_PROPERTY(qint64 elapsedMs READ elapsedMs WRITE setElapsedMs NOTIFY elapsedMsChanged)
    Q_PROPERTY(QColor faceColor    READ faceColor    WRITE setFaceColor)
    Q_PROPERTY(QColor frameColor   READ frameColor   WRITE setFrameColor)
    Q_PROPERTY(QColor hourHandColor   READ hourHandColor   WRITE setHourHandColor)
    Q_PROPERTY(QColor minuteHandColor READ minuteHandColor WRITE setMinuteHandColor)
    Q_PROPERTY(QColor secondHandColor READ secondHandColor WRITE setSecondHandColor)
    Q_PROPERTY(QColor markerColor  READ markerColor  WRITE setMarkerColor)

public:
    explicit AnalogClockWidget(QWidget *parent = nullptr);
    ~AnalogClockWidget() override;

    qint64 elapsedMs() const noexcept;
    void   setElapsedMs(qint64 ms);

    QColor faceColor()    const noexcept { return m_faceColor; }
    QColor frameColor()   const noexcept { return m_frameColor; }
    QColor hourHandColor()   const noexcept { return m_hourHandColor; }
    QColor minuteHandColor() const noexcept { return m_minuteHandColor; }
    QColor secondHandColor() const noexcept { return m_secondHandColor; }
    QColor markerColor()  const noexcept { return m_markerColor; }

    void setFaceColor(QColor c);
    void setFrameColor(QColor c);
    void setHourHandColor(QColor c);
    void setMinuteHandColor(QColor c);
    void setSecondHandColor(QColor c);
    void setMarkerColor(QColor c);

    /// QSizeHint returns a sensible default for layout managers.
    QSize sizeHint() const override;

signals:
    void elapsedMsChanged();

protected:
    void paintEvent(QPaintEvent *event) override;

private:
    qint64 m_elapsedMs {0};
    QColor m_faceColor      {QColor(245, 245, 245)};
    QColor m_frameColor     {QColor(60, 60, 60)};
    QColor m_hourHandColor  {QColor(40, 40, 40)};
    QColor m_minuteHandColor{QColor(40, 40, 40)};
    QColor m_secondHandColor{QColor(220, 50, 47)};
    QColor m_markerColor    {QColor(120, 120, 120)};
};

#endif // ANALOGCLOCKWIDGET_H
