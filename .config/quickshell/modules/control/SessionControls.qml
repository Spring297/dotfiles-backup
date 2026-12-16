import Quickshell
import QtQuick
import QtQuick.Layouts
import "../../theme"

ColumnLayout {
    id: root

    signal closeRequested()

    property string pendingAction: ""

    spacing: 10

    readonly property var actions: [
        {
            name: "LOCK",
            glyph: "󰌾",
            accent: "#68B8FF",
            confirm: false
        },
        {
            name: "SUSPEND",
            glyph: "󰒲",
            accent: "#B56CFF",
            confirm: true
        },
        {
            name: "LOG OUT",
            glyph: "󰍃",
            accent: "#F58BD8",
            confirm: true
        },
        {
            name: "REBOOT",
            glyph: "󰜉",
            accent: "#FFBF69",
            confirm: true
        },
        {
            name: "SHUTDOWN",
            glyph: "󰐥",
            accent: "#FF527D",
            confirm: true
        },
        {
            name: "DISPLAY OFF",
            glyph: "󰍹",
            accent: "#857B9F",
            confirm: false
        }
    ]

    function reset() {
        pendingAction = ""
    }

    function execute(action) {
        root.reset()
        root.closeRequested()

        switch (action) {
        case "LOCK":
            Quickshell.execDetached(["env", "QS_DISABLE_FILE_WATCHER=1", "quickshell", "--no-duplicate", "-p", "/home/Spring/.config/midnight-security/shell.qml"])
            break

        case "SUSPEND":
            Quickshell.execDetached([
                "sh", "-c",
                "swaylock -f && systemctl suspend"
            ])
            break

        case "LOG OUT":
            Quickshell.execDetached([
                "niri", "msg", "action",
                "quit", "--skip-confirmation"
            ])
            break

        case "REBOOT":
            Quickshell.execDetached([
                "systemctl", "reboot"
            ])
            break

        case "SHUTDOWN":
            Quickshell.execDetached([
                "systemctl", "poweroff"
            ])
            break

        case "DISPLAY OFF":
            Quickshell.execDetached([
                "niri", "msg", "action",
                "power-off-monitors"
            ])
            break
        }
    }

    Text {
        text: "04 // SESSION MANAGEMENT"

        color: Theme.muted
        font.family: Theme.fontFamily
        font.pixelSize: 11
        font.bold: true
    }

    GridLayout {
        Layout.fillWidth: true

        columns: 3
        columnSpacing: 8
        rowSpacing: 8

        Repeater {
            model: root.actions

            Rectangle {
                id: actionButton

                required property var modelData

                readonly property bool selected:
                    root.pendingAction === modelData.name

                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.preferredHeight: 72

                radius: 8

                color: actionMouse.containsMouse
                    || selected
                    ? "#35264F"
                    : "#211A37"

                border.width: 1

                border.color:
                    actionMouse.containsMouse || selected
                    ? modelData.accent
                    : "#35264F"

                Column {
                    anchors.centerIn: parent

                    spacing: 6

                    Text {
                        anchors.horizontalCenter:
                            parent.horizontalCenter

                        text: actionButton.modelData.glyph

                        color: actionButton.modelData.accent

                        font.family: Theme.fontFamily
                        font.pixelSize: 25

                        scale: actionMouse.containsMouse
                            ? 1.12
                            : 1.0

                        Behavior on scale {
                            NumberAnimation {
                                duration: 160
                                easing.type: Easing.OutCubic
                            }
                        }
                    }

                    Text {
                        anchors.horizontalCenter:
                            parent.horizontalCenter

                        text: actionButton.modelData.name

                        color: actionButton.modelData.accent

                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                        font.bold: true
                    }
                }

                MouseArea {
                    id: actionMouse

                    anchors.fill: parent

                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        if (actionButton.modelData.confirm) {
                            root.pendingAction =
                                actionButton.selected
                                ? ""
                                : actionButton.modelData.name
                        } else {
                            root.execute(
                                actionButton.modelData.name
                            )
                        }
                    }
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
        }
    }

    // Operator authorization

    Item {
        id: authorizationArea

        Layout.fillWidth: true

        implicitHeight: root.pendingAction !== ""
            ? authorizationContent.implicitHeight + 24
            : 0

        opacity: root.pendingAction !== "" ? 1 : 0

        clip: true
        enabled: root.pendingAction !== ""

        Behavior on implicitHeight {
            NumberAnimation {
                duration: 280
                easing.type: Easing.OutCubic
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: 180
            }
        }

        Rectangle {
            anchors.fill: parent

            radius: 8

            color: "#201B2C"

            border.width: 1
            border.color: "#FFBF69"

            ColumnLayout {
                id: authorizationContent

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top

                anchors.margins: 12

                spacing: 10

                Text {
                    text: "◈ OPERATOR AUTHORIZATION"

                    color: "#FFBF69"
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.bold: true
                }

                Text {
                    Layout.fillWidth: true

                    text: "Initiate "
                        + root.pendingAction.toLowerCase()
                        + " sequence?"

                    wrapMode: Text.WordWrap

                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                }

                Text {
                    Layout.fillWidth: true

                    text: root.pendingAction === "SUSPEND"
                        ? "Session will be locked."
                        : "Save any unsaved work first."

                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true

                    spacing: 8

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1

                        implicitHeight: 32
                        radius: 6

                        color: abortMouse.containsMouse
                            ? "#35264F"
                            : "#17132F"

                        border.width: 1
                        border.color: Theme.purple

                        Text {
                            anchors.centerIn: parent

                            text: "ABORT"

                            color: Theme.foreground
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            font.bold: true
                        }

                        MouseArea {
                            id: abortMouse

                            anchors.fill: parent

                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: root.reset()
                        }

                        Behavior on color {
                            ColorAnimation {
                                duration: 140
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1

                        implicitHeight: 32
                        radius: 6

                        color: authorizeMouse.containsMouse
                            ? "#FFBF69"
                            : "#493626"

                        border.width: 1
                        border.color: "#FFBF69"

                        Text {
                            anchors.centerIn: parent

                            text: "AUTHORIZE"

                            color: authorizeMouse.containsMouse
                                ? Theme.background
                                : "#FFBF69"

                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            font.bold: true
                        }

                        MouseArea {
                            id: authorizeMouse

                            anchors.fill: parent

                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                if (root.pendingAction !== "")
                                    root.execute(
                                        root.pendingAction
                                    )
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
}
