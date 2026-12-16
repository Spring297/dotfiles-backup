pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: root

    readonly property var notifications:
        server.trackedNotifications

    property var targetScreen: null

    property bool doNotDisturb: false

    // Signal Log

    property var history: []
    property int nextEntryId: 0

    readonly property int unreadCount:
        history.filter(entry => entry.unread).length

    readonly property int historyLimit: 100

    property bool logOpen: false
    property var logScreen: null

    function focusedScreen() {
        let workspace = Niri.workspaces.find(
            w => w.is_focused
        )

        let screen = workspace
            ? Quickshell.screens.find(
                s => s.name === workspace.output
            )
            : null

        return screen || Quickshell.screens[0]
    }

    function archive(notification) {
        let entry = {
            id: nextEntryId++,
            appName: notification.appName
                || "Unknown transmitter",
            appIcon: notification.appIcon || "",
            summary: notification.summary || "",
            body: notification.body || "",
            critical: notification.urgency
                === NotificationUrgency.Critical,
            timestamp: Date.now(),
            unread: !logOpen
        }

        history = [entry].concat(history).slice(
            0,
            historyLimit
        )
    }

    function markAllRead() {
        let updated = []

        for (let i = 0; i < history.length; i++) {
            let entry = history[i]

            updated.push({
                id: entry.id,
                appName: entry.appName,
                appIcon: entry.appIcon,
                summary: entry.summary,
                body: entry.body,
                critical: entry.critical,
                timestamp: entry.timestamp,
                unread: false
            })
        }

        history = updated
    }

    function removeEntry(id) {
        history = history.filter(
            entry => entry.id !== id
        )
    }

    function clearHistory() {
        history = []
    }

    function openLog(screen) {
        logScreen = screen || focusedScreen()
        logOpen = true
        markAllRead()
    }

    function closeLog() {
        logOpen = false
    }

    function toggleLog(screen) {
        let destination = screen || focusedScreen()

        if (logOpen && logScreen === destination) {
            closeLog()
        } else {
            openLog(destination)
        }
    }

    IpcHandler {
        target: "dispatch"

        function toggle(): void {
            root.toggleLog(null)
        }

        function open(): void {
            root.openLog(null)
        }

        function close(): void {
            root.closeLog()
        }

        function toggleDnd(): void {
            root.doNotDisturb = !root.doNotDisturb
        }

        function clear(): void {
            root.clearHistory()
        }
    }

    NotificationServer {
        id: server

        keepOnReload: false

        bodySupported: true
        bodyMarkupSupported: false
        actionsSupported: true
        imageSupported: true

        onNotification: notification => {
            root.archive(notification)

            if (
                root.doNotDisturb
                && notification.urgency
                    !== NotificationUrgency.Critical
            ) {
                notification.tracked = true
                notification.expire()
                return
            }

            if (
                server.trackedNotifications.values.length === 0
            ) {
                root.targetScreen = root.focusedScreen()
            }

            notification.tracked = true

            console.log(
                "Midnight Dispatch:",
                notification.appName,
                notification.summary
            )
        }
    }
}
