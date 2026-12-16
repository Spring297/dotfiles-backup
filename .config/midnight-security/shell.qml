import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import QtQuick

ShellRoot {
    id: root
    property string status: "INITIALIZING AUTHENTICATION"
    property bool verified: false
    property bool submitting: false
    property int clearSerial: 0
    property int failureSerial: 0
    readonly property bool ready: lock.secure && pam.active && pam.responseRequired && !pam.responseVisible && !verified && !submitting
    function submit(secret) {
        if (!ready || !secret.length) return
        submitting = true
        clearSerial++
        status = "VERIFYING IDENTITY"
        pam.respond(secret)
    }
    PamContext {
        id: pam
        config: "midnight-security"
        onPamMessage: {
            root.submitting = false
            root.status = root.ready ? "AWAITING AUTHENTICATION" : "AUTHENTICATION IN PROGRESS"
        }
        onCompleted: function(result) {
            root.submitting = false
            root.clearSerial++
            if (result === PamResult.Success && lock.secure) {
                root.verified = true
                root.status = "IDENTITY VERIFIED"
                unlockDelay.start()
            } else {
                root.status = "ACCESS DENIED"
                root.failureSerial++
                retry.start()
            }
        }
    }
    Timer { id: retry; interval: 1800; onTriggered: { if (lock.secure && !root.verified && !pam.active) { if (!pam.start()) root.status = "PAM UNAVAILABLE" } } }
    Timer { id: unlockDelay; interval: 1100; onTriggered: { if (root.verified && lock.secure) { lock.locked = false; Qt.callLater(Qt.quit) } } }
    WlSessionLock {
        id: lock
        onSecureChanged: {
            if (secure && !pam.active && !root.verified) {
                if (!pam.start()) { root.status = "PAM UNAVAILABLE"; retry.start() }
            }
        }
        WlSessionLockSurface {
            id: surface
            color: "#0B0E24"
            LockView {
                anchors.fill: parent
                wallpaper: "file:///home/Spring/.config/quickshell/assets/wallpapers/" + (surface.screen.name === "DP-2" ? "ultrawide.jpg" : surface.screen.name === "DP-1" ? "secondary.jpg" : surface.width / Math.max(1, surface.height) > 2 ? "ultrawide.jpg" : "secondary.jpg")
                secured: lock.secure
                ready: root.ready
                verified: root.verified
                status: root.status
                clearSerial: root.clearSerial
                failureSerial: root.failureSerial
                onSubmitted: secret => root.submit(secret)
            }
        }
    }
    Component.onCompleted: lock.locked = true
}
