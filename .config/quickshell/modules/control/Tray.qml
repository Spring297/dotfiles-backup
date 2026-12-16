import Quickshell
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../../theme"

ColumnLayout {
    id: root

    required property var parentWindow

    property bool expanded: false

    readonly property int itemCount:
        SystemTray.items.values.length

    visible: itemCount > 0

    spacing: 8

    onItemCountChanged: {
        if (itemCount === 0)
            expanded = false
    }

    function reset() {
        expanded = false
    }

    // Section identification

    Text {
        text: "03 // BACKGROUND SERVICES"

        color: Theme.muted
        font.family: Theme.fontFamily
        font.pixelSize: 11
        font.bold: true
    }

    // Collapsible tray header

    Rectangle {
        Layout.fillWidth: true

        implicitHeight: 54
        radius: 8

        color: headerMouse.containsMouse
            ? "#35264F"
            : "#211A37"

        border.width: 1

        border.color: root.expanded
            ? Theme.purple
            : "#35264F"

        RowLayout {
            anchors.left: parent.left
            anchors.right: parent.right

            anchors.leftMargin: 12
            anchors.rightMargin: 12

            anchors.verticalCenter:
                parent.verticalCenter

            height: implicitHeight

            spacing: 12

            Text {
                Layout.alignment: Qt.AlignVCenter

                text: "󰘔"

                color: Theme.pink
                font.family: Theme.fontFamily
                font.pixelSize: 24
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter

                spacing: 4

                Text {
                    text: "MIDNIGHT TRAY"

                    color: Theme.pink
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.bold: true
                }

                Text {
                    text: root.itemCount
                        + (root.itemCount === 1
                            ? " registered service"
                            : " registered services")

                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                }
            }

            Text {
                Layout.alignment: Qt.AlignVCenter

                text: "󰅀"

                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 18

                rotation: root.expanded ? 180 : 0

                Behavior on rotation {
                    NumberAnimation {
                        duration: 220
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }

        MouseArea {
            id: headerMouse

            anchors.fill: parent

            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            onClicked: root.expanded = !root.expanded
        }

        Behavior on color {
            ColorAnimation {
                duration: 140
            }
        }

        Behavior on border.color {
            ColorAnimation {
                duration: 180
            }
        }
    }

    // Expandable application grid

    Item {
        Layout.fillWidth: true

        implicitHeight: root.expanded
            ? trayContent.implicitHeight
            : 0

        opacity: root.expanded ? 1 : 0

        clip: true
        enabled: root.expanded

        Behavior on implicitHeight {
            NumberAnimation {
                duration: 300
                easing.type: Easing.OutCubic
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: 180
            }
        }

        ColumnLayout {
            id: trayContent

            width: parent.width

            spacing: 10

            GridLayout {
                Layout.fillWidth: true

                columns: 3

                columnSpacing: 8
                rowSpacing: 8

                Repeater {
                    model: SystemTray.items

                    Rectangle {
                        id: trayCard

                        required property var modelData

                        readonly property var trayItem:
                            modelData

                        readonly property string appName:
                            trayItem.title
                            || trayItem.tooltipTitle
                            || trayItem.id
                            || "UNKNOWN"

                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.minimumWidth: 0
                        Layout.preferredHeight: 82

                        radius: 8

                        color: trayMouse.containsMouse
                            ? "#35264F"
                            : "#211A37"

                        border.width: 1

                        border.color: trayMouse.containsMouse
                            ? Theme.purple
                            : "#35264F"

                        Column {
                            anchors.centerIn: parent

                            width: parent.width - 16

                            spacing: 8

                            Item {
                                anchors.horizontalCenter:
                                    parent.horizontalCenter

                                width: 32
                                height: 32

                                Text {
                                    anchors.centerIn: parent

                                    text: "󰘔"

                                    color: Theme.purple
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 26

                                    visible:
                                        trayIcon.status
                                        !== Image.Ready
                                }

                                Image {
                                    id: trayIcon

                                    anchors.fill: parent

                                    source:
                                        trayCard.trayItem.icon

                                    sourceSize.width: 32
                                    sourceSize.height: 32

                                    fillMode:
                                        Image.PreserveAspectFit

                                    smooth: true

                                    scale:
                                        trayMouse.containsMouse
                                        ? 1.12
                                        : 1.0

                                    Behavior on scale {
                                        NumberAnimation {
                                            duration: 160

                                            easing.type:
                                                Easing.OutCubic
                                        }
                                    }
                                }
                            }

                            Text {
                                width: parent.width

                                text: trayCard.appName

                                horizontalAlignment:
                                    Text.AlignHCenter

                                elide: Text.ElideRight

                                color: Theme.foreground
                                font.family: Theme.fontFamily
                                font.pixelSize: 10
                            }
                        }

                        QsMenuAnchor {
                            id: trayMenu

                            menu: trayCard.trayItem.menu

                            anchor.window:
                                root.parentWindow

                            anchor.rect: {
                                let point =
                                    trayCard.mapToItem(
                                        null,
                                        0,
                                        0
                                    )

                                return Qt.rect(
                                    point.x,
                                    point.y,
                                    trayCard.width,
                                    trayCard.height
                                )
                            }
                        }

                        Connections {
                            target: root

                            function onExpandedChanged() {
                                if (!root.expanded)
                                    trayMenu.close()
                            }
                        }

                        MouseArea {
                            id: trayMouse

                            anchors.fill: parent

                            hoverEnabled: true

                            cursorShape:
                                Qt.PointingHandCursor

                            acceptedButtons:
                                Qt.LeftButton
                                | Qt.RightButton
                                | Qt.MiddleButton

                            onClicked: function(mouse) {
                                let item = trayCard.trayItem

                                if (mouse.button
                                    === Qt.RightButton) {

                                    if (item.hasMenu)
                                        trayMenu.open()

                                } else if (mouse.button
                                    === Qt.MiddleButton) {

                                    item.secondaryActivate()

                                } else if (item.onlyMenu) {

                                    if (item.hasMenu)
                                        trayMenu.open()

                                } else {

                                    item.activate()
                                }
                            }

                            onWheel: function(wheel) {
                                let horizontal =
                                    Math.abs(wheel.angleDelta.x)
                                    > Math.abs(wheel.angleDelta.y)

                                trayCard.trayItem.scroll(
                                    horizontal
                                    ? wheel.angleDelta.x
                                    : wheel.angleDelta.y,
                                    horizontal
                                )
                            }
                        }

                        ToolTip.visible:
                            trayMouse.containsMouse
                            && !trayMenu.visible

                        ToolTip.delay: 650

                        ToolTip.text:
                            trayCard.trayItem.tooltipTitle
                            || trayCard.appName

                        Behavior on color {
                            ColorAnimation {
                                duration: 140
                            }
                        }

                        Behavior on border.color {
                            ColorAnimation {
                                duration: 180
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "● SERVICES ONLINE"

                    color: "#A8E6CF"
                    font.family: Theme.fontFamily
                    font.pixelSize: 9
                }

                Item {
                    Layout.fillWidth: true
                }

                Text {
                    text: "SIGNAL // TRAY"

                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: 9
                }
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true

        implicitHeight: 1
        color: "#35264F"
    }
}
