import Quickshell
import QtQuick
import "../../theme"
import "../../services"

Item {
    id: root

    readonly property color amber: "#FFD580"

    implicitWidth: 88
    implicitHeight: Theme.barHeight - 8

    property real pulse: 0

    MaintenancePopup {
        id: maintenancePopup

        outputScreen: root.QsWindow.window
            ? root.QsWindow.window.screen
            : null
    }

    SequentialAnimation {
        running: Maintenance.rebootRequired
        loops: Animation.Infinite

        NumberAnimation {
            target: root
            property: "pulse"
            from: 0
            to: 1
            duration: 1200
            easing.type: Easing.InOutSine
        }

        NumberAnimation {
            target: root
            property: "pulse"
            from: 1
            to: 0
            duration: 1200
            easing.type: Easing.InOutSine
        }
    }

    Rectangle {
        anchors.fill: parent

        radius: 7

        color: mouse.containsMouse
            ? "#493C29"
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

        color: root.amber

        opacity: Maintenance.rebootRequired
            ? 0.04 + root.pulse * 0.09
            : 0
    }

    Row {
        anchors.centerIn: parent

        spacing: 7

        Canvas {
            width: 18
            height: 18

            anchors.verticalCenter:
                parent.verticalCenter

            onPaint: {
                let ctx = getContext("2d")

                ctx.clearRect(0, 0, width, height)

                ctx.strokeStyle = root.amber
                ctx.lineWidth = 1.6
                ctx.lineCap = "round"
                ctx.lineJoin = "round"

                ctx.beginPath()

                ctx.arc(
                    9, 9, 6,
                    -Math.PI * 0.25,
                    Math.PI * 1.5,
                    false
                )

                ctx.stroke()

                ctx.beginPath()
                ctx.moveTo(5.5, 3)
                ctx.lineTo(9, 3)
                ctx.lineTo(9, 6.5)
                ctx.stroke()
            }
        }

        Text {
            anchors.verticalCenter:
                parent.verticalCenter

            text: "REBOOT"

            color: root.amber

            font.family: Theme.fontFamily
            font.pixelSize: 11
            font.bold: true
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent

        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        enabled: Maintenance.rebootRequired

        onClicked: {
            maintenancePopup.toggle()
        }
    }
}
