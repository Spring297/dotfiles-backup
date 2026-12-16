import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../services"

ColumnLayout {
    id: root

    spacing: 10

    Text {
        text: "05 // IDLE MANAGEMENT"
        color: Theme.muted
        font.family: Theme.fontFamily
        font.pixelSize: 11
        font.bold: true
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 78

        radius: 8

        color: idleMouse.containsMouse
            ? "#35264F"
            : "#211A37"

        border.width: 1

        border.color: Idle.afterHours
            ? Theme.pink
            : "#35264F"

        Behavior on color {
            ColorAnimation { duration: 180 }
        }

        Behavior on border.color {
            ColorAnimation { duration: 180 }
        }

        RowLayout {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter

            height: implicitHeight
            spacing: 12

            Text {
                text: "󰖔"
                color: Idle.afterHours
                    ? Theme.pink
                    : Theme.purple

                font.family: Theme.fontFamily
                font.pixelSize: 28

                Layout.alignment: Qt.AlignVCenter
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 5

                Text {
                    Layout.fillWidth: true

                    text: "MIDNIGHT AFTER HOURS"
                    color: Theme.pink
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.bold: true
                }

                Text {
                    Layout.fillWidth: true

                    text: Idle.afterHours
                        ? "Continuous broadcast enabled"
                        : "Standard inactivity policies active"

                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    wrapMode: Text.WordWrap
                }
            }

            Rectangle {
                id: toggleTrack

                Layout.preferredWidth: 44
                Layout.preferredHeight: 24

                radius: 12

                color: Idle.afterHours
                    ? Theme.purple
                    : "#35264F"

                Behavior on color {
                    ColorAnimation { duration: 200 }
                }

                Rectangle {
                    width: 18
                    height: 18
                    radius: 9

                    anchors.verticalCenter: parent.verticalCenter

                    x: Idle.afterHours
                        ? toggleTrack.width - width - 3
                        : 3

                    color: Theme.foreground

                    Behavior on x {
                        NumberAnimation {
                            duration: 220
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }
        }

        MouseArea {
            id: idleMouse

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            onClicked: Idle.toggleAfterHours()
        }
    }

    RowLayout {
        Layout.fillWidth: true

        Text {
            text: Idle.afterHours
                ? "● CONTINUOUS BROADCAST"
                : Idle.monitoring
                    ? "● IDLE PROTECTION ACTIVE"
                    : "● IDLE SERVICE OFFLINE"

            color: Idle.afterHours
                ? Theme.pink
                : Idle.monitoring
                    ? "#A8E6CF"
                    : "#FF527D"

            font.family: Theme.fontFamily
            font.pixelSize: 9
            font.bold: true
        }

        Item {
            Layout.fillWidth: true
        }

        Text {
            text: "SIGNAL // IDLE"
            color: Theme.muted
            font.family: Theme.fontFamily
            font.pixelSize: 9
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: "#35264F"
    }
}
