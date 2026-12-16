pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root
    property var entries: []
    property string error: ""
    property bool busy: listProcess.running || actionProcess.running
    signal restored()

    function refresh() {
        if (!busy) listProcess.running = true
    }
    function restore(entry) {
        if (busy || !entry) return
        actionProcess.operation = "restore"
        actionProcess.command = ["bash", "-o", "pipefail", "-c", "printf '%s\\n' \"$1\" | cliphist decode | wl-copy", "archive", entry.raw]
        actionProcess.running = true
    }
    function remove(entry) {
        if (busy || !entry) return
        actionProcess.operation = "delete"
        actionProcess.command = ["bash", "-o", "pipefail", "-c", "printf '%s\\n' \"$1\" | cliphist delete", "archive", entry.raw]
        actionProcess.running = true
    }
    Process {
        id: listProcess
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            id: collector
            onStreamFinished: {
                root.entries = text.split("\n").filter(line => /^\d+\t/.test(line)).map(line => ({raw: line, id: line.split("\t")[0], preview: line.slice(line.indexOf("\t") + 1)}))
            }
        }
        onExited: function(code, status) {
            root.error = code === 0 ? "" : "ARCHIVE READ FAILED"
        }
    }
    Process {
        id: actionProcess
        property string operation: ""
        onExited: function(code, status) {
            root.error = code === 0 ? "" : "ARCHIVE OPERATION FAILED"
            if (code === 0 && operation === "restore") root.restored()
            else if (code === 0) root.refresh()
        }
    }
}
