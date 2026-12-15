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

        minimumWidth: 180

        Workspaces {
            outputName: bar.screen.name
        }
    }

    // Center section
    PanelSection {
        anchors.centerIn: parent

        minimumWidth: 320

        Radio {}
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
