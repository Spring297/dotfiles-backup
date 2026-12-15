import QtQuick
import QtQuick.Layouts
import "../theme"

Rectangle {
    id: root

    default property alias content: contentLayout.data

    property int horizontalPadding: Theme.panelPadding
    property int minimumWidth: Theme.panelMinWidth

    color: Theme.surface
    radius: Theme.radius

    border.color: Theme.purple
    border.width: Theme.borderWidth

    implicitHeight: Theme.barHeight

    implicitWidth: Math.max(
        minimumWidth,
        contentLayout.implicitWidth + horizontalPadding * 2
    )

    RowLayout {
        id: contentLayout

        anchors.centerIn: parent
        spacing: Theme.panelSpacing
    }

    Behavior on implicitWidth {
        NumberAnimation {
            duration: 220
            easing.type: Easing.OutCubic
        }
    }
}
