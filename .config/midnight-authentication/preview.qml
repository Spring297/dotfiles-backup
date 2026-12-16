import Quickshell
import QtQuick
ShellRoot {
    FloatingWindow {
        implicitWidth: 1280
        implicitHeight: 800
        LoginView {
            id: view
            anchors.fill: parent
            wallpaper: Qt.resolvedUrl("assets/login.jpg")
            onSubmitted: secret => {
                busy = true
                status = "PREVIEW // SIMULATED AUTHENTICATION"
                demo.start()
            }
            Timer { id: demo; interval: 700; onTriggered: { view.granted = true; view.status = "PREVIEW // ACCESS GRANTED"; reset.start() } }
            Timer { id: reset; interval: 2400; onTriggered: { view.granted = false; view.busy = false; view.status = "AWAITING OPERATOR" } }
        }
    }
}
