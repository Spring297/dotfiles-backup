import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../services"

PanelWindow {
    id: root

    property bool displayed: false
    property real reveal: 0

    screen: Notifications.logScreen
        || Quickshell.screens[0]

    visible: displayed

    anchors {
        top: true
        right: true
    }

    margins {
        top: Theme.barHeight + Theme.margin * 2
        right: Theme.margin
    }

    implicitWidth: 440

    implicitHeight: Math.min(
        620,
        screen ? screen.height - 90 : 620
    )

    color: "transparent"

    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.layer: WlrLayer.Overlay

    WlrLayershell.keyboardFocus:
        WlrKeyboardFocus.None

    mask: Region {
        item: drawer
    }

    function showLog() {
        hideAnimation.stop()

        displayed = true
        showAnimation.start()
    }

    function hideLog() {
        showAnimation.stop()
        hideAnimation.start()
    }

    Connections {
        target: Notifications

        function onLogOpenChanged() {
            if (Notifications.logOpen)
                root.showLog()
            else
                root.hideLog()
        }
    }

    Component.onCompleted: {
        if (Notifications.logOpen)
            showLog()
    }

    NumberAnimation {
        id: showAnimation

        target: root
        property: "reveal"

        to: 1
        duration: 280

        easing.type: Easing.OutCubic
    }

    NumberAnimation {
        id: hideAnimation

        target: root
        property: "reveal"

        to: 0
        duration: 220

        easing.type: Easing.InCubic

        onFinished: root.displayed = false
    }

    Item {
        id: drawer

        anchors.top: parent.top
        anchors.right: parent.right

        width: parent.width
        height: parent.height

        clip: true

        Rectangle {
            id: panel

            width: drawer.width
            height: drawer.height

            y: -40 * (1 - root.reveal)

            opacity: root.reveal

            enabled: Notifications.logOpen

            radius: Theme.radius
            color: Theme.surface

            border.width: 1
            border.color: Theme.purple

            antialiasing: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20

                spacing: 16

                // Station header

                RowLayout {
                    Layout.fillWidth: true

                    spacing: 12

                    Text {
                        text: "◈"

                        color: Theme.pink
                        font.family: Theme.fontFamily
                        font.pixelSize: 32
                    }

                    ColumnLayout {
                        Layout.fillWidth: true

                        spacing: 4

                        Text {
                            text: "M I D N I G H T"

                            color: Theme.pink
                            font.family: Theme.fontFamily
                            font.pixelSize: 20
                            font.bold: true
                        }

                        Text {
                            text: "D I S P A T C H // 02"

                            color: Theme.purple
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 26
                        Layout.preferredHeight: 26

                        radius: 6

                        color: closeMouse.containsMouse
                            ? "#35264F"
                            : "transparent"

                        Text {
                            anchors.centerIn: parent

                            text: "×"

                            color: closeMouse.containsMouse
                                ? Theme.pink
                                : Theme.muted

                            font.pixelSize: 22
                        }

                        MouseArea {
                            id: closeMouse

                            anchors.fill: parent

                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: Notifications.closeLog()
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1

                    color: "#35264F"
                }

                // Receiver status and DND

                RowLayout {
                    Layout.fillWidth: true

                    ColumnLayout {
                        Layout.fillWidth: true

                        spacing: 5

                        Text {
                            text: Notifications.doNotDisturb
                                ? "● RECEIVER MUTED"
                                : "● RECEIVER ONLINE"

                            color: Notifications.doNotDisturb
                                ? "#FFD580"
                                : "#A8E6CF"

                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            font.bold: true
                        }

                        Text {
                            text: String(
                                Notifications.history.length
                            ).padStart(2, "0")
                                + " ARCHIVED TRANSMISSIONS"

                            color: "#A49ABF"
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 88
                        Layout.preferredHeight: 30

                        radius: 6

                        color: Notifications.doNotDisturb
                            ? "#493C29"
                            : dndMouse.containsMouse
                                ? "#35264F"
                                : Theme.background

                        border.width: 1

                        border.color: Notifications.doNotDisturb
                            ? "#FFD580"
                            : Theme.purple

                        Behavior on color {
                            ColorAnimation {
                                duration: 140
                            }
                        }

                        Text {
                            anchors.centerIn: parent

                            text: Notifications.doNotDisturb
                                ? "DND ON"
                                : "DND OFF"

                            color: Notifications.doNotDisturb
                                ? "#FFD580"
                                : Theme.purple

                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            font.bold: true
                        }

                        MouseArea {
                            id: dndMouse

                            anchors.fill: parent

                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                Notifications.doNotDisturb =
                                    !Notifications.doNotDisturb
                            }
                        }
                    }
                }

                // Archive controls

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: "S I G N A L  L O G"

                        color: Theme.purple
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        font.bold: true
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Text {
                        text: "CLEAR LOG"

                        color: clearMouse.containsMouse
                            ? Theme.foreground
                            : Theme.pink

                        opacity: Notifications.history.length > 0
                            ? 1
                            : 0.35

                        font.family: Theme.fontFamily
                        font.pixelSize: 11

                        MouseArea {
                            id: clearMouse

                            anchors.fill: parent

                            enabled: Notifications.history.length > 0

                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: Notifications.clearHistory()
                        }
                    }
                }

                // Archived transmissions

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    ListView {
                        id: historyList

                        anchors.fill: parent

                        clip: true
                        spacing: 10

                        model: Notifications.history

                        boundsBehavior: Flickable.StopAtBounds

                        delegate: SignalEntry {
                            required property var modelData

                            width: ListView.view.width

                            entry: modelData
                        }
                    }

                    Column {
                        anchors.centerIn: parent

                        visible: Notifications.history.length === 0

                        spacing: 14

                        Text {
                            anchors.horizontalCenter:
                                parent.horizontalCenter

                            text: "◈"

                            color: Theme.muted
                            font.family: Theme.fontFamily
                            font.pixelSize: 52
                        }

                        Text {
                            anchors.horizontalCenter:
                                parent.horizontalCenter

                            text: "NO ARCHIVED TRANSMISSIONS"

                            color: Theme.muted
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                        }

                        Text {
                            anchors.horizontalCenter:
                                parent.horizontalCenter

                            text: "AWAITING SIGNAL"

                            color: "#A8E6CF"
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1

                    color: "#35264F"
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter

                    text: "END OF TRANSMISSION LOG"

                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                }
            }
        }
    }
}
