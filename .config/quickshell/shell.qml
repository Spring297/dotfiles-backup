import Quickshell
import QtQuick

ShellRoot {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData

            anchors {
                top: true
                left: true
                right: true
            }

            implicitHeight: 40
            color: "#160b29"

            Text {
                anchors.centerIn: parent
                text: "M I D N I G H T  R A D I O"
                color: "#e879f9"
                font.pixelSize: 16
                font.bold: true
            }
        }
    }
}
