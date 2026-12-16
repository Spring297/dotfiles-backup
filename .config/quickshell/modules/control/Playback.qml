import Quickshell
import Quickshell.Services.Mpris
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../../theme"

ColumnLayout {
    id: root

    property bool expanded: false
    property int selectedIndex: 0
    property real playbackPosition: 0

    readonly property var players:
        Mpris.players.values

    readonly property var player:
        players.length > 0
        ? players[Math.min(
            selectedIndex,
            players.length - 1
        )]
        : null

    readonly property bool available:
        players.length > 0

    readonly property bool playing:
        player?.playbackState
            === MprisPlaybackState.Playing

    visible: available

    spacing: 8

    onAvailableChanged: {
        if (!available) {
            expanded = false
            selectedIndex = 0
        }
    }

    onPlayerChanged: {
        playbackPosition = player?.position ?? 0
    }

    function formatTime(seconds) {
        let total = Math.max(
            0,
            Math.floor(seconds || 0)
        )

        let minutes = Math.floor(total / 60)
        let remainder = total % 60

        return minutes + ":"
            + String(remainder).padStart(2, "0")
    }

    function togglePlayback() {
        if (!player)
            return

        if (playing && player.canPause)
            player.pause()
        else if (!playing && player.canPlay)
            player.play()
    }

    function nextPlayer() {
        if (players.length > 1)
            selectedIndex =
                (selectedIndex + 1) % players.length
    }

    Timer {
        interval: 500

        running: root.available && root.expanded
        repeat: true
        triggeredOnStart: true

        onTriggered: {
            if (!seekSlider.pressed)
                root.playbackPosition =
                    root.player?.position ?? 0
        }
    }

    // Compact playback header

    Rectangle {
        Layout.fillWidth: true

        implicitHeight: 64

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

            anchors.verticalCenter:
                parent.verticalCenter

            height: implicitHeight

            spacing: 12

            Text {
                text: "󰎆"

                color: Theme.pink
                font.family: Theme.fontFamily
                font.pixelSize: 25

                Layout.alignment: Qt.AlignVCenter
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter

                spacing: 4

                Text {
                    Layout.fillWidth: true

                    text: "MIDNIGHT PLAYBACK"

                    color: Theme.pink
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.bold: true
                }

                Text {
                    Layout.fillWidth: true

                    text: root.player?.trackTitle
                        || "UNKNOWN TRANSMISSION"

                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: 10

                    elide: Text.ElideRight
                }
            }

            Rectangle {
                Layout.preferredWidth: 34
                Layout.preferredHeight: 34
                Layout.alignment: Qt.AlignVCenter

                radius: 8

                color: quickPlayMouse.containsMouse
                    ? "#49345F"
                    : "#35264F"

                Text {
                    anchors.centerIn: parent

                    text: root.playing
                        ? "󰏤"
                        : "󰐊"

                    color: Theme.pink
                    font.family: Theme.fontFamily
                    font.pixelSize: 20
                }

                MouseArea {
                    id: quickPlayMouse

                    anchors.fill: parent

                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: root.togglePlayback()
                }

                Behavior on color {
                    ColorAnimation {
                        duration: 140
                    }
                }
            }

            Text {
                Layout.alignment: Qt.AlignVCenter

                text: "󰅀"

                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 18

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

            // Leave the quick playback button
            // accessible beneath this MouseArea.

            propagateComposedEvents: true

            onPressed: function(mouse) {
                let point = quickPlayMouse.mapFromItem(
                    headerMouse,
                    mouse.x,
                    mouse.y
                )

                if (quickPlayMouse.contains(point))
                    mouse.accepted = false
            }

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

    // Expanded playback interface

    Item {
        Layout.fillWidth: true

        implicitHeight: root.expanded
            ? playbackPanel.implicitHeight
            : 0

        opacity: root.expanded ? 1 : 0

        clip: true
        enabled: root.expanded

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

        Rectangle {
            id: playbackPanel

            width: parent.width

            implicitHeight:
                playbackContent.implicitHeight + 28

            height: implicitHeight

            radius: 8

            color: "#19152D"

            border.width: 1
            border.color: "#35264F"

            ColumnLayout {
                id: playbackContent

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top

                anchors.margins: 14

                spacing: 12

                // Source identification

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        Layout.fillWidth: true

                        text: "◈ NOW TRANSMITTING"

                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                        font.bold: true
                    }

                    Text {
                        text: root.playing
                            ? "● ON AIR"
                            : "● PAUSED"

                        color: root.playing
                            ? "#A8E6CF"
                            : "#FFBF69"

                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                        font.bold: true
                    }
                }

                // Artwork and metadata

                RowLayout {
                    Layout.fillWidth: true

                    spacing: 14

                    Rectangle {
                        Layout.preferredWidth: 100
                        Layout.preferredHeight: 100

                        radius: 8

                        color: "#29203F"

                        border.width: 1
                        border.color: Theme.purple

                        clip: true

                        Text {
                            anchors.centerIn: parent

                            text: "󰎆"

                            color: Theme.purple
                            font.family: Theme.fontFamily
                            font.pixelSize: 40

                            visible:
                                artwork.status !== Image.Ready
                        }

                        Image {
                            id: artwork

                            anchors.fill: parent
                            anchors.margins: 2

                            source:
                                root.player?.trackArtUrl || ""

                            fillMode:
                                Image.PreserveAspectCrop

                            asynchronous: true
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true

                        spacing: 6

                        Text {
                            Layout.fillWidth: true

                            text: root.player?.trackTitle
                                || "UNKNOWN TRANSMISSION"

                            color: Theme.pink
                            font.family: Theme.fontFamily
                            font.pixelSize: 15
                            font.bold: true

                            wrapMode: Text.Wrap
                            maximumLineCount: 3
                            elide: Text.ElideRight
                        }

                        Text {
                            Layout.fillWidth: true

                            text: root.player?.trackArtist
                                || "UNKNOWN ARTIST"

                            color: Theme.foreground
                            font.family: Theme.fontFamily
                            font.pixelSize: 11

                            elide: Text.ElideRight
                        }

                        Text {
                            Layout.fillWidth: true

                            text: "SOURCE // "
                                + (root.player?.identity
                                    || "UNKNOWN").toUpperCase()

                            color: Theme.muted
                            font.family: Theme.fontFamily
                            font.pixelSize: 9

                            elide: Text.ElideRight
                        }
                    }
                }

                // Playback position

                Slider {
                    id: seekSlider

                    Layout.fillWidth: true

                    from: 0

                    to: Math.max(
                        1,
                        root.player?.length ?? 0
                    )

                    Binding {
                        target: seekSlider
                        property: "value"
                        value: root.playbackPosition
                        when: !seekSlider.pressed
                        restoreMode: Binding.RestoreNone
                    }

                    enabled: root.player?.canSeek ?? false

                    live: true

                    onMoved: {
                        if (!pressed && root.player && root.player.canSeek) {
                            root.player.position = value
                            root.playbackPosition = value
                        }
                    }

                    onPressedChanged: {
                        if (!pressed && root.player && root.player.canSeek) {
                            root.player.position = value
                            root.playbackPosition = value
                        }
                    }

                    background: Rectangle {
                        x: seekSlider.leftPadding

                        y: seekSlider.topPadding
                            + seekSlider.availableHeight / 2
                            - height / 2

                        width: seekSlider.availableWidth

                        height: 6
                        radius: 3

                        color: "#35264F"

                        Rectangle {
                            width: seekSlider.visualPosition
                                * parent.width

                            height: parent.height
                            radius: 3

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
                        }
                    }

                    handle: Rectangle {
                        x: seekSlider.leftPadding
                            + seekSlider.visualPosition
                            * (seekSlider.availableWidth
                                - width)

                        y: seekSlider.topPadding
                            + seekSlider.availableHeight / 2
                            - height / 2

                        implicitWidth: 12
                        implicitHeight: 12

                        radius: 6

                        color: Theme.pink
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: root.formatTime(
                            seekSlider.pressed
                            ? seekSlider.value
                            : root.playbackPosition
                        )

                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Text {
                        text: root.formatTime(
                            root.player?.length ?? 0
                        )

                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                    }
                }

                // Transport controls

                RowLayout {
                    Layout.alignment: Qt.AlignHCenter

                    spacing: 18

                    Repeater {
                        model: [
                            {
                                action: "previous",
                                glyph: "󰒮"
                            },
                            {
                                action: "play",
                                glyph: ""
                            },
                            {
                                action: "next",
                                glyph: "󰒭"
                            }
                        ]

                        Rectangle {
                            id: transportButton

                            required property var modelData

                            readonly property bool primary:
                                modelData.action === "play"

                            readonly property bool usable: {
                                if (!root.player)
                                    return false

                                if (modelData.action
                                    === "previous")
                                    return root.player.canGoPrevious

                                if (modelData.action === "next")
                                    return root.player.canGoNext

                                return root.playing
                                    ? root.player.canPause
                                    : root.player.canPlay
                            }

                            implicitWidth: primary ? 48 : 36
                            implicitHeight: implicitWidth

                            radius: width / 2

                            opacity: usable ? 1 : 0.35

                            color: transportMouse.containsMouse
                                ? "#49345F"
                                : primary
                                    ? "#35264F"
                                    : "#211A37"

                            border.width: 1

                            border.color: primary
                                ? Theme.pink
                                : "#35264F"

                            Text {
                                anchors.centerIn: parent

                                text: transportButton.primary
                                    ? root.playing
                                        ? "󰏤"
                                        : "󰐊"
                                    : transportButton.modelData.glyph

                                color: transportButton.primary
                                    ? Theme.pink
                                    : Theme.purple

                                font.family: Theme.fontFamily

                                font.pixelSize:
                                    transportButton.primary
                                    ? 26 : 20
                            }

                            MouseArea {
                                id: transportMouse

                                anchors.fill: parent

                                enabled: transportButton.usable

                                hoverEnabled: true

                                cursorShape:
                                    Qt.PointingHandCursor

                                onClicked: {
                                    switch (
                                        transportButton.modelData.action
                                    ) {
                                    case "previous":
                                        root.player.previous()
                                        break

                                    case "play":
                                        root.togglePlayback()
                                        break

                                    case "next":
                                        root.player.next()
                                        break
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
                }

                Rectangle {
                    Layout.fillWidth: true

                    implicitHeight: 1

                    color: "#35264F"
                }

                // Multiple-player selection

                Rectangle {
                    Layout.fillWidth: true

                    visible: root.players.length > 1

                    implicitHeight: 34
                    radius: 6

                    color: playerMouse.containsMouse
                        ? "#35264F"
                        : "#211A37"

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 8

                        Text {
                            Layout.fillWidth: true

                            text: "SWITCH TRANSMISSION"

                            color: Theme.purple
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            font.bold: true
                        }

                        Text {
                            text: (
                                Math.min(
                                    root.selectedIndex,
                                    root.players.length - 1
                                ) + 1
                            ) + "/" + root.players.length

                            color: Theme.muted
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                        }

                        Text {
                            text: "󰁔"

                            color: Theme.pink
                            font.family: Theme.fontFamily
                            font.pixelSize: 16
                        }
                    }

                    MouseArea {
                        id: playerMouse

                        anchors.fill: parent

                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        onClicked: root.nextPlayer()
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: "SIGNAL // MEDIA"

                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 9
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Text {
                        text: root.playing
                            ? "TRANSMITTING"
                            : "TRANSMISSION PAUSED"

                        color: root.playing
                            ? "#A8E6CF"
                            : "#FFBF69"

                        font.family: Theme.fontFamily
                        font.pixelSize: 9
                    }
                }
            }
        }
    }
}