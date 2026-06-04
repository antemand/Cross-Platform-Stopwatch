import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../themes" as Themes

// ---------------------------------------------------------------------------
// ControlPanel
//
// Groups the three primary action buttons (Start / Stop / Reset) and
// arranges them according to the layout strategy:
//
//   - desktop  → horizontal row
//   - mobile   → vertical stack (large touch targets)
//   - embedded → horizontal row with large buttons
//
// The component does not contain business logic. It just emits the
// three signals the parent binds to the StopwatchController.
// ---------------------------------------------------------------------------
Item {
    id: root

    property var theme: Themes.DarkTheme

    /// The three action signals — connect these to StopwatchController.
    signal startClicked()
    signal stopClicked()
    signal resetClicked()

    /// "horizontal" or "vertical"
    property string layoutDirection: "horizontal"

    readonly property bool isVertical: layoutDirection === "vertical"

    implicitHeight: layout.implicitHeight + 16
    implicitWidth:  layout.implicitWidth  + 16

    RowLayout {
        id: layout
        anchors.centerIn: parent
        spacing: 14

        // We branch between Row and Column using a Loader to keep the
        // declaration order simple, and to allow easy future additions.
        Loader {
            active: root.isVertical
            sourceComponent: ColumnLayout {
                spacing: 14
                StartButton { theme: root.theme; onClicked: root.startClicked() }
                StopButton  { theme: root.theme; onClicked: root.stopClicked()  }
                ResetButton { theme: root.theme; onClicked: root.resetClicked() }
            }
        }
        Loader {
            active: !root.isVertical
            sourceComponent: RowLayout {
                spacing: 14
                StartButton { theme: root.theme; onClicked: root.startClicked() }
                StopButton  { theme: root.theme; onClicked: root.stopClicked()  }
                ResetButton { theme: root.theme; onClicked: root.resetClicked() }
            }
        }
    }
}
