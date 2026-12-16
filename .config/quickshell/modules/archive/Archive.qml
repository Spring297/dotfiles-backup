import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../../theme"
import "../../services"

PanelWindow {
    id: root
    property bool opened: false
    property int selectedIndex: 0
    readonly property var filtered: Clipboard.entries.filter(entry => entry.preview.toLowerCase().includes(search.text.toLowerCase()))
    visible: opened || panel.opacity > 0
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: opened ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    function open() {
        let workspace = Niri.workspaces.find(w => w.is_focused)
        screen = Quickshell.screens.find(s => s.name === workspace?.output) || Quickshell.screens[0]
        search.text = ""
        selectedIndex = 0
        opened = true
        Clipboard.refresh()
        search.forceActiveFocus()
    }
    function close() { opened = false }
    function move(delta) {
        selectedIndex = Math.max(0, Math.min(filtered.length - 1, selectedIndex + delta))
        list.positionViewAtIndex(selectedIndex, ListView.Contain)
    }
    function restoreSelected() {
        if (filtered.length > 0) Clipboard.restore(filtered[selectedIndex])
    }
    onFilteredChanged: selectedIndex = Math.max(0, Math.min(selectedIndex, filtered.length - 1))
    IpcHandler {
        target: "archive"
        function toggle(): void { if (root.opened) root.close(); else root.open() }
    }
    Connections {
        target: Clipboard
        function onRestored() { root.close() }
    }
    Timer {
        interval: 1500
        running: root.opened
        repeat: true
        onTriggered: Clipboard.refresh()
    }
    Rectangle {
        anchors.fill: parent
        color: "#080914"
        opacity: root.opened ? 0.45 : 0
        Behavior on opacity { NumberAnimation { duration: 180 } }
        MouseArea { anchors.fill: parent; onClicked: root.close() }
    }
    Rectangle {
        id: panel
        anchors.centerIn: parent
        width: Math.min(680, parent.width - 48)
        height: Math.min(580, parent.height - 80)
        radius: 14
        color: Theme.surface
        border.width: 1
        border.color: Theme.purple
        clip: true
        opacity: root.opened ? 1 : 0
        scale: root.opened ? 1 : 0.94
        Behavior on opacity { NumberAnimation { duration: 200 } }
        Behavior on scale { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
        MouseArea { anchors.fill: parent }
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 14
            Text {
                text: "◈ M I D N I G H T  A R C H I V E"
                color: Theme.pink
                font.family: Theme.fontFamily
                font.pixelSize: 20
                font.bold: true
            }
            Text {
                text: "RECOVER STORED TRANSMISSIONS"
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 11
            }
            TextField {
                id: search
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                placeholderText: "Search stored transmissions..."
                placeholderTextColor: Theme.muted
                color: Theme.foreground
                font.family: Theme.fontFamily
                selectByMouse: true
                background: Rectangle {
                    radius: 8
                    color: Theme.background
                    border.color: Theme.purple
                    border.width: 1
                }
                onTextChanged: { root.selectedIndex = 0; list.positionViewAtBeginning() }
                Keys.onPressed: function(event) {
                    switch (event.key) {
                    case Qt.Key_Escape: root.close(); break
                    case Qt.Key_Down: root.move(1); break
                    case Qt.Key_Up: root.move(-1); break
                    case Qt.Key_Return:
                    case Qt.Key_Enter: root.restoreSelected(); break
                    default: return
                    }
                    event.accepted = true
                }
            }
            Text {
                text: Clipboard.error || "● ARCHIVE ONLINE // " + root.filtered.length + " TRANSMISSIONS"
                color: Clipboard.error ? Theme.pink : "#A8E6CF"
                font.family: Theme.fontFamily
                font.pixelSize: 10
            }
            ListView {
                id: list
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 8
                model: root.filtered
                currentIndex: root.selectedIndex
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                delegate: ArchiveEntry {
                    required property var modelData
                    required property int index
                    width: list.width - 12
                    entry: modelData
                    selected: index === root.selectedIndex
                    onActivated: { root.selectedIndex = index; root.restoreSelected() }
                    onRemoved: Clipboard.remove(modelData)
                }
                Text {
                    anchors.centerIn: parent
                    visible: root.filtered.length === 0
                    text: "NO TRANSMISSIONS FOUND"
                    color: Theme.muted
                    font.family: Theme.fontFamily
                }
            }
            Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: "#35264F" }
            Text {
                text: "↑ ↓ SELECT  //  ENTER RESTORE  //  ESC EXIT"
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 11
            }
        }
    }
}
