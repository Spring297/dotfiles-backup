import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../services"

PanelWindow {
    id: root

    property bool opened: false
    property bool closing: false

    property real crtX: 0
    property real crtY: 0.004
    property real phosphor: 0
    property real backdropOpacity: 0

    property int selectedIndex: 0

    property var filteredApps: {
        let query = search.text.trim().toLowerCase()

        return DesktopEntries.applications.values
            .filter(app => {
                if (!query)
                    return true

                let searchable = [
                    app.name,
                    app.genericName || "",
                    app.comment || "",
                    app.id || ""
                ].join(" ").toLowerCase()

                return query.split(/\s+/).every(
                    word => searchable.includes(word)
                )
            })
            .sort((a, b) => a.name.localeCompare(b.name))
    }

    visible: opened

    color: "transparent"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.layer: WlrLayer.Overlay

    WlrLayershell.keyboardFocus: opened && !closing
        ? WlrKeyboardFocus.Exclusive
        : WlrKeyboardFocus.None

    function openLauncher() {
        if (opened)
            return

        let workspace = Niri.workspaces.find(
            w => w.is_focused
        )

        let targetScreen = workspace
            ? Quickshell.screens.find(
                s => s.name === workspace.output
            )
            : null

        screen = targetScreen || Quickshell.screens[0]

        closing = false

        search.text = ""
        selectedIndex = 0

        crtX = 0
        crtY = 0.004
        phosphor = 0
        backdropOpacity = 0

        opened = true

        powerOn.start()
        search.forceActiveFocus()
    }

    function closeLauncher() {
        if (!opened || closing)
            return

        closing = true

        powerOn.stop()
        powerOff.start()
    }

    function toggleLauncher() {
        if (opened)
            closeLauncher()
        else
            openLauncher()
    }

    function moveSelection(direction) {
        if (filteredApps.length === 0)
            return

        selectedIndex = Math.max(
            0,
            Math.min(
                filteredApps.length - 1,
                selectedIndex + direction
            )
        )

        results.positionViewAtIndex(
            selectedIndex,
            ListView.Contain
        )
    }

    function launchSelected() {
        if (closing || filteredApps.length === 0)
            return

        let app = filteredApps[selectedIndex]

        if (app) {
            app.execute()
            closeLauncher()
        }
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            root.toggleLauncher()
        }

        function open(): void {
            root.openLauncher()
        }

        function close(): void {
            root.closeLauncher()
        }
    }

    // CRT power-on sequence

    SequentialAnimation {
        id: powerOn

        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "backdropOpacity"
                to: 0.45
                duration: 350
                easing.type: Easing.OutCubic
            }

            SequentialAnimation {
                PropertyAction {
                    target: root
                    property: "phosphor"
                    value: 0.85
                }

                NumberAnimation {
                    target: root
                    property: "crtX"
                    to: 1
                    duration: 130
                    easing.type: Easing.OutExpo
                }

                PauseAnimation {
                    duration: 40
                }

                ParallelAnimation {
                    NumberAnimation {
                        target: root
                        property: "crtY"
                        to: 1
                        duration: 270
                        easing.type: Easing.OutCubic
                    }

                    NumberAnimation {
                        target: root
                        property: "phosphor"
                        to: 0
                        duration: 300
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }

        ScriptAction {
            script: search.forceActiveFocus()
        }
    }

    // CRT power-off sequence

    SequentialAnimation {
        id: powerOff

        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "backdropOpacity"
                to: 0
                duration: 320
                easing.type: Easing.InOutQuad
            }

            SequentialAnimation {
                ParallelAnimation {
                    NumberAnimation {
                        target: root
                        property: "crtY"
                        to: 0.004
                        duration: 160
                        easing.type: Easing.InCubic
                    }

                    NumberAnimation {
                        target: root
                        property: "phosphor"
                        to: 0.85
                        duration: 160
                    }
                }

                NumberAnimation {
                    target: root
                    property: "crtX"
                    to: 0
                    duration: 130
                    easing.type: Easing.InCubic
                }
            }
        }

        ScriptAction {
            script: {
                root.opened = false
                root.closing = false
                root.phosphor = 0
            }
        }
    }

    Rectangle {
        anchors.fill: parent

        color: Theme.background
        opacity: root.backdropOpacity
    }

    MouseArea {
        anchors.fill: parent

        onClicked: root.closeLauncher()
    }

    Rectangle {
        id: terminal

        anchors.centerIn: parent

        width: Math.min(660, parent.width - 40)
        height: Math.min(590, parent.height - 40)

        radius: 16
        color: Theme.surface

        border.width: 1
        border.color: Theme.purple

        clip: true

        transform: Scale {
            origin.x: terminal.width / 2
            origin.y: terminal.height / 2

            xScale: root.crtX
            yScale: root.crtY
        }

        MouseArea {
            anchors.fill: parent

            onClicked: search.forceActiveFocus()
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 24

            spacing: 16

            // Station header

            RowLayout {
                Layout.fillWidth: true

                spacing: 16

                Text {
                    text: "◈"

                    color: Theme.pink
                    font.family: Theme.fontFamily
                    font.pixelSize: 38
                }

                ColumnLayout {
                    Layout.fillWidth: true

                    spacing: 3

                    Text {
                        text: "M I D N I G H T"

                        color: Theme.pink
                        font.family: Theme.fontFamily
                        font.pixelSize: 23
                        font.bold: true
                    }

                    Text {
                        text: "T E R M I N A L // 01"

                        color: Theme.purple
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                    }
                }

                ColumnLayout {
                    spacing: 4

                    Text {
                        text: "● SIGNAL ESTABLISHED"

                        color: "#A8E6CF"
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                        font.bold: true
                    }

                    Text {
                        text: "APPLICATION ACCESS"

                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true

                height: 1
                color: "#35264F"
            }

            // Search terminal

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 48

                radius: 8
                color: Theme.background

                border.width: 1
                border.color: search.activeFocus
                    ? Theme.pink
                    : Theme.purple

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14

                    spacing: 12

                    Text {
                        text: "❯"

                        color: Theme.pink
                        font.family: Theme.fontFamily
                        font.pixelSize: 20
                        font.bold: true
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        Text {
                            anchors.verticalCenter: parent.verticalCenter

                            visible: search.text.length === 0

                            text: "Search applications..."

                            color: Theme.muted
                            font.family: Theme.fontFamily
                            font.pixelSize: 15
                        }

                        TextInput {
                            id: search

                            anchors.fill: parent

                            verticalAlignment: TextInput.AlignVCenter

                            color: Theme.foreground
                            selectionColor: Theme.purple
                            selectedTextColor: Theme.background

                            font.family: Theme.fontFamily
                            font.pixelSize: 15

                            clip: true
                            selectByMouse: true

                            onTextChanged: {
                                root.selectedIndex = 0
                                results.positionViewAtBeginning()
                            }

                            Keys.onDownPressed: event => {
                                root.moveSelection(1)
                                event.accepted = true
                            }

                            Keys.onUpPressed: event => {
                                root.moveSelection(-1)
                                event.accepted = true
                            }

                            Keys.onReturnPressed: event => {
                                root.launchSelected()
                                event.accepted = true
                            }

                            Keys.onEnterPressed: event => {
                                root.launchSelected()
                                event.accepted = true
                            }

                            Keys.onEscapePressed: event => {
                                root.closeLauncher()
                                event.accepted = true
                            }
                        }
                    }
                }
            }

            Text {
                text: "AVAILABLE APPLICATIONS // "
                    + String(root.filteredApps.length).padStart(2, "0")

                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 11
            }

            // Application results

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                ListView {
                    id: results

                    anchors.fill: parent

                    clip: true
                    spacing: 5

                    model: root.filteredApps

                    currentIndex: root.selectedIndex

                    boundsBehavior: Flickable.StopAtBounds

                    delegate: AppEntry {
                        required property var modelData
                        required property int index

                        width: ListView.view.width

                        entry: modelData
                        selected: index === root.selectedIndex

                        onHovered: {
                            root.selectedIndex = index
                        }

                        onActivated: {
                            root.selectedIndex = index
                            root.launchSelected()
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent

                    visible: root.filteredApps.length === 0

                    text: "NO MATCHING SIGNALS"

                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 14
                }
            }

            Rectangle {
                Layout.fillWidth: true

                height: 1
                color: "#35264F"
            }

            // Terminal footer

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "↑ ↓ NAVIGATE"

                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                }

                Item {
                    Layout.fillWidth: true
                }

                Text {
                    text: "↵ EXECUTE"

                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                }

                Item {
                    Layout.fillWidth: true
                }

                Text {
                    text: "ESC DISCONNECT"

                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                }
            }
        }

        // Static CRT scanlines

        Item {
            anchors.fill: parent

            z: 10
            opacity: 0.12

            Repeater {
                model: Math.ceil(terminal.height / 4)

                Rectangle {
                    required property int index

                    x: 0
                    y: index * 4

                    width: terminal.width
                    height: 1

                    color: "#000000"
                }
            }
        }

        // Phosphor illumination

        Rectangle {
            anchors.fill: parent

            z: 11

            radius: terminal.radius

            color: "#E7D8FF"
            opacity: root.phosphor
        }
    }
}
