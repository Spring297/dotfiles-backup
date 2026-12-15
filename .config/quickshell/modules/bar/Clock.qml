import Quickshell
import QtQuick
import "../../theme"

Text {
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    text: Qt.formatDateTime(
        clock.date,
        "ddd MMM dd  ·  hh:mm AP"
    ).toUpperCase()

    color: Theme.foreground
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize
    font.bold: true
}
