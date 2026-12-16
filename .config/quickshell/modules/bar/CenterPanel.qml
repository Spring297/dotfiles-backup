import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../control"

Rectangle {
    id: root

    required property var outputScreen

    readonly property bool controlMode:
        controlCenter.opened

    implicitHeight: Theme.barHeight

    implicitWidth: controlMode
        ? Math.max(
            440,
            controlView.implicitWidth
                + Theme.panelPadding * 2
        )
        : Math.max(
            320,
            radioView.implicitWidth
                + Theme.panelPadding * 2
        )

    color: Theme.surface
    radius: Theme.radius
    clip: true

    border.width: Theme.borderWidth

    border.color: controlMode || mouse.containsMouse
        ? Theme.pink
        : Theme.purple

    ControlCenter {
        id: controlCenter

        outputScreen: root.outputScreen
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

    // Original Midnight Radio display

    Radio {
        id: radioView

        anchors.horizontalCenter:
            parent.horizontalCenter

        y: (parent.height - height) / 2
            + (root.controlMode ? -14 : 0)

        opacity: root.controlMode ? 0 : 1

        visible: opacity > 0

        Behavior on opacity {
            NumberAnimation {
                duration: 180
                easing.type: Easing.InOutQuad
            }
        }

        Behavior on y {
            NumberAnimation {
                duration: 280
                easing.type: Easing.OutCubic
            }
        }
    }

    // Midnight Control station identification

    RowLayout {
        id: controlView

        anchors.horizontalCenter:
            parent.horizontalCenter

        spacing: 14

        y: (parent.height - height) / 2
            + (root.controlMode ? 0 : 14)

        opacity: root.controlMode ? 1 : 0

        visible: opacity > 0

        Text {
            text: "M I D N I G H T  C O N T R O L"

            color: Theme.pink
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            font.bold: true
        }

        Rectangle {
            Layout.preferredWidth: 1
            Layout.preferredHeight: 22

            color: Theme.purple
            opacity: 0.4
        }

        Text {
            text: "● CONNECTED"

            color: "#A8E6CF"
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize - 2
            font.bold: true
        }

        Behavior on opacity {
            SequentialAnimation {
                PauseAnimation {
                    duration: root.controlMode ? 100 : 0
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

        onClicked: controlCenter.toggle()
    }
}
