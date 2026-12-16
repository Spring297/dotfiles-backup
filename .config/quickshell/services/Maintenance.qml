pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property bool rebootRequired: false
    property var reasons: []
    property string previousState: ""

    readonly property string reasonText:
        reasons.join("\n")

    function refresh() {
        if (!reader.running)
            reader.running = true
    }

    function updateState(raw) {
        let state = raw.trim()
        let changed = state !== previousState

        rebootRequired = state.length > 0

        reasons = rebootRequired
            ? state.split("\n")
            : []

        previousState = state

        if (rebootRequired && changed)
            sendNotification()
    }

    function sendNotification() {
        Quickshell.execDetached([
            "notify-send",
            "-a", "Midnight Maintenance",
            "-i", "system-reboot",
            "-u", "normal",
            "Restart recommended",
            reasonText
                + "\n\nRestart to apply system changes."
        ])
    }

    Process {
        id: reader

        command: [
            "/usr/bin/bash",
            "-c",
            "if [ -r /run/midnight-maintenance/reboot-required ]; then cat /run/midnight-maintenance/reboot-required; fi"
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                root.updateState(text)
            }
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true

        onTriggered: root.refresh()
    }

    Component.onCompleted: refresh()
}
