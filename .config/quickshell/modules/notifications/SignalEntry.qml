import Quickshell
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../services"

Rectangle {
    id: root

    required property var entry

    readonly property color accent:
        entry.critical ? "#FF647C" : Theme.purple

    readonly property string iconSource: {
        let icon = entry.appIcon || ""

        if (icon.startsWith("/"))
            return "file://" + icon

        if (icon.includes("://"))
            return icon

        return icon.length > 0
            ? Quickshell.iconPath(icon, true)
            : ""
    }

    implicitHeight: content.implicitHeight + 28

    radius: 9

    color: hover.hovered
        ? "#2B2145"
        : "#211B3D"

    border.width: 1

    border.color: entry.critical
        ? accent
        : hover.hovered
            ? Theme.purple
            : "#35264F"

    Behavior on color {
        ColorAnimation {
            duration: 140
        }
    }

    Behavior on border.color {
        ColorAnimation {
            duration: 140
        }
    }

    HoverHandler {
        id: hover
    }

    ColumnLayout {
        id: content

        x: 14
        y: 14

        width: root.width - 28

        spacing: 10

        RowLayout {
            Layout.fillWidth: true

            spacing: 12

            Rectangle {
                Layout.preferredWidth: 38
                Layout.preferredHeight: 38

                radius: 7
                color: Theme.background

                Image {
                    id: appIcon

                    anchors.centerIn: parent

                    width: 28
                    height: 28

                    source: root.iconSource

                    visible: status === Image.Ready

                    fillMode: Image.PreserveAspectFit
                }

                Text {
                    anchors.centerIn: parent

                    visible: appIcon.status !== Image.Ready

                    text: "◈"

                    color: root.accent
                    font.family: Theme.fontFamily
                    font.pixelSize: 25
                }
            }

            ColumnLayout {
                Layout.fillWidth: true

                spacing: 4

                Text {
                    Layout.fillWidth: true

                    text: root.entry.appName.toUpperCase()

                    textFormat: Text.PlainText

                    color: root.accent
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    font.bold: true

                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true

                    text: root.entry.summary

                    textFormat: Text.PlainText

                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                    font.bold: true

                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                Layout.preferredWidth: 24
                Layout.preferredHeight: 24

                Layout.alignment: Qt.AlignTop

                radius: 5

                color: removeMouse.containsMouse
                    ? "#49304F"
                    : "transparent"

                Text {
                    anchors.centerIn: parent

                    text: "×"

                    color: removeMouse.containsMouse
                        ? Theme.pink
                        : Theme.muted

                    font.pixelSize: 19
                }

                MouseArea {
                    id: removeMouse

                    anchors.fill: parent

                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: Notifications.removeEntry(
                        root.entry.id
                    )
                }
            }
        }

        Text {
            Layout.fillWidth: true

            visible: text.length > 0

            text: root.entry.body
            textFormat: Text.PlainText

            color: "#BDB1D4"
            font.family: Theme.fontFamily
            font.pixelSize: 12

            wrapMode: Text.Wrap
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1

            color: "#35264F"
        }

        RowLayout {
            Layout.fillWidth: true

            Text {
                text: Qt.formatDateTime(
                    new Date(root.entry.timestamp),
                    "MMM dd · hh:mm AP"
                ).toUpperCase()

                color: "#A49ABF"
                font.family: Theme.fontFamily
                font.pixelSize: 10
            }

            Item {
                Layout.fillWidth: true
            }

            Text {
                text: root.entry.critical
                    ? "PRIORITY"
                    : "ARCHIVED"

                color: root.entry.critical
                    ? root.accent
                    : Theme.muted

                font.family: Theme.fontFamily
                font.pixelSize: 10
            }
        }
    }
}
