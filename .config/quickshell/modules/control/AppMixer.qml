import Quickshell
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../../theme"

ColumnLayout {
    id: root

    property bool expanded: false

    readonly property var streams:
        Pipewire.nodes.values.filter(
            node => node.isStream
                && node.isSink
                && node.audio !== null
        )

    spacing: 8

    PwObjectTracker {
        objects: root.expanded ? root.streams : []
    }

    // Collapsible mixer header

    Rectangle {
        Layout.fillWidth: true

        implicitHeight: 54
        radius: 8

        color: headerMouse.containsMouse
            ? "#35264F"
            : "#211A37"

        border.width: 1
        border.color: root.expanded
            ? Theme.purple
            : "#35264F"

        RowLayout {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter

            height: implicitHeight
            
            spacing: 12

            Text {
                text: "󰕾"

                color: Theme.pink
                font.family: Theme.fontFamily
                font.pixelSize: 22
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 3

                Text {
                    text: "M I D N I G H T  M I X E R"

                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                    font.bold: true
                }

                Text {
                    text: root.streams.length
                        + " playback stream"
                        + (root.streams.length === 1
                            ? "" : "s")

                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                }
            }

            Text {
                text: "⌄"

                color: Theme.purple
                font.pixelSize: 22

                rotation: root.expanded ? 180 : 0

                Behavior on rotation {
                    NumberAnimation {
                        duration: 220
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }

        MouseArea {
            id: headerMouse

            anchors.fill: parent

            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            onClicked: root.expanded = !root.expanded
        }

        Behavior on color {
            ColorAnimation {
                duration: 140
            }
        }

        Behavior on border.color {
            ColorAnimation {
                duration: 180
            }
        }
    }

    // Animated expandable region

    Item {
        id: mixerArea

        Layout.fillWidth: true

        implicitHeight: root.expanded
            ? Math.min(streamList.contentHeight, 280)
            : 0

        opacity: root.expanded ? 1 : 0

        clip: true

        Behavior on implicitHeight {
            NumberAnimation {
                duration: 300
                easing.type: Easing.OutCubic
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: 180
            }
        }

        Flickable {
            id: streamList

            anchors.fill: parent

            contentWidth: width
            contentHeight: streamColumn.implicitHeight

            boundsBehavior: Flickable.StopAtBounds

            interactive: root.expanded
                && contentHeight > height

            ScrollBar.vertical: ScrollBar {
                policy: ScrollBar.AsNeeded
            }

            ColumnLayout {
                id: streamColumn

                width: streamList.width - 10
                spacing: 8

                Text {
                    Layout.fillWidth: true

                    visible: root.streams.length === 0

                    text: "NO ACTIVE TRANSMISSIONS"

                    horizontalAlignment: Text.AlignHCenter

                    topPadding: 14
                    bottomPadding: 14

                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }

                Repeater {
                    model: root.streams

                    Rectangle {
                        id: streamCard

                        required property var modelData

                        readonly property var node:
                            modelData

                        readonly property var audio:
                            node.audio

                        readonly property string appName:
                            node.ready
                                ? (node.properties["application.name"]
                                    || node.description
                                    || node.name
                                    || "Unknown application")
                                : (node.description
                                    || node.name
                                    || "Connecting...")

                        readonly property string appIcon:
                            node.ready
                                ? (node.properties["application.icon-name"]
                                    || "audio-x-generic")
                                : "audio-x-generic"

                        Layout.fillWidth: true

                        implicitHeight: 78
                        radius: 8

                        color: "#19152D"

                        border.width: 1
                        border.color: "#35264F"

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 10

                            spacing: 5

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                Image {
                                    id: iconImage

                                    Layout.preferredWidth: 24
                                    Layout.preferredHeight: 24

                                    source: Quickshell.iconPath(
                                        streamCard.appIcon,
                                        "audio-x-generic"
                                    )

                                    fillMode: Image.PreserveAspectFit
                                }

                                Text {
                                    Layout.fillWidth: true

                                    text: streamCard.appName

                                    elide: Text.ElideRight

                                    color: Theme.foreground
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 12
                                    font.bold: true
                                }

                                Text {
                                    text: Math.round(
                                        (streamCard.node.ready
                                            ? streamCard.audio.volume
                                            : 0) * 100
                                    ) + "%"

                                    color: Theme.pink
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 12
                                    font.bold: true
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                Rectangle {
                                    implicitWidth: 28
                                    implicitHeight: 28
                                    radius: 6

                                    color: muteMouse.containsMouse
                                        ? "#35264F"
                                        : "#211A37"

                                    Text {
                                        anchors.centerIn: parent

                                        text: streamCard.node.ready
                                            && streamCard.audio.muted
                                            ? "󰝟"
                                            : "󰕾"

                                        color: streamCard.node.ready
                                            && streamCard.audio.muted
                                            ? Theme.muted
                                            : Theme.pink

                                        font.family: Theme.fontFamily
                                        font.pixelSize: 18
                                    }

                                    MouseArea {
                                        id: muteMouse

                                        anchors.fill: parent

                                        enabled: root.expanded
                                            && streamCard.node.ready

                                        hoverEnabled: true

                                        cursorShape:
                                            Qt.PointingHandCursor

                                        onClicked: {
                                            streamCard.audio.muted =
                                                !streamCard.audio.muted
                                        }
                                    }
                                }

                                Slider {
                                    id: appSlider

                                    Layout.fillWidth: true

                                    from: 0
                                    to: 1

                                    enabled: root.expanded
                                        && streamCard.node.ready

                                    value: streamCard.node.ready
                                        ? streamCard.audio.volume
                                        : 0

                                    onMoved: {
                                        if (streamCard.node.ready)
                                            streamCard.audio.volume =
                                                value
                                    }

                                    background: Rectangle {
                                        x: appSlider.leftPadding

                                        y: appSlider.topPadding
                                            + (appSlider.availableHeight
                                            - height) / 2

                                        width: appSlider.availableWidth
                                        height: 5

                                        radius: 3
                                        color: "#35264F"

                                        Rectangle {
                                            width: parent.width
                                                * appSlider.visualPosition

                                            height: parent.height
                                            radius: 3

                                            color: streamCard.audio.muted
                                                ? Theme.muted
                                                : Theme.purple
                                        }
                                    }

                                    handle: Rectangle {
                                        x: appSlider.leftPadding
                                            + appSlider.visualPosition
                                            * (appSlider.availableWidth
                                            - width)

                                        y: appSlider.topPadding
                                            + (appSlider.availableHeight
                                            - height) / 2

                                        implicitWidth: 12
                                        implicitHeight: 12

                                        radius: 6

                                        color: Theme.pink

                                        border.width: 1
                                        border.color: Theme.foreground
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
