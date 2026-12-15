import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../services"

RowLayout {
    id: root

    spacing: 14

    // Station name
    Text {
        text: "M I D N I G H T  R A D I O"

        color: Theme.pink
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        font.bold: true
    }

    // Separator
    Rectangle {
        visible: Audio.active

        Layout.preferredWidth: 1
        Layout.preferredHeight: 22

        color: Theme.purple
        opacity: 0.4
    }

    // Broadcast indicator
    RowLayout {
        visible: Audio.active
        spacing: 8

        Rectangle {
            id: indicator

            Layout.preferredWidth: 8
            Layout.preferredHeight: 8

            radius: 4
            color: "#FF527D"

            SequentialAnimation on opacity {
                running: Audio.active
                loops: Animation.Infinite

                NumberAnimation {
                    from: 1.0
                    to: 0.45
                    duration: 1000
                    easing.type: Easing.InOutSine
                }

                NumberAnimation {
                    from: 0.45
                    to: 1.0
                    duration: 1000
                    easing.type: Easing.InOutSine
                }
            }
        }

        Text {
            text: "ON AIR"

            color: "#FF7599"
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize - 2
            font.bold: true
        }
    }

    // Audio spectrum
    Item {
        visible: Audio.active

        Layout.preferredWidth: 82
        Layout.preferredHeight: 28

        Row {
            anchors.centerIn: parent
            spacing: 3

            Repeater {
                model: Audio.barCount

                Item {
                    id: slot

                    required property int index

                    width: 4
                    height: 28

                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: parent.width
                        height: Math.max(
                            3,
                            (Audio.bars[slot.index] || 0) * 28
                        )

                        radius: 2

                        gradient: Gradient {
                            GradientStop {
                                position: 0
                                color: Theme.pink
                            }

                            GradientStop {
                                position: 0.5
                                color: Theme.purple
                            }

                            GradientStop {
                                position: 1
                                color: Theme.blue
                            }
                        }


                        Behavior on height {
                            SmoothedAnimation {
                                velocity: 60
                                reversingMode: SmoothedAnimation.Eased
                            }
                        }
                    }
                }
            }
        }
    }
}
