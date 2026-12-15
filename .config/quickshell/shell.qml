import Quickshell
import QtQuick
import "modules/bar"
import "modules/wallpaper"

ShellRoot {
    Variants {
        model: Quickshell.screens

        Wallpaper {}
    }

    Variants {
        model: Quickshell.screens

        Bar {}
    }
}
