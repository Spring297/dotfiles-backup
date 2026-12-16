import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell.Services.Pipewire
import "../../theme"

ColumnLayout {
    id: root

    readonly property var sink:
        Pipewire.defaultAudioSink

    readonly property var source:
        Pipewire.defaultAudioSource

    spacing: 12

    PwObjectTracker {
        objects: [root.sink, root.source].filter(
            node => node !== null && node !== undefined
        )
    }

    Text {
        text: "01 // AUDIO TRANSMISSION"

        color: Theme.muted
        font.family: Theme.fontFamily
        font.pixelSize: 11
        font.bold: true
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 14

        Rectangle {
            implicitWidth: 38
            implicitHeight: 38

            radius: 8

            color: volumeMouse.containsMouse
                ? "#35264F"
                : "#211A37"

            Text {
                anchors.centerIn: parent

                text: root.sink?.audio?.muted
                    ? "󰝟"
                    : "󰕾"

                color: Theme.pink
                font.family: Theme.fontFamily
                font.pixelSize: 22
            }

            MouseArea {
                id: volumeMouse

                anchors.fill: parent

                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                onClicked: {
                    if (root.sink?.audio) {
                        root.sink.audio.muted =
                            !root.sink.audio.muted
                    }
                }
            }

            Behavior on color {
                ColorAnimation {
                    duration: 140
                }
            }
        }

        Slider {
            id: volumeSlider

            Layout.fillWidth: true

            from: 0
            to: 1

            enabled: root.sink?.audio != null

            value: root.sink?.audio?.volume ?? 0

            onMoved: {
                if (root.sink?.audio)
                    root.sink.audio.volume = value
            }

            background: Rectangle {
                x: volumeSlider.leftPadding

                y: volumeSlider.topPadding
                    + (volumeSlider.availableHeight
                    - height) / 2

                width: volumeSlider.availableWidth
                height: 6

                radius: 3
                color: "#35264F"

                Rectangle {
                    width: volumeSlider.visualPosition
                        * parent.width

                    height: parent.height
                    radius: 3

                    color: Theme.pink
                }
            }

            handle: Rectangle {
                x: volumeSlider.leftPadding
                    + volumeSlider.visualPosition
                    * (volumeSlider.availableWidth
                    - width)

                y: volumeSlider.topPadding
                    + (volumeSlider.availableHeight
                    - height) / 2

                implicitWidth: 14
                implicitHeight: 14

                radius: 7
                color: Theme.pink

                border.width: 2
                border.color: Theme.foreground
            }
        }

        Text {
            Layout.preferredWidth: 44

            text: Math.round(
                (root.sink?.audio?.volume ?? 0) * 100
            ) + "%"

            horizontalAlignment: Text.AlignRight

            color: Theme.pink
            font.family: Theme.fontFamily
            font.pixelSize: 13
            font.bold: true
        }
    }

    Text {
        Layout.fillWidth: true

        text: "OUTPUT // " + (
            root.sink?.description
            || root.sink?.name
            || "NO DEVICE"
        ).toUpperCase()

        elide: Text.ElideRight

        color: Theme.muted
        font.family: Theme.fontFamily
        font.pixelSize: 10
    }

    // Midnight Mixer

    AppMixer {
        Layout.fillWidth: true
    }

    Rectangle {
        Layout.fillWidth: true

        implicitHeight: 1
        color: "#35264F"
    }

    Rectangle {
        Layout.fillWidth: true

        implicitHeight: 54
        radius: 8

        color: micMouse.containsMouse
            ? "#35264F"
            : "#211A37"

        border.width: 1

        border.color: root.source?.audio?.muted
            ? Theme.muted
            : Theme.purple

        RowLayout {
            anchors.fill: parent
            anchors.margins: 12

            spacing: 12

            Text {
                text: root.source?.audio?.muted
                    ? "󰍭"
                    : "󰍬"

                color: Theme.blue
                font.family: Theme.fontFamily
                font.pixelSize: 22
            }

            ColumnLayout {
                Layout.fillWidth: true

                spacing: 3

                Text {
                    text: "MICROPHONE"

                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                    font.bold: true
                }

                Text {
                    text: !root.source?.audio
                        ? "No input device"
                        : root.source.audio.muted
                            ? "Transmission muted"
                            : "Transmission enabled"

                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                }
            }

            Rectangle {
                implicitWidth: 7
                implicitHeight: 7

                radius: 4

                color: root.source?.audio
                    && !root.source.audio.muted
                    ? "#A8E6CF"
                    : Theme.muted
            }
        }

        MouseArea {
            id: micMouse

            anchors.fill: parent

            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            onClicked: {
                if (root.source?.audio) {
                    root.source.audio.muted =
                        !root.source.audio.muted
                }
            }
        }

        Behavior on color {
            ColorAnimation {
                duration: 140
            }
        }
    }
}
