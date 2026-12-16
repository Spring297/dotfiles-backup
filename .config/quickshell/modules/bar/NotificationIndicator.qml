import QtQuick
import "../../theme"
import "../../services"

Item {
    id: root

    required property var outputScreen

    readonly property bool active:
        Notifications.logOpen
        && Notifications.logScreen === outputScreen

    readonly property int unread:
        Notifications.unreadCount

    readonly property color accent:
        Notifications.doNotDisturb
            ? "#FFD580"
            : active || unread > 0 || mouse.containsMouse
                ? Theme.pink
                : Theme.purple

    property real pulse: 0

    implicitWidth: 62
    implicitHeight: Theme.barHeight - 8

    onUnreadChanged: {
        if (unread > 0)
            incomingPulse.restart()
    }

    SequentialAnimation {
        id: incomingPulse

        NumberAnimation {
            target: root
            property: "pulse"
            to: 1
            duration: 160
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: root
            property: "pulse"
            to: 0
            duration: 650
            easing.type: Easing.OutCubic
        }
    }

    Rectangle {
        anchors.fill: parent

        radius: 7

        color: root.active || mouse.containsMouse
            ? "#35264F"
            : "transparent"

        Behavior on color {
            ColorAnimation {
                duration: 150
            }
        }
    }

    Rectangle {
        anchors.fill: parent

        radius: 7

        color: root.accent
        opacity: root.pulse * 0.22
    }

    Row {
        anchors.centerIn: parent

        spacing: 6

        Canvas {
            id: bell

            width: 19
            height: 21

            anchors.verticalCenter: parent.verticalCenter

            property color strokeColor: root.accent
            property bool muted: Notifications.doNotDisturb

            onStrokeColorChanged: requestPaint()
            onMutedChanged: requestPaint()

            onPaint: {
                let ctx = getContext("2d")

                ctx.clearRect(0, 0, width, height)

                ctx.strokeStyle = strokeColor
                ctx.fillStyle = strokeColor
                ctx.lineWidth = 1.6
                ctx.lineCap = "round"
                ctx.lineJoin = "round"

                // Bell outline

                ctx.beginPath()
                ctx.moveTo(3, 15)
                ctx.lineTo(5, 12)
                ctx.lineTo(5, 8)
                ctx.bezierCurveTo(5, 2, 14, 2, 14, 8)
                ctx.lineTo(14, 12)
                ctx.lineTo(16, 15)
                ctx.closePath()
                ctx.stroke()

                // Clapper

                ctx.beginPath()
                ctx.moveTo(7.5, 18)
                ctx.quadraticCurveTo(9.5, 20, 11.5, 18)
                ctx.stroke()

                // Top stem

                ctx.beginPath()
                ctx.moveTo(9.5, 2)
                ctx.lineTo(9.5, 4)
                ctx.stroke()

                // Do Not Disturb slash

                if (muted) {
                    ctx.beginPath()
                    ctx.moveTo(2, 2)
                    ctx.lineTo(17, 19)
                    ctx.stroke()
                }
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter

            text: root.unread > 99
                ? "99+"
                : String(root.unread).padStart(2, "0")

            color: root.unread > 0
                ? root.accent
                : Theme.muted

            font.family: Theme.fontFamily
            font.pixelSize: 11
            font.bold: true

            Behavior on color {
                ColorAnimation {
                    duration: 150
                }
            }
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent

        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            Notifications.toggleLog(root.outputScreen)
        }
    }
}
