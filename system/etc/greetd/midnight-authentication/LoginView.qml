import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell

Item {
    id: root
    property url wallpaper
    property bool standby: false
    property string status: "AWAITING OPERATOR"
    property string username: "Spring"
    property bool busy: false
    property bool granted: false
    property bool failed: false
    property string prompt: "Enter password"
    property bool echoResponse: false
    readonly property string fontName: "JetBrainsMono Nerd Font"
    signal submitted(string secret)

    function restoreFocus() {
        if (!standby && !busy) password.forceActiveFocus()
    }
    onBusyChanged: restoreFocus()
    onStandbyChanged: restoreFocus()
    function submit() {
        if (standby || busy || granted || password.text.length === 0) return
        let secret = password.text
        password.clear()
        submitted(secret)
        restoreFocus()
    }

    SystemClock { id: clock; precision: SystemClock.Seconds }
    Rectangle { anchors.fill: parent; color: "#0B0E24" }
    Image {
        anchors.fill: parent
        source: root.wallpaper
        fillMode: Image.PreserveAspectCrop
        opacity: status === Image.Ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 900 } }
    }
    Rectangle { anchors.fill: parent; color: "#0B0E24"; opacity: 0.10 }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#990B0E24" }
            GradientStop { position: 0.55; color: "#220B0E24" }
            GradientStop { position: 1; color: "#000B0E24" }
        }
    }
    Column {
        anchors.left: parent.left; anchors.top: parent.top; anchors.margins: 40
        spacing: 8
        Text { text: "◈  M I D N I G H T  R A D I O"; color: "#F58BD8"; font.family: root.fontName; font.pixelSize: 20; font.bold: true }
        Text { text: root.standby ? "STANDBY // FREQUENCY 02" : "AUTHENTICATION // FREQUENCY 01"; color: "#E4DDF7"; font.family: root.fontName; font.pixelSize: 15 }
    }
    Text { anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 40; text: "● SYSTEM ONLINE"; color: "#A8E6CF"; font.family: root.fontName; font.pixelSize: 13 }
    Column {
        id: interfaceColumn
        visible: !root.standby
        anchors.left: parent.left; anchors.leftMargin: Math.max(32, parent.width * 0.075)
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(580, parent.width - 80)
        spacing: 16
        opacity: 0
        transform: Translate { id: entrance; y: 24 }
        Component.onCompleted: intro.start()
        ParallelAnimation {
            id: intro
            NumberAnimation { target: interfaceColumn; property: "opacity"; to: 1; duration: 850 }
            NumberAnimation { target: entrance; property: "y"; to: 0; duration: 850; easing.type: Easing.OutCubic }
        }
        Text { text: "Welcome back."; color: "#E4DDF7"; font.family: root.fontName; font.pixelSize: 52; font.bold: true }
        Text { text: "THE NIGHT IS STILL YOUNG."; color: "#F58BD8"; font.family: root.fontName; font.pixelSize: 14 }
        Rectangle {
            width: parent.width; height: form.implicitHeight + 48; radius: 14
            color: "#ED17132F"; border.width: 2; border.color: root.granted ? "#A8E6CF" : root.failed ? "#FF527D" : root.busy ? "#F58BD8" : "#B56CFF"
            Behavior on border.color { ColorAnimation { duration: 250 } }
            SequentialAnimation on border.width {
                loops: Animation.Infinite
                NumberAnimation { to: 3; duration: 1800 }
                NumberAnimation { to: 1; duration: 1800 }
            }
            ColumnLayout {
                id: form
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 24
                spacing: 16
                RowLayout {
                    spacing: 16
                    Rectangle {
                        Layout.preferredWidth: 58; Layout.preferredHeight: 58; radius: 29; color: "#35264F"; border.color: "#B56CFF"
                        Text { anchors.centerIn: parent; text: "◈"; color: "#F58BD8"; font.pixelSize: 32 }
                    }
                    ColumnLayout {
                        Text { text: root.username; color: "#E4DDF7"; font.family: root.fontName; font.pixelSize: 23; font.bold: true }
                        Text { text: "OPERATOR // 01"; color: "#857B9F"; font.family: root.fontName; font.pixelSize: 15 }
                    }
                }
                Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: "#35264F" }
                Text { text: "ACCESS CREDENTIALS"; color: "#857B9F"; font.family: root.fontName; font.pixelSize: 15 }
                TextField {
                    id: password
                    Layout.fillWidth: true; implicitHeight: 60
                    enabled: !root.busy && !root.standby && !root.granted
                    echoMode: root.echoResponse ? TextInput.Normal : TextInput.Password
                    inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
                    placeholderText: root.prompt
                    placeholderTextColor: "#857B9F"; color: "#E4DDF7"
                    font.family: root.fontName; font.pixelSize: 19; leftPadding: 14
                    background: Rectangle { radius: 8; color: "#0B0E24"; border.color: password.activeFocus ? "#F58BD8" : "#49345F" }
                    Component.onCompleted: root.restoreFocus()
                    onAccepted: root.submit()
                }
                Button {
                    id: loginButton
                    Layout.fillWidth: true; implicitHeight: 56
                    enabled: !root.standby && !root.busy && !root.granted && password.text.length > 0
                    onClicked: root.submit()
                    contentItem: Text { text: root.granted ? "ACCESS GRANTED" : root.busy ? "AUTHENTICATING..." : "INITIATE TRANSMISSION"; color: "#0B0E24"; font.family: root.fontName; font.bold: true; font.pixelSize: 14; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    background: Rectangle { radius: 8; color: root.granted ? "#A8E6CF" : loginButton.down ? "#68B8FF" : loginButton.hovered ? "#F58BD8" : "#B56CFF"; opacity: loginButton.enabled || root.granted ? 1 : 0.5; Behavior on color { ColorAnimation { duration: 160 } } }
                }
                Text { text: "SESSION // NIRI"; color: "#857B9F"; font.family: root.fontName; font.pixelSize: 15 }
                Text { Layout.fillWidth: true; text: "● " + root.status; wrapMode: Text.WordWrap; color: root.failed ? "#FF527D" : root.busy && !root.granted ? "#F58BD8" : "#A8E6CF"; font.family: root.fontName; font.pixelSize: 15 }
            }
        }
    }
    Column {
        anchors.centerIn: parent
        visible: root.standby
        spacing: 16
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "◈"; color: "#F58BD8"; font.pixelSize: 72 }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "M I D N I G H T  R A D I O"; color: "#E4DDF7"; font.family: root.fontName; font.pixelSize: 28; font.bold: true }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: root.granted ? "● TRANSMISSION AUTHORIZED" : "● AWAITING OPERATOR AUTHENTICATION"; color: root.granted ? "#A8E6CF" : "#857B9F"; font.family: root.fontName; font.pixelSize: 14 }
    }
    Column {
        anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 40
        spacing: 4
        Text { anchors.right: parent.right; text: Qt.formatDateTime(clock.date, "hh:mm AP"); color: "#E4DDF7"; font.family: root.fontName; font.pixelSize: 64 }
        Text { anchors.right: parent.right; text: Qt.formatDateTime(clock.date, "dddd // MMMM dd").toUpperCase(); color: "#F58BD8"; font.family: root.fontName; font.pixelSize: 15 }
    }
    Text { anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.margins: 40; text: "MIDNIGHT AUTHENTICATION // ARCH LINUX"; color: "#857B9F"; font.family: root.fontName; font.pixelSize: 11 }
    Rectangle {
        anchors.fill: parent; color: "black"; z: 100
        opacity: root.granted ? 1 : 0
        Behavior on opacity { SequentialAnimation { PauseAnimation { duration: 650 } NumberAnimation { duration: 450 } } }
    }
}
