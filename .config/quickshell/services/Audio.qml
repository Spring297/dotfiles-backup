pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property var bars: Array(12).fill(0)
    property bool active: false
    readonly property int barCount: 12

    Process {
        id: cava

        command: [
            "cava",
            "-p",
            Quickshell.shellPath("services/cava.conf")
        ]

        running: true

        onExited: {
            root.active = false
            root.bars = Array(root.barCount).fill(0)
            silenceTimer.stop()
            retryTimer.restart()
        }

        stdout: SplitParser {
            onRead: line => {
                let values = line.trim()
                    .split(";")
                    .filter(v => v.length > 0)
                    .map(v => Number(v))

                if (values.length !== root.barCount ||
                    !values.every(v => Number.isFinite(v)))
                    return

                root.bars = values.map((v, i) => {
                    let target = Math.max(0, Math.min(1, v / 100))
                    let previous = root.bars[i] || 0

                    let smoothing = target > previous ? 0.35 : 0.12

                    return previous + (target - previous) * smoothing
                })

                if (root.bars.some(v => v > 0.02)) {
                    root.active = true
                    silenceTimer.restart()
                }
            }
        }
    }

    Timer {
        id: silenceTimer
        interval: 1500
        repeat: false

        onTriggered: {
            root.active = false
            root.bars = Array(root.barCount).fill(0)
        }
    }

    Timer {
        id: retryTimer
        interval: 2000
        repeat: false

        onTriggered: cava.running = true
    }
}
