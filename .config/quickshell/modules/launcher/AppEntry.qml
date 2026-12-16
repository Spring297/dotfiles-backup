import Quickshell
import QtQuick
import QtQuick.Layouts
import "../../theme"

Rectangle {
    id: root

    required property var entry
    required property bool selected

    signal activated()
    signal hovered()

    readonly property string appIcon: entry.icon || ""

    readonly property string resolvedIcon: appIcon.length > 0
        ? Quickshell.iconPath(appIcon, true)
        : ""

    readonly property string genericIcon:
        Quickshell.iconPath("application-x-executable", true)

    implicitHeight: 58

    radius: 8

    color: selected
        ? "#35264F"
        : "transparent"

    border.width: 1
    border.color: selected
        ? Theme.purple
        : "transparent"

    Behavior on color {
        ColorAnimation {
            duration: 120
        }
    }

    Behavior on border.color {
        ColorAnimation {
            duration: 120
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter

        width: 3
        height: parent.height - 16
        radius: 2

        color: Theme.pink
        opacity: root.selected ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: 120
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 14

        spacing: 14

        Rectangle {
            id: iconContainer

            Layout.preferredWidth: 40
            Layout.preferredHeight: 40

            radius: 8
            color: "#211B3D"

            // Primary application icon

            Image {
                id: primaryIcon

                anchors.centerIn: parent

                width: 30
                height: 30

                source: root.resolvedIcon

                visible: status === Image.Ready

                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            // Generic theme fallback

            Image {
                id: fallbackIcon

                anchors.centerIn: parent

                width: 30
                height: 30

                source: primaryIcon.status !== Image.Ready
                    ? root.genericIcon
                    : ""

                visible: primaryIcon.status !== Image.Ready
                    && status === Image.Ready

                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            // Native Midnight Radio fallback

            Item {
                anchors.centerIn: parent

                width: 30
                height: 30

                visible: primaryIcon.status !== Image.Ready
                    && fallbackIcon.status !== Image.Ready

                Rectangle {
                    anchors.centerIn: parent

                    width: 21
                    height: 21

                    rotation: 45

                    color: "transparent"

                    border.width: 2
                    border.color: Theme.pink
                }

                Rectangle {
                    anchors.centerIn: parent

                    width: 11
                    height: 11

                    rotation: 45

                    color: Theme.purple
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true

            spacing: 3

            Text {
                Layout.fillWidth: true

                text: root.entry.name

                color: Theme.foreground
                font.family: Theme.fontFamily
                font.pixelSize: 14
                font.bold: root.selected

                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true

                text: root.entry.comment
                    || root.entry.genericName
                    || "Application"

                color: "#A49ABF"
                font.family: Theme.fontFamily
                font.pixelSize: 11

                elide: Text.ElideRight
            }
        }

        Text {
            text: "↵"

            color: Theme.pink
            font.family: Theme.fontFamily
            font.pixelSize: 20

            opacity: root.selected ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 120
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent

        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onEntered: root.hovered()
        onClicked: root.activated()
    }
}
