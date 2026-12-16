import QtQuick
import QtQuick.Layouts
import "../../theme"

Rectangle {
    id: root
    required property var entry
    property bool selected: false
    signal activated()
    signal removed()
    implicitHeight: 64
    radius: 8
    color: selected || mouse.containsMouse ? "#29203F" : "#211A37"
    border.width: 1
    border.color: selected ? Theme.purple : "#35264F"
    Behavior on color { ColorAnimation { duration: 140 } }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.activated()
    }
    RowLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 12
        Text {
            text: "◈"
            color: Theme.purple
            font.pixelSize: 22
        }
        ColumnLayout {
            Layout.fillWidth: true
            Text {
                Layout.fillWidth: true
                text: root.entry.preview || "EMPTY TRANSMISSION"
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Theme.foreground
                font.family: Theme.fontFamily
                font.pixelSize: 13
            }
            Text {
                text: "TRANSMISSION // " + root.entry.id
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 10
            }
        }
        Rectangle {
            Layout.preferredWidth: 32
            Layout.preferredHeight: 32
            radius: 6
            color: deleteMouse.containsMouse ? "#593047" : "transparent"
            Text {
                anchors.centerIn: parent
                text: "×"
                color: Theme.pink
                font.pixelSize: 22
            }
            MouseArea {
                id: deleteMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.removed()
            }
        }
    }
}
