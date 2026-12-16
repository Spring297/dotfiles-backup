import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../services"

PanelWindow {
    id: root

    required property var modelData

    readonly property bool active:
        Frequency.shown
        && Frequency.targetScreen === screen

    screen: modelData

    anchors {
        bottom: true
    }

    margins {
        bottom: 48
    }

    implicitWidth: 380
    implicitHeight: panel.height + 22

    color: "transparent"

    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.layer: WlrLayer.Overlay

    WlrLayershell.keyboardFocus:
        WlrKeyboardFocus.None

    // Completely click-through.

    mask: Region {}

    visible: active || panel.opacity > 0

    Rectangle {
        id: panel

        width: parent.width - 4
        height: frequencyContent.implicitHeight + 32

        anchors.horizontalCenter:
            parent.horizontalCenter

        anchors.top: parent.top
        anchors.topMargin: 2

        radius: Theme.radius

        color: Theme.surface

        border.width: 1

        border.color: Frequency.muted
            ? "#FF527D"
            : Theme.purple

        opacity: root.active ? 1 : 0

        transform: Translate {
            y: root.active ? 0 : 20

            Behavior on y {
                NumberAnimation {
                    duration: 280
                    easing.type: Easing.OutCubic
                }
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: 200
            }
        }

        Behavior on border.color {
            ColorAnimation {
                duration: 180
            }
        }

        ColumnLayout {
            id: frequencyContent

 
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 16

            spacing: 10

            // Station identification

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "◈ M I D N I G H T  F R E Q U E N C Y"

                    color: Theme.pink
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.bold: true
                }

                Item {
                    Layout.fillWidth: true
                }

                Text {
                    text: Frequency.mode === "input"
                        ? "02"
                        : "01"

                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: "#35264F"
            }

            RowLayout {
                Layout.fillWidth: true

                spacing: 16

                // Dynamic audio icon

                Text {
                    Layout.preferredWidth: 42
                    Layout.alignment: Qt.AlignVCenter

                    horizontalAlignment:
                        Text.AlignHCenter

                    text: {
                        if (Frequency.mode === "input")
                            return Frequency.muted
                                ? "󰍭"
                                : "󰍬"

                        if (Frequency.muted
                            || Frequency.volume === 0)
                            return "󰝟"

                        if (Frequency.volume < 0.33)
                            return "󰕿"

                        if (Frequency.volume < 0.66)
                            return "󰖀"

                        return "󰕾"
                    }

                    color: Frequency.muted
                        ? "#FF527D"
                        : Theme.pink

                    font.family: Theme.fontFamily
                    font.pixelSize: 32

                    Behavior on color {
                        ColorAnimation {
                            duration: 180
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true

                    spacing: 7

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: Frequency.mode === "input"
                                ? "MICROPHONE"
                                : "MASTER OUTPUT"

                            color: Theme.foreground
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            font.bold: true
                        }

                        Item {
                            Layout.fillWidth: true
                        }

                        Text {
                            text: Frequency.muted
                                ? "MUTED"
                                : Math.round(
                                    Frequency.volume * 100
                                ) + "%"

                            color: Frequency.muted
                                ? "#FF527D"
                                : Theme.pink

                            font.family: Theme.fontFamily
                            font.pixelSize: 16
                            font.bold: true
                        }
                    }

                    // Animated frequency meter

                    Rectangle {
                        Layout.fillWidth: true

                        implicitHeight: 8
                        radius: 4

                        color: "#35264F"

                        Rectangle {
                            height: parent.height

                            width: Frequency.muted
                                ? 0
                                : parent.width * Math.max(
                                    0,
                                    Math.min(
                                        1,
                                        Frequency.volume
                                    )
                                )

                            radius: 4

                            gradient: Gradient {
                                orientation:
                                    Gradient.Horizontal

                                GradientStop {
                                    position: 0
                                    color: Theme.blue
                                }

                                GradientStop {
                                    position: 0.5
                                    color: Theme.purple
                                }

                                GradientStop {
                                    position: 1
                                    color: Theme.pink
                                }
                            }

                            Behavior on width {
                                NumberAnimation {
                                    duration: 180

                                    easing.type:
                                        Easing.OutCubic
                                }
                            }
                        }
                    }

                    Text {
                        Layout.fillWidth: true

                        text: Frequency.deviceName
                            .toUpperCase()

                        elide: Text.ElideRight

                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: Frequency.muted
                        ? "● TRANSMISSION MUTED"
                        : "● TRANSMISSION ACTIVE"

                    color: Frequency.muted
                        ? "#FF527D"
                        : "#A8E6CF"

                    font.family: Theme.fontFamily
                    font.pixelSize: 9
                }

                Item {
                    Layout.fillWidth: true
                }

                Text {
                    text: "SIGNAL // AUDIO"

                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 9
                }
            }
        }
    }
}
