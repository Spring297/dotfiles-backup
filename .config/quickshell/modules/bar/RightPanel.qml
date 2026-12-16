import QtQuick
import "../../theme"
import "../../services"

Rectangle {
    id: root

    property bool telemetryMode: false
    property bool subscribed: false

    implicitHeight: Theme.barHeight

    implicitWidth: telemetryMode
        ? telemetryView.implicitWidth + Theme.panelPadding * 2
        : Math.max(
            300,
            clockView.implicitWidth + Theme.panelPadding * 2
        )

    color: Theme.surface
    radius: Theme.radius
    clip: true

    border.width: Theme.borderWidth

    border.color: mouse.containsMouse
        ? Theme.pink
        : Theme.purple

    onTelemetryModeChanged: {
        if (telemetryMode && !subscribed) {
            SystemMonitor.acquire()
            subscribed = true
        } else if (!telemetryMode && subscribed) {
            SystemMonitor.release()
            subscribed = false
        }
    }

    Component.onDestruction: {
        if (subscribed)
            SystemMonitor.release()
    }

    Behavior on implicitWidth {
        NumberAnimation {
            duration: 350
            easing.type: Easing.OutCubic
        }
    }

    Behavior on border.color {
        ColorAnimation {
            duration: 180
        }
    }

    Clock {
        id: clockView

        anchors.horizontalCenter: parent.horizontalCenter

        y: (parent.height - height) / 2
            + (root.telemetryMode ? -12 : 0)

        opacity: root.telemetryMode ? 0 : 1

        Behavior on opacity {
            NumberAnimation {
                duration: 180
                easing.type: Easing.InOutQuad
            }
        }

        Behavior on y {
            NumberAnimation {
                duration: 250
                easing.type: Easing.OutCubic
            }
        }
    }

    Telemetry {
        id: telemetryView

        anchors.horizontalCenter: parent.horizontalCenter

        y: (parent.height - height) / 2
            + (root.telemetryMode ? 0 : 12)

        opacity: root.telemetryMode ? 1 : 0

        Behavior on opacity {
            SequentialAnimation {
                PauseAnimation {
                    duration: root.telemetryMode ? 120 : 0
                }

                NumberAnimation {
                    duration: 200
                    easing.type: Easing.InOutQuad
                }
            }
        }

        Behavior on y {
            NumberAnimation {
                duration: 300
                easing.type: Easing.OutCubic
            }
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent

        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            root.telemetryMode = !root.telemetryMode
        }
    }
}
