import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Greetd
import QtQuick

ShellRoot {
    id: root

    property bool awaitingPrompt: false
    property string pendingSecret: ""
    property bool hasPendingSecret: false

    property bool busy: false
    property bool granted: false
    property bool failed: false
    property bool echoResponse: false

    property string status: "AWAITING OPERATOR"
    property string prompt: "Enter password"
    property string username: "Spring"

    readonly property var primaryScreen:
        Quickshell.screens.find(s => s.name === "DP-2")
        || Quickshell.screens[0]
        || null

    function clearPending() {
        pendingSecret = ""
        hasPendingSecret = false
        awaitingPrompt = false
    }

    function fail(message) {
        clearPending()
        launchTimer.stop()

        granted = false
        failed = true
        busy = false

        prompt = "Enter password"
        echoResponse = false
        status = message
    }

    function authenticate(secret) {
        if (busy || granted)
            return

        if (!Greetd.available) {
            fail("GREETD UNAVAILABLE")
            return
        }

        failed = false
        busy = true
        status = "AUTHENTICATING"

        if (awaitingPrompt) {
            awaitingPrompt = false
            Greetd.respond(secret)
        } else {
            pendingSecret = secret
            hasPendingSecret = true
            Greetd.createSession(username)
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: greeterWindow

            required property var modelData

            screen: modelData

            readonly property bool primary:
                screen === root.primaryScreen

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            color: "#0B0E24"

            exclusionMode: ExclusionMode.Ignore

            WlrLayershell.layer: WlrLayer.Overlay

            WlrLayershell.keyboardFocus:
                primary
                    ? WlrKeyboardFocus.Exclusive
                    : WlrKeyboardFocus.None

            LoginView {
                anchors.fill: parent

                wallpaper: "file:///etc/greetd/midnight-authentication/assets/login.jpg"

                standby: !greeterWindow.primary

                username: root.username
                status: root.status
                prompt: root.prompt

                busy: root.busy
                granted: root.granted
                failed: root.failed
                echoResponse: root.echoResponse

                onSubmitted: secret => {
                    if (greeterWindow.primary)
                        root.authenticate(secret)
                }
            }
        }
    }

    Connections {
        target: Greetd

        function onAuthMessage(
            message,
            error,
            responseRequired,
            echoResponse
        ) {
            if (!responseRequired) {
                root.status = message
                return
            }

            if (root.hasPendingSecret && !echoResponse) {
                let secret = root.pendingSecret

                root.pendingSecret = ""
                root.hasPendingSecret = false

                Greetd.respond(secret)
            } else {
                root.pendingSecret = ""
                root.hasPendingSecret = false
                root.awaitingPrompt = true

                root.prompt = message
                root.echoResponse = echoResponse
                root.status = message
                root.busy = false
            }
        }

        function onAuthFailure(message) {
            root.fail("ACCESS DENIED // " + message)
        }

        function onError(error) {
            root.fail("AUTHENTICATION ERROR // " + error)
        }

        function onReadyToLaunch() {
            root.clearPending()

            root.busy = true
            root.granted = true
            root.status = "IDENTITY VERIFIED"

            launchTimer.start()
        }
    }

    Timer {
        id: launchTimer

        interval: 1200
        repeat: false

        onTriggered: {
            Greetd.launch(["/usr/bin/niri-session"])
        }
    }
}
