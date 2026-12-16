pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import QtQuick

Singleton {
    id: root

    property bool shown: false
    property string mode: "output"
    property var targetScreen: null

    readonly property var sink:
        Pipewire.defaultAudioSink

    readonly property var source:
        Pipewire.defaultAudioSource

    readonly property var currentNode:
        mode === "input" ? source : sink

    readonly property real volume:
        currentNode?.audio?.volume ?? 0

    readonly property bool muted:
        currentNode?.audio?.muted ?? false

    readonly property string deviceName:
        currentNode?.description
        || currentNode?.name
        || "NO DEVICE"

    PwObjectTracker {
        objects: [root.sink, root.source].filter(
            node => node !== null
                && node !== undefined
        )
    }

    function show(kind) {
        mode = kind

        let workspace = Niri.workspaces.find(
            w => w.is_focused
        )

        targetScreen = Quickshell.screens.find(
            s => s.name === workspace?.output
        ) || Quickshell.screens[0] || null

        shown = true
        dismissTimer.restart()
    }

    function adjustVolume(delta) {
        if (!sink || !sink.audio || !sink.ready)
            return

        sink.audio.volume = Math.max(
            0,
            Math.min(
                1,
                sink.audio.volume + delta
            )
        )

        show("output")
    }

    function toggleMute() {
        if (!sink || !sink.audio || !sink.ready)
            return

        sink.audio.muted = !sink.audio.muted

        show("output")
    }

    function toggleMic() {
        if (!source || !source.audio || !source.ready)
            return

        source.audio.muted = !source.audio.muted

        show("input")
    }

    Timer {
        id: dismissTimer

        interval: 2000
        repeat: false

        onTriggered: root.shown = false
    }

    IpcHandler {
        target: "frequency"

        function raiseVolume(): void {
            root.adjustVolume(0.1)
        }

        function lowerVolume(): void {
            root.adjustVolume(-0.1)
        }

        function toggleMute(): void {
            root.toggleMute()
        }

        function toggleMic(): void {
            root.toggleMic()
        }

        function showOutput(): void {
            root.show("output")
        }

        function showInput(): void {
            root.show("input")
        }
    }
}
