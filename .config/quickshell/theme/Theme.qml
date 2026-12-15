pragma Singleton

import QtQuick

QtObject {
    readonly property color background: "#0B0E24"
    readonly property color surface: "#17132F"
    readonly property color purple: "#B56CFF"
    readonly property color pink: "#F58BD8"
    readonly property color blue: "#68B8FF"
    readonly property color foreground: "#E4DDF7"
    readonly property color muted: "#857B9F"

    readonly property string fontFamily: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 14

    readonly property int radius: 12
    readonly property int borderWidth: 1
    readonly property int barHeight: 38
    readonly property int margin: 10
    readonly property int panelPadding: 24
    readonly property int panelSpacing: 16
    readonly property int panelMinWidth: 180
}
