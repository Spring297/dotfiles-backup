import Quickshell
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts
import "../../theme"

Item {
    id: root

    required property var notification

    property bool closing: false
    property bool expired: false

    property real reveal: 0
    property real horizontalReveal: 0
    property real lineOpacity: 1
    property real remaining: 1

    readonly property bool critical:
        notification.urgency === NotificationUrgency.Critical

    readonly property color accent:
        critical ? "#FF647C" : Theme.pink

    readonly property bool persistent:
        critical || notification.expireTimeout === 0

    readonly property int timeoutMs:
        notification.expireTimeout > 0
            ? notification.expireTimeout * 1000
            : 6000

    readonly property string iconSource: {
        let icon = notification.appIcon || ""

        if (icon.startsWith("/"))
            return "file://" + icon

        if (icon.includes("://"))
            return icon

        return icon.length > 0
            ? Quickshell.iconPath(icon, true)
            : ""
    }

    implicitWidth: 400
    implicitHeight: content.implicitHeight + 32

    height: implicitHeight

    function dismiss(timedOut) {
        if (closing)
            return

        closing = true
        expired = timedOut

        entrance.stop()
        countdown.stop()
        exitAnimation.start()
    }

    Component.onCompleted: entrance.start()

    // Neon signal entrance

    SequentialAnimation {
        id: entrance

        NumberAnimation {
            target: root
            property: "horizontalReveal"
            to: 1
            duration: 120
            easing.type: Easing.OutCubic
        }

        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "reveal"
                to: 1
                duration: 220
                easing.type: Easing.OutCubic
            }

            NumberAnimation {
                target: root
                property: "lineOpacity"
                to: 0
                duration: 160
            }
        }

        ScriptAction {
            script: {
                if (!root.persistent && !root.closing) {
                    countdown.start()
                    countdown.paused = hover.hovered
                }
            }
        }
    }

    // Neon signal exit

    SequentialAnimation {
        id: exitAnimation

        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "reveal"
                to: 0
                duration: 160
                easing.type: Easing.InCubic
            }

            NumberAnimation {
                target: root
                property: "lineOpacity"
                to: 1
                duration: 160
            }
        }

        NumberAnimation {
            target: root
            property: "horizontalReveal"
            to: 0
            duration: 120
            easing.type: Easing.InCubic
        }

        ScriptAction {
            script: {
                if (root.expired)
                    root.notification.expire()
                else
                    root.notification.dismiss()
            }
        }
    }

    // Continuous expiration animation

    NumberAnimation {
        id: countdown

        target: root
        property: "remaining"

        from: 1
        to: 0

        duration: root.timeoutMs
        easing.type: Easing.Linear

        onFinished: root.dismiss(true)
    }

    HoverHandler {
        id: hover

        onHoveredChanged: {
            if (countdown.running)
                countdown.paused = hovered
        }
    }

    // Fixed-size card with internal clipping

    Item {
        id: revealArea

        anchors.top: parent.top
        anchors.right: parent.right

        width: root.width
        height: root.height * root.reveal

        clip: true

        Rectangle {
            id: card

            width: root.width
            height: root.height

            radius: Theme.radius
            color: Theme.surface

            border.width: 1
            border.color: root.critical
                ? root.accent
                : Theme.purple

            antialiasing: true

            ColumnLayout {
                id: content

                width: root.width - 32

                x: 16
                y: 16

                spacing: 12

                opacity: Math.max(
                    0,
                    (root.reveal - 0.25) / 0.75
                )

                enabled: !root.closing
                    && root.reveal >= 0.95

                // Transmission header

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        Layout.fillWidth: true

                        text: root.critical
                            ? "◈ P R I O R I T Y  S I G N A L"
                            : "◈ I N C O M I N G  S I G N A L"

                        color: root.accent

                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        font.bold: true

                        elide: Text.ElideRight
                    }

                    Rectangle {
                        Layout.preferredWidth: 22
                        Layout.preferredHeight: 22

                        radius: 5

                        color: closeMouse.containsMouse
                            ? "#35264F"
                            : "transparent"

                        Text {
                            anchors.centerIn: parent

                            text: "×"

                            color: closeMouse.containsMouse
                                ? root.accent
                                : Theme.foreground

                            font.pixelSize: 19
                        }

                        MouseArea {
                            id: closeMouse

                            anchors.fill: parent

                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: root.dismiss(false)
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true

                    height: 1
                    color: "#35264F"
                }

                // Application icon and message

                RowLayout {
                    Layout.fillWidth: true

                    spacing: 14

                    Rectangle {
                        Layout.preferredWidth: 44
                        Layout.preferredHeight: 44
                        Layout.alignment: Qt.AlignTop

                        radius: 8
                        color: "#211B3D"

                        Image {
                            id: appIcon

                            anchors.centerIn: parent

                            width: 32
                            height: 32

                            source: root.iconSource

                            visible: status === Image.Ready

                            fillMode: Image.PreserveAspectFit
                            smooth: true
                        }

                        Text {
                            anchors.centerIn: parent

                            visible: appIcon.status !== Image.Ready

                            text: "◈"

                            color: root.accent

                            font.family: Theme.fontFamily
                            font.pixelSize: 28
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true

                        spacing: 5

                        Text {
                            Layout.fillWidth: true

                            text: (
                                root.notification.appName
                                || "UNKNOWN TRANSMITTER"
                            ).toUpperCase()

                            textFormat: Text.PlainText

                            color: "#A8E6CF"

                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            font.bold: true

                            elide: Text.ElideRight
                        }

                        Text {
                            Layout.fillWidth: true

                            text: root.notification.summary

                            textFormat: Text.PlainText

                            color: Theme.foreground

                            font.family: Theme.fontFamily
                            font.pixelSize: 14
                            font.bold: true

                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }

                        Text {
                            Layout.fillWidth: true

                            visible: text.length > 0

                            text: root.notification.body

                            textFormat: Text.PlainText

                            color: "#BDB1D4"

                            font.family: Theme.fontFamily
                            font.pixelSize: 12

                            wrapMode: Text.Wrap
                            maximumLineCount: 5
                            elide: Text.ElideRight
                        }
                    }
                }

                // Notification actions

                Flow {
                    Layout.fillWidth: true
                    Layout.preferredHeight: implicitHeight

                    visible: root.notification.actions.length > 0

                    spacing: 8

                    Repeater {
                        model: root.notification.actions

                        Rectangle {
                            required property var modelData

                            width: Math.min(
                                actionLabel.implicitWidth + 24,
                                content.width
                            )

                            height: 30

                            radius: 6

                            color: actionMouse.containsMouse
                                ? "#35264F"
                                : Theme.background

                            border.width: 1
                            border.color: Theme.purple

                            Text {
                                id: actionLabel

                                anchors.centerIn: parent

                                width: parent.width - 24

                                text: modelData.text
                                textFormat: Text.PlainText

                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight

                                color: Theme.foreground

                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                            }

                            MouseArea {
                                id: actionMouse

                                anchors.fill: parent

                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor

                                onClicked: modelData.invoke()
                            }
                        }
                    }
                }

                // Continuous countdown indicator

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 3

                    visible: !root.persistent

                    radius: 2
                    color: "#35264F"

                    Rectangle {
                        height: parent.height
                        width: parent.width * root.remaining

                        radius: 2
                        color: root.accent
                    }
                }

                Text {
                    visible: root.persistent

                    text: "MANUAL DISMISSAL REQUIRED"

                    color: root.accent

                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                }
            }
        }
    }

    // Independent neon transmission line.
    // Disappears once the card has unfolded.

    Rectangle {
        anchors.top: parent.top
        anchors.right: parent.right

        anchors.topMargin: 1
        anchors.rightMargin: 2

        width: (root.width - 4) * root.horizontalReveal
        height: 2

        radius: 1

        color: root.accent
        opacity: root.lineOpacity

        visible: opacity > 0 && width > 0

        antialiasing: true

        z: 10
    }
}
