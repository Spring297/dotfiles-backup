import Quickshell
import Quickshell.Wayland
import QtQuick
import "../../theme"

PanelWindow {
    id: root

    required property var modelData
    screen: modelData

    property var wallpapers: ({
        "DP-2": "ultrawide.jpg",
        "DP-1": "secondary.jpg"
    })

    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "midnight-wallpaper"

    exclusionMode: ExclusionMode.Ignore
    focusable: false

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: Theme.background

    mask: Region {}

    Image {
        anchors.fill: parent

        source: Qt.resolvedUrl(
            "../../assets/wallpapers/" +
            (root.wallpapers[root.screen.name] || "ultrawide.jpg")
        )

        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        smooth: true
    }
}
