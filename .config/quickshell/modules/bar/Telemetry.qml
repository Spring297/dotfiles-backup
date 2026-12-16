import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../services"

RowLayout {
    id: root

    spacing: 18

    component Metric: Item {
        id: metric

        required property string label
        required property var value
        required property color accent

        property var temperature: null
        property int warmThreshold: 75
        property int hotThreshold: 85

        implicitWidth: 108
        implicitHeight: 22

        Row {
            id: header

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top

            spacing: 6

            Text {
                text: metric.label

                color: metric.accent
                font.family: Theme.fontFamily
                font.pixelSize: 11
                font.bold: true
            }

            Text {
                visible: metric.temperature !== null

                text: metric.temperature === null
                    ? ""
                    : Math.round(metric.temperature) + "°"

                color: metric.temperature >= metric.hotThreshold
                    ? "#FF647C"
                    : metric.temperature >= metric.warmThreshold
                        ? "#FFD580"
                        : "#A8E6CF"

                font.family: Theme.fontFamily
                font.pixelSize: 11
                font.bold: true

                Behavior on color {
                    ColorAnimation {
                        duration: 300
                    }
                }
            }
        }

        Text {
            anchors.right: parent.right
            anchors.top: parent.top

            text: metric.value === null
                ? "--"
                : Math.round(metric.value) + "%"

            color: Theme.foreground
            font.family: Theme.fontFamily
            font.pixelSize: 11
        }

        Rectangle {
            id: track

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom

            height: 4
            radius: 2
            color: "#35264F"

            Rectangle {
                height: parent.height
                radius: 2

                width: parent.width * Math.max(
                    0,
                    Math.min(1, (metric.value || 0) / 100)
                )

                color: metric.accent

                Behavior on width {
                    NumberAnimation {
                        duration: 450
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }

    Metric {
        label: "CPU"
        value: SystemMonitor.cpu
        temperature: SystemMonitor.cpuTemp
        accent: Theme.pink

        warmThreshold: 80
        hotThreshold: 95
    }

    Metric {
        label: "RAM"
        value: SystemMonitor.ram
        accent: Theme.purple
    }

    Metric {
        label: "GPU"
        value: SystemMonitor.gpu
        temperature: SystemMonitor.gpuTemp
        accent: Theme.blue

        warmThreshold: 75
        hotThreshold: 85
    }

    Metric {
        label: "VRAM"
        value: SystemMonitor.vram
        accent: Theme.purple
    }
}
