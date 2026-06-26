import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Stopwatch 1.0
import "../components" as Components
import "../themes" as Themes

// ---------------------------------------------------------------------------
// StopwatchPage
//
// The main stopwatch screen. Composes the analog clock, the digital
// display and the control panel. All business logic is delegated to
// the `stopwatch` context property (a StopwatchController instance).
// ---------------------------------------------------------------------------
Item {
    id: page

    property var theme: Themes.DarkTheme
    property string layoutDirection: "horizontal"  // "horizontal" or "vertical"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 16

        AnalogClockQml {
            id: clock
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: 1
            Layout.preferredWidth: 1

            theme: page.theme
            elapsedMs: stopwatch ? stopwatch.elapsedMs : 0

            // Bind the clock colors to the active theme so themes apply
            // consistently across the entire UI.
            faceColor:      page.theme.clockFace
            frameColor:     page.theme.clockFrame
            hourHandColor:  page.theme.clockHourHand
            minuteHandColor:page.theme.clockMinuteHand
            secondHandColor:page.theme.clockSecondHand
            markerColor:    page.theme.clockMarkers
        }

        Components.DigitalDisplay {
            id: digital
            theme: page.theme
            Layout.fillWidth: true
            Layout.preferredHeight: 96
            timeString: stopwatch ? stopwatch.timeString : "00:00:00.000"
        }

        Components.ControlPanel {
            id: controls
            theme: page.theme
            Layout.alignment: Qt.AlignHCenter
            Layout.fillWidth: true
            Layout.preferredHeight: 72
            layoutDirection: page.layoutDirection

            onStartClicked: stopwatch && stopwatch.start()
            onStopClicked:  stopwatch && stopwatch.stop()
            onResetClicked: stopwatch && stopwatch.reset()
        }
    }
}
