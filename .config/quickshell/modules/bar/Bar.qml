import Quickshell
import QtQuick
import "../../theme"
import "../../components"

PanelWindow {
    id: bar

    required property var modelData
    screen: modelData

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: Theme.barHeight + Theme.margin * 2
    color: "transparent"

    // Left section
    PanelSection {
        anchors.left: parent.left
        anchors.leftMargin: Theme.margin
        anchors.verticalCenter: parent.verticalCenter

        minimumWidth: 240

        Text {
            text: "● MIDNIGHT"

            color: Theme.pink
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            font.bold: true
        }
    }

    // Center section
    PanelSection {
        anchors.centerIn: parent

        minimumWidth: 320

        Text {
            text: "M I D N I G H T  R A D I O"

            color: Theme.pink
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            font.bold: true
        }
    }

    // Right section
    PanelSection {
        anchors.right: parent.right
        anchors.rightMargin: Theme.margin
        anchors.verticalCenter: parent.verticalCenter

        minimumWidth: 300

        Clock {}
    }
}
