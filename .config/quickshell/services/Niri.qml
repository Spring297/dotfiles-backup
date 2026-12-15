pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property var workspaces: []
    property var windows: []

    function focusWorkspace(id) {
        let request = JSON.stringify({
            Action: {
                FocusWorkspace: {
                    reference: {
                        Id: id
                    },
                    skip_animation: false
                }
            }
        })

        Quickshell.execDetached([
            "sh",
            "-c",
            'printf "%s\\n" "$1" | socat - UNIX-CONNECT:"$NIRI_SOCKET"',
            "niri-ipc",
            request
        ])
    }

    function handleEvent(event) {
        if (event.WorkspacesChanged) {
            root.workspaces =
                event.WorkspacesChanged.workspaces
        }

        else if (event.WorkspaceActivated) {
            let data = event.WorkspaceActivated

            let target = root.workspaces.find(
                w => w.id === data.id
            )

            if (!target)
                return

            root.workspaces = root.workspaces.map(w => {
                let updated = Object.assign({}, w)

                if (w.output === target.output)
                    updated.is_active = w.id === data.id

                if (data.focused)
                    updated.is_focused = w.id === data.id

                return updated
            })
        }

        else if (event.WindowsChanged) {
            root.windows = event.WindowsChanged.windows
        }

        else if (event.WindowOpenedOrChanged) {
            let window = event.WindowOpenedOrChanged.window

            root.windows = root.windows.filter(
                w => w.id !== window.id
            ).concat([window])
        }

        else if (event.WindowClosed) {
            let id = event.WindowClosed.id

            root.windows = root.windows.filter(
                w => w.id !== id
            )
        }
    }

    Process {
        id: eventStream

        command: [
            "niri",
            "msg",
            "--json",
            "event-stream"
        ]

        running: true

        stdout: SplitParser {
            onRead: line => {
                try {
                    root.handleEvent(JSON.parse(line))
                } catch (error) {
                    console.warn("Niri IPC:", error)
                }
            }
        }

        onExited: {
            root.workspaces = []
            root.windows = []
            retryTimer.restart()
        }
    }

    Timer {
        id: retryTimer

        interval: 2000
        repeat: false

        onTriggered: eventStream.running = true
    }
}
