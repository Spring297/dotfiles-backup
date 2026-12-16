import Quickshell
import Quickshell.Wayland
import QtQuick
import "../../theme"
import "../../services"

PanelWindow {
    id: root

    screen: Notifications.targetScreen
        || Quickshell.screens[0]

    visible: Notifications.notifications.values.length > 0

    anchors {
        top: true
        right: true
    }

    margins {
        top: Theme.barHeight + Theme.margin * 2
        right: Theme.margin
    }

    implicitWidth: 400

    implicitHeight: Math.max(
        1,
        stack.implicitHeight
    )

    color: "transparent"

    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    mask: Region {
        item: stack
    }

    Column {
        id: stack

        anchors.top: parent.top
        anchors.right: parent.right

        width: parent.width

        spacing: 10

        Repeater {
            model: Notifications.notifications

            NotificationPopup {
                required property var modelData

                width: stack.width

                notification: modelData
            }
        }
    }
}
