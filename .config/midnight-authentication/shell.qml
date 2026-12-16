import Quickshell
import Quickshell.Services.Greetd
import QtQuick

ShellRoot {
    id: root
    property bool awaitingPrompt: false
    property string pendingSecret: ""
    property bool hasPendingSecret: false
    function fail(message) {
        pendingSecret = ""
        hasPendingSecret = false
        awaitingPrompt = false
        launchTimer.stop()
        view.granted = false
        view.failed = true
        view.busy = false
        view.prompt = "Enter password"
        view.echoResponse = false
        view.status = message
    }
    FloatingWindow {
        visible: true
        implicitWidth: 1280
        implicitHeight: 800
        LoginView {
            id: view
            anchors.fill: parent
            wallpaper: Qt.resolvedUrl("assets/login.webp")
            onSubmitted: secret => {
                if (!Greetd.available) { root.fail("GREETD UNAVAILABLE"); return }
                failed = false
                busy = true
                status = "AUTHENTICATING"
                if (root.awaitingPrompt) {
                    root.awaitingPrompt = false
                    Greetd.respond(secret)
                } else {
                    root.pendingSecret = secret
                    root.hasPendingSecret = true
                    Greetd.createSession(username)
                }
            }
        }
    }
    Connections {
        target: Greetd
        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (!responseRequired) { view.status = message; return }
            if (root.hasPendingSecret && !echoResponse) {
                let secret = root.pendingSecret
                root.pendingSecret = ""
                root.hasPendingSecret = false
                Greetd.respond(secret)
            } else {
                root.pendingSecret = ""
                root.hasPendingSecret = false
                root.awaitingPrompt = true
                view.prompt = message
                view.echoResponse = echoResponse
                view.status = message
                view.busy = false
            }
        }
        function onAuthFailure(message) { root.fail("ACCESS DENIED // " + message) }
        function onError(error) { root.fail("AUTHENTICATION ERROR // " + error) }
        function onReadyToLaunch() {
            root.pendingSecret = ""
            root.hasPendingSecret = false
            root.awaitingPrompt = false
            view.busy = true
            view.granted = true
            view.status = "IDENTITY VERIFIED"
            launchTimer.start()
        }
    }
    Timer {
        id: launchTimer
        interval: 1200
        onTriggered: Greetd.launch(["/usr/bin/niri-session"])
    }
}
