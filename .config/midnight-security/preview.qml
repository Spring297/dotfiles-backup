import Quickshell
import QtQuick

ShellRoot {
    FloatingWindow {
        implicitWidth: 1000
        implicitHeight: 760

        LockView {
            anchors.fill: parent

            wallpaper: "file:///home/Spring/.config/quickshell/assets/wallpapers/ultrawide.jpg"

            ready: true
            status: "PREVIEW // USE DUMMY TEXT ONLY"

            onSubmitted: secret => {
                status = "ACCESS DENIED"
                failureSerial++
            }
        }
    }
}
