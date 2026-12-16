import Quickshell
import QtQuick
import "modules/bar"
import "modules/wallpaper"
import "modules/launcher"
import "modules/notifications"

ShellRoot {
    Variants {
        model: Quickshell.screens

        Wallpaper {}
    }

    Variants {
        model: Quickshell.screens

        Bar {}
    }

    Launcher {}

    SignalLog {}

    NotificationOverlay {}
}
