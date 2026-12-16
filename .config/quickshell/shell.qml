import Quickshell
import QtQuick
import "modules/bar"
import "modules/wallpaper"
import "modules/launcher"
import "modules/notifications"
import "services"

ShellRoot {
    Component.onCompleted: {
        Maintenance.refresh()
    }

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
