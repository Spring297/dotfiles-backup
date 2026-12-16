import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../services"

PanelWindow {
    id: root

    property var outputScreen: null
    property bool opened: false
    property bool rebooting: false
    property string errorMessage: ""

    readonly property color amber: "#FFD580"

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

        errorMessage = ""
        rebooting = false
        opened = true

        openAnimation.restart()
        keyboardHandler.forceActiveFocus()
    }

    function close() {
        openAnimation.stop()
        closeAnimation.restart()
        opened = false
    }

    Connections {
        target: Maintenance

        function onRebootRequiredChanged() {
            if (!Maintenance.rebootRequired && root.opened)
                root.close()
        }
    }

    Process {
        id: rebootProcess

        command: ["/usr/bin/systemctl", "reboot"]

        stderr: StdioCollector {
            id: rebootError
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                root.rebooting = false

                root.errorMessage =
                    rebootError.text.trim()
                    || "Restart request failed."
            }
        }
    }

    Item {
        id: keyboardHandler

        anchors.fill: parent
        focus: true

        Keys.onEscapePressed: {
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

            width: 420
            height: content.implicitHeight + 48

            anchors.top: parent.top
            anchors.topMargin:
                Theme.barHeight + Theme.margin * 3

            anchors.right: parent.right
            anchors.rightMargin: Theme.margin

            color: Theme.surface
            radius: 14
            border.width: 1
            border.color: root.amber

            opacity: 0
            clip: true

            transform: Translate {
                id: slide
                y: -14
            }

            MouseArea {
                anchors.fill: parent
            }

            ColumnLayout {
                id: content

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 24

                spacing: 16

                // Station identification

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: "◈ M I D N I G H T"

                        color: root.amber
                        font.family: Theme.fontFamily
                        font.pixelSize: 18
                        font.bold: true
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Text {
                        text: "×"

                        color: closeMouse.containsMouse
                            ? root.amber
                            : Theme.muted

                        font.pixelSize: 22

                        MouseArea {
                            id: closeMouse

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: root.close()
                        }
                    }
                }

                Text {
                    text: "M A I N T E N A N C E // 01"

                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }

                Rectangle {
                    Layout.fillWidth: true

                    implicitHeight: 1
                    color: "#493C29"
                }

                // Maintenance status

                Text {
                    Layout.fillWidth: true

                    text: root.rebooting
                        ? "END OF BROADCAST"
                        : "SYSTEM RESTART PENDING"

                    color: root.amber
                    font.family: Theme.fontFamily
                    font.pixelSize: 16
                    font.bold: true
                    wrapMode: Text.WordWrap
                }

                Text {
                    Layout.fillWidth: true

                    text: root.rebooting
                        ? "Restart sequence initiated..."
                        : "Restart to apply system changes."

                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                // Maintenance report

                Rectangle {
                    Layout.fillWidth: true

                    implicitHeight:
                        reportContent.implicitHeight + 28

                    color: Theme.background
                    radius: 8

                    border.width: 1
                    border.color: "#493C29"

                    ColumnLayout {
                        id: reportContent

                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 14

                        spacing: 10

                        Text {
                            text: "MAINTENANCE REPORT"

                            color: Theme.muted
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            font.bold: true
                        }

                        Repeater {
                            model: Maintenance.reasons

                            delegate: RowLayout {
                                required property string modelData

                                Layout.fillWidth: true
                                spacing: 8

                                Text {
                                    text: "◆"

                                    color: root.amber
                                    font.pixelSize: 10
                                }

                                Text {
                                    Layout.fillWidth: true

                                    text: modelData

                                    color: Theme.foreground
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 12
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true

                    text: "Save your work before ending the broadcast."

                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    wrapMode: Text.WordWrap
                }

                Text {
                    Layout.fillWidth: true

                    visible: root.errorMessage.length > 0

                    text: root.errorMessage

                    color: "#FF6B81"
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    wrapMode: Text.WordWrap
                }

                Rectangle {
                    Layout.fillWidth: true

                    implicitHeight: 1
                    color: "#493C29"
                }

                // Session controls

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Rectangle {
                        Layout.fillWidth: true

                        implicitHeight: 38
                        radius: 7

                        color: laterMouse.containsMouse
                            ? "#30283D"
                            : "transparent"

                        border.width: 1
                        border.color: Theme.muted

                        Text {
                            anchors.centerIn: parent

                            text: "RESTART LATER"

                            color: Theme.foreground
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            font.bold: true
                        }

                        MouseArea {
                            id: laterMouse

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            enabled: !root.rebooting

                            onClicked: root.close()
                        }

                        Behavior on color {
                            ColorAnimation {
                                duration: 140
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true

                        implicitHeight: 38
                        radius: 7

                        color: root.rebooting
                            ? "#493C29"
                            : restartMouse.containsMouse
                                ? "#FFE6B3"
                                : root.amber

                        Text {
                            anchors.centerIn: parent

                            text: root.rebooting
                                ? "RESTARTING..."
                                : "RESTART NOW"

                            color: root.rebooting
                                ? root.amber
                                : Theme.background

                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            font.bold: true
                        }

                        MouseArea {
                            id: restartMouse

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            enabled: !root.rebooting
                                && Maintenance.rebootRequired

                            onClicked: {
                                root.rebooting = true
                                root.errorMessage = ""
                                rebootProcess.running = true
                            }
                        }

                        Behavior on color {
                            ColorAnimation {
                                duration: 140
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
            to: 0.35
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
            duration: 280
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
            to: -14
            duration: 180
            easing.type: Easing.InCubic
        }
    }
}
