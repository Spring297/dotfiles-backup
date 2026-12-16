pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property int consumers: 0

    readonly property bool active: consumers > 0

    property var cpu: null
    property var cpuTemp: null
    property var ram: null
    property var gpu: null
    property var gpuTemp: null
    property var vram: null

    function acquire() {
        consumers += 1
    }

    function release() {
        consumers = Math.max(0, consumers - 1)
    }

    function clear() {
        cpu = null
        cpuTemp = null
        ram = null
        gpu = null
        gpuTemp = null
        vram = null
    }

    onActiveChanged: {
        if (active) {
            monitor.running = true
        } else {
            retryTimer.stop()
            monitor.running = false
            clear()
        }
    }

    Process {
        id: monitor

        command: [
            "python3",
            Quickshell.shellPath("scripts/telemetry.py")
        ]

        stdout: SplitParser {
            onRead: data => {
                if (!root.active)
                    return

                try {
                    let stats = JSON.parse(data)

                    root.cpu = stats.cpu
                    root.cpuTemp = stats.cpuTemp
                    root.ram = stats.ram
                    root.gpu = stats.gpu
                    root.gpuTemp = stats.gpuTemp
                    root.vram = stats.vram
                } catch (error) {
                    console.warn("Telemetry:", error)
                }
            }
        }

        onExited: {
            root.clear()

            if (root.active)
                retryTimer.restart()
        }
    }

    Timer {
        id: retryTimer

        interval: 2000
        repeat: false

        onTriggered: {
            if (root.active)
                monitor.running = true
        }
    }
}
