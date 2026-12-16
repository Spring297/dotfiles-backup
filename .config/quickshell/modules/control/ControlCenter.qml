import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../../theme"
import "../../services"

PanelWindow {
    id: root

    required property var outputScreen

    property bool opened: false

    screen: outputScreen

    visible: opened || closeAnimation.running

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"

    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.layer: WlrLayer.Overlay

    WlrLayershell.keyboardFocus:
        WlrKeyboardFocus.Exclusive

    function toggle() {
        if (opened)
            close()
        else
            open()
    }

    function open() {
        closeAnimation.stop()

        sessionControls.reset()
        scrollArea.contentY = 0

        opened = true

        openAnimation.restart()
        keyboardHandler.forceActiveFocus()
    }

    function close() {
        openAnimation.stop()

        sessionControls.reset()
        midnightTray.reset
        
        closeAnimation.restart()
        opened = false
    }

    Item {
        id: keyboardHandler

        anchors.fill: parent
        focus: true

        Keys.onEscapePressed: {
            if (sessionControls.pendingAction !== "")
                sessionControls.reset()
            else
                root.close()
        }

        Rectangle {
            id: backdrop

            anchors.fill: parent

            color: "#080914"
            opacity: 0

            MouseArea {
                anchors.fill: parent
                onClicked: root.close()
            }
        }

        Rectangle {
            id: panel

            width: 440

            height: Math.min(
                content.implicitHeight + 48,
                parent.height
                    - anchors.topMargin
                    - Theme.margin * 2
            )

            anchors.horizontalCenter:
                parent.horizontalCenter

            anchors.top: parent.top

            anchors.topMargin:
                Theme.barHeight + Theme.margin * 3

            radius: 14

            color: Theme.surface

            border.width: 1
            border.color: Theme.purple

            opacity: 0
            clip: true

            transform: Translate {
                id: slide
                y: -18
            }

            MouseArea {
                anchors.fill: parent
            }

            Flickable {
                id: scrollArea

                anchors.fill: parent
                anchors.margins: 24

                contentWidth: width
                contentHeight: content.implicitHeight

                clip: true

                boundsBehavior: Flickable.StopAtBounds

                interactive: contentHeight > height

                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AsNeeded
                }

                ColumnLayout {
                    id: content

                    width: scrollArea.width

                    spacing: 16

                    // Station identification

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: "◈ M I D N I G H T"

                            color: Theme.pink
                            font.family: Theme.fontFamily
                            font.pixelSize: 20
                            font.bold: true
                        }

                        Item {
                            Layout.fillWidth: true
                        }

                        Text {
                            text: "×"

                            color: closeMouse.containsMouse
                                ? Theme.pink
                                : Theme.muted

                            font.pixelSize: 24

                            MouseArea {
                                id: closeMouse

                                anchors.fill: parent

                                hoverEnabled: true

                                cursorShape:
                                    Qt.PointingHandCursor

                                onClicked: root.close()
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: "C O N T R O L // 01"

                            color: Theme.purple
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                        }

                        Item {
                            Layout.fillWidth: true
                        }

                        Text {
                            text: "● CONNECTED"

                            color: "#A8E6CF"
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            font.bold: true
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true

                        implicitHeight: 1
                        color: "#35264F"
                    }

                    AudioControls {
                        Layout.fillWidth: true
                    }

                    Playback {
                        id: playback

                         
                        Layout.fillWidth: true

                        }


                    Rectangle {
                        Layout.fillWidth: true

                        implicitHeight: 1
                        color: "#35264F"
                    }

                    // Notification controls

                    Text {
                        text: "02 // SIGNAL MANAGEMENT"

                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        font.bold: true
                    }

                    Rectangle {
                        Layout.fillWidth: true

                        implicitHeight: 62
                        radius: 8

                        color: dndMouse.containsMouse
                            ? "#35264F"
                            : Notifications.doNotDisturb
                                ? "#29203F"
                                : "#211A37"

                        border.width: 1

                        border.color:
                            Notifications.doNotDisturb
                                ? Theme.pink
                                : "#35264F"

                        RowLayout {
                            anchors.left: parent.left
                            anchors.right: parent.right

                            anchors.leftMargin: 12
                            anchors.rightMargin: 12

                            anchors.verticalCenter:
                                parent.verticalCenter

                            height: implicitHeight

                            spacing: 12

                            Text {
                                Layout.alignment:
                                    Qt.AlignVCenter

                                text:
                                    Notifications.doNotDisturb
                                    ? "󰂛"
                                    : "󰂚"

                                color: Theme.pink
                                font.family: Theme.fontFamily
                                font.pixelSize: 22
                            }

                            ColumnLayout {
                                Layout.fillWidth: true

                                Layout.alignment:
                                    Qt.AlignVCenter

                                spacing: 4

                                Text {
                                    text: "DO NOT DISTURB"

                                    color: Theme.foreground
                                    font.family:
                                        Theme.fontFamily

                                    font.pixelSize: 12
                                    font.bold: true
                                }

                                Text {
                                    text:
                                        Notifications.doNotDisturb
                                        ? "Signals suppressed"
                                        : "Receiving signals"

                                    color: Theme.muted
                                    font.family:
                                        Theme.fontFamily

                                    font.pixelSize: 10
                                }
                            }

                            Rectangle {
                                Layout.alignment:
                                    Qt.AlignVCenter

                                implicitWidth: 34
                                implicitHeight: 18

                                radius: 9

                                color:
                                    Notifications.doNotDisturb
                                    ? Theme.purple
                                    : "#35264F"

                                Rectangle {
                                    width: 12
                                    height: 12
                                    radius: 6

                                    anchors.verticalCenter:
                                        parent.verticalCenter

                                    x: Notifications.doNotDisturb
                                        ? parent.width
                                            - width - 3
                                        : 3

                                    color: Theme.foreground

                                    Behavior on x {
                                        NumberAnimation {
                                            duration: 180

                                            easing.type:
                                                Easing.OutCubic
                                        }
                                    }
                                }

                                Behavior on color {
                                    ColorAnimation {
                                        duration: 180
                                    }
                                }
                            }
                        }

                        MouseArea {
                            id: dndMouse

                            anchors.fill: parent

                            hoverEnabled: true

                            cursorShape:
                                Qt.PointingHandCursor

                            onClicked: {
                                Notifications.doNotDisturb =
                                    !Notifications.doNotDisturb
                            }
                        }

                        Behavior on color {
                            ColorAnimation {
                                duration: 140
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true

                        implicitHeight: 1
                        color: "#35264F"
                    }

                    
                    Tray { 
                        id: midnightTray


                        Layout.fillWidth: true


                        parentWindow: root

                    }
                    
                    // Session management

                    SessionControls {
                        id: sessionControls

                        Layout.fillWidth: true

                        onCloseRequested: root.close()
                    }
                      
                    IdleControls {
                        Layout.fillWidth: true 

                    }


                    Rectangle {
                        Layout.fillWidth: true

                        implicitHeight: 1
                        color: "#35264F"
                    }

                    Text {
                        text:
                            sessionControls.pendingAction !== ""
                            ? "◈ AWAITING AUTHORIZATION"
                            : "◈ AWAITING OPERATOR INPUT"

                        color:
                            sessionControls.pendingAction !== ""
                            ? "#FFBF69"
                            : Theme.muted

                        font.family: Theme.fontFamily
                        font.pixelSize: 10

                        Behavior on color {
                            ColorAnimation {
                                duration: 180
                            }
                        }
                    }
                }
            }
        }
    }

    ParallelAnimation {
        id: openAnimation

        NumberAnimation {
            target: backdrop
            property: "opacity"
            to: 0.25
            duration: 180
        }

        NumberAnimation {
            target: panel
            property: "opacity"
            to: 1
            duration: 200
        }

        NumberAnimation {
            target: slide
            property: "y"
            to: 0
            duration: 300
            easing.type: Easing.OutCubic
        }
    }

    ParallelAnimation {
        id: closeAnimation

        NumberAnimation {
            target: backdrop
            property: "opacity"
            to: 0
            duration: 160
        }

        NumberAnimation {
            target: panel
            property: "opacity"
            to: 0
            duration: 160
        }

        NumberAnimation {
            target: slide
            property: "y"
            to: -18
            duration: 200
            easing.type: Easing.InCubic
        }
    }
}
