import QtQuick
import "../../theme"
import "../../services"

Rectangle {
    id: root

    required property var outputScreen

    property bool telemetryMode: false
    property bool subscribed: false

    readonly property real maintenanceWidth:
        Maintenance.rebootRequired
            ? maintenanceIndicator.implicitWidth + 13
            : 0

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
        + maintenanceWidth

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

    // Midnight Maintenance region

    Item {
        id: maintenanceArea

        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom

        width: root.maintenanceWidth

        clip: true

        Behavior on width {
            NumberAnimation {
                duration: 350
                easing.type: Easing.OutCubic
            }
        }

        MaintenanceIndicator {
            id: maintenanceIndicator

            anchors.left: parent.left
            anchors.leftMargin: 6

            anchors.verticalCenter:
                parent.verticalCenter

            width: implicitWidth
            height: implicitHeight

            opacity: Maintenance.rebootRequired
                ? 1
                : 0

            enabled: Maintenance.rebootRequired

            Behavior on opacity {
                NumberAnimation {
                    duration: 220
                    easing.type: Easing.InOutQuad
                }
            }
        }

        Rectangle {
            anchors.right: parent.right

            anchors.verticalCenter:
                parent.verticalCenter

            width: 1
            height: parent.height - 16

            color: "#35264F"

            opacity: maintenanceIndicator.opacity
        }
    }

    // Clock and telemetry region

    Item {
        id: statusArea

        anchors.left: maintenanceArea.right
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

    // Notification divider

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

    // Midnight Dispatch controls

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
