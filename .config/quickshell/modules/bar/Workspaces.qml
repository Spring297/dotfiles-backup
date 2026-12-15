import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../services"

RowLayout {
    id: root

    required property string outputName

    spacing: 8

    property var localWorkspaces: Niri.workspaces
        .filter(w => w.output === root.outputName)
        .sort((a, b) => a.idx - b.idx)

    Text {
        text: "◈"

        color: Theme.pink
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize + 4
        font.bold: true
    }

    Rectangle {
        Layout.preferredWidth: 1
        Layout.preferredHeight: 22

        color: Theme.purple
        opacity: 0.4
    }

    Repeater {
        model: root.localWorkspaces

        Rectangle {
            id: workspace

            required property var modelData

            property bool active: modelData.is_active

            property bool occupied: Niri.windows.some(
                w => w.workspace_id === modelData.id
            )

            Layout.preferredWidth: active ? 46 : 30
            Layout.preferredHeight: 30

            radius: 9

            color: active
                ? Theme.purple
                : occupied
                    ? "#35264F"
                    : "transparent"

            border.width: 1

            border.color: active
                ? Theme.pink
                : mouse.containsMouse
                    ? Theme.purple
                    : "transparent"

            Behavior on Layout.preferredWidth {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on color {
                ColorAnimation {
                    duration: 180
                }
            }

            Behavior on border.color {
                ColorAnimation {
                    duration: 180
                }
            }

            Text {
                anchors.centerIn: parent

                text: workspace.modelData.idx

                color: workspace.active
                    ? Theme.background
                    : workspace.occupied
                        ? Theme.foreground
                        : Theme.muted

                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                font.bold: true

                Behavior on color {
                    ColorAnimation {
                        duration: 180
                    }
                }
            }

            MouseArea {
                id: mouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                onClicked: {
                    console.log(
                        "Clicked workspace:",
                        workspace.modelData.id
                    )

                    Niri.focusWorkspace(
                        workspace.modelData.id
                    )
                }
            }
        }
    }
}
