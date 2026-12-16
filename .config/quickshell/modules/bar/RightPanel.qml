import QtQuick
import "../../theme"
import "../../services"

Rectangle {
    id: root

    required property var outputScreen

    property bool telemetryMode: false
    property bool subscribed: false

    readonly property real contentWidth:
        telemetryMode
            ? telemetryView.implicitWidth
                + Theme.panelPadding * 2
            : Math.max(
                300,
                clockView.implicitWidth
                    + Theme.panelPadding * 2
            )

    implicitHeight: Theme.barHeight

    implicitWidth: contentWidth
        + notificationIndicator.implicitWidth
        + 13

    color: Theme.surface
    radius: Theme.radius
    clip: true

    border.width: Theme.borderWidth

    border.color: panelHover.hovered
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

    HoverHandler {
        id: panelHover
    }

    // Clock and telemetry region

    Item {
        id: statusArea

        anchors.left: parent.left
        anchors.right: separator.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom

        clip: true

        Clock {
            id: clockView

            anchors.horizontalCenter:
                parent.horizontalCenter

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

            anchors.horizontalCenter:
                parent.horizontalCenter

            y: (parent.height - height) / 2
                + (root.telemetryMode ? 0 : 12)

            opacity: root.telemetryMode ? 1 : 0

            Behavior on opacity {
                SequentialAnimation {
                    PauseAnimation {
                        duration: root.telemetryMode
                            ? 120
                            : 0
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
            anchors.fill: parent

            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            onClicked: {
                root.telemetryMode =
                    !root.telemetryMode
            }
        }
    }

    // Divider

    Rectangle {
        id: separator

        anchors.right:
            notificationIndicator.left

        anchors.rightMargin: 6

        anchors.verticalCenter:
            parent.verticalCenter

        width: 1
        height: parent.height - 16

        color: "#35264F"
    }

    // Independent notification controls

    NotificationIndicator {
        id: notificationIndicator

        outputScreen: root.outputScreen

        anchors.right: parent.right
        anchors.rightMargin: 6

        anchors.verticalCenter:
            parent.verticalCenter

        width: implicitWidth
        height: implicitHeight
    }
}
