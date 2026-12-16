pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property bool afterHours: false

    property int lockTimeout: 600
    property int displayTimeout: 900

    readonly property bool monitoring: idleProcess.running

    function toggleAfterHours() {
        afterHours = !afterHours
    }

    Process {
        id: idleProcess

        running: !root.afterHours

        command: [
            "swayidle",

            "timeout",
            String(root.lockTimeout),

            "env QS_DISABLE_FILE_WATCHER=1 quickshell -d --no-duplicate -p /home/Spring/.config/midnight-security/shell.qml",

            "timeout",
            String(root.displayTimeout),

            "niri msg action power-off-monitors",

            "resume",

            "niri msg action power-on-monitors"
        ]
    }

    IpcHandler {
        target: "idle"

        function toggle(): void {
            root.toggleAfterHours()
        }

        function enable(): void {
            root.afterHours = false
        }

        function inhibit(): void {
            root.afterHours = true
        }
    }
}
