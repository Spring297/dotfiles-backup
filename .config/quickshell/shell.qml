import Quickshell
import QtQuick

import "modules/bar"
import "modules/wallpaper"
import "modules/launcher"
import "modules/notifications"
import "modules/frequency"
import "modules/archive"
import "services"

ShellRoot {
    Component.onCompleted: {
        Maintenance.refresh()
        console.log("Midnight Idle", Idle.monitoring)
    }

    Variants {
        model: Quickshell.screens

        Wallpaper {}
    }

    Variants {
        model: Quickshell.screens

        Bar {}
    }

    Variants {
        model: Quickshell.screens

        FrequencyOverlay {}
    }

    Launcher {}

    SignalLog {}

    NotificationOverlay {}

    Archive {}
}
