import Quickshell
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    property url wallpaper
    property bool secured: false
    property bool ready: false
    property bool verified: false
    property string status: "VISUAL PREVIEW"
    property int clearSerial: 0
    property int failureSerial: 0
    signal submitted(string secret)
    readonly property color accent: verified ? "#A8E6CF" : status === "ACCESS DENIED" ? "#FF527D" : "#B56CFF"
    readonly property string mono: "JetBrainsMono Nerd Font"
    onClearSerialChanged: password.clear()
    onReadyChanged: if (ready) password.forceActiveFocus()
    onFailureSerialChanged: shake.restart()
    onVerifiedChanged: if (verified) exitAnimation.start()
    SystemClock { id: clock; precision: SystemClock.Minutes }
    Rectangle { anchors.fill: parent; color: "#0B0E24" }
    Image {
        anchors.fill: parent; source: root.wallpaper; fillMode: Image.PreserveAspectCrop; asynchronous: true
        opacity: status === Image.Ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 650 } }
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: "#900B0E24" }
            GradientStop { position: 0.5; color: "#400B0E24" }
            GradientStop { position: 1; color: "#A00B0E24" }
        }
    }
    Canvas {
        anchors.fill: parent
        onPaint: { const ctx = getContext("2d"); ctx.clearRect(0,0,width,height); ctx.fillStyle = "rgba(0,0,0,0.12)"; for(let y=0;y<height;y+=4) ctx.fillRect(0,y,width,1) }
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
    }
    Text { anchors.top: parent.top; anchors.left: parent.left; anchors.margins: 32; text: "◈ M I D N I G H T  S E C U R I T Y"; color: "#F58BD8"; font.family: root.mono; font.pixelSize: 15; font.bold: true }
    Text { anchors.top: parent.top; anchors.right: parent.right; anchors.margins: 32; text: root.secured ? "● SESSION PROTECTION ACTIVE" : "○ NOT SECURED"; color: root.secured ? "#A8E6CF" : "#FFBF69"; font.family: root.mono; font.pixelSize: 12 }
    ColumnLayout {
        id: content
        anchors.centerIn: parent
        width: Math.min(480,parent.width-48)
        spacing: 16
        opacity: 0
        Component.onCompleted: entrance.start()
        SequentialAnimation { id: entrance; PauseAnimation { duration: 250 } NumberAnimation { target: content; property: "opacity"; to: 1; duration: 650; easing.type: Easing.OutCubic } }
        SequentialAnimation { id: exitAnimation; PauseAnimation { duration: 550 } NumberAnimation { target: content; property: "opacity"; to: 0; duration: 450; easing.type: Easing.InCubic } }
        Text { Layout.alignment: Qt.AlignHCenter; text: Qt.formatDateTime(clock.date,"hh:mm AP"); color: "#E4DDF7"; font.family: root.mono; font.pixelSize: Math.min(100, content.width / 5); font.bold: true }
        Text { Layout.alignment: Qt.AlignHCenter; text: Qt.formatDateTime(clock.date,"dddd · MMMM dd").toUpperCase(); color: "#F58BD8"; font.family: root.mono; font.pixelSize: 15; font.letterSpacing: 2 }
        Item { Layout.preferredHeight: 18 }
        Rectangle {
            id: card
            Layout.fillWidth: true
            implicitHeight: fields.implicitHeight+56
            radius: 16; color: "#E617132F"; border.color: root.accent; border.width: 2
            Rectangle {
                anchors.fill: parent
                anchors.margins: -5
                radius: card.radius + 5
                color: "transparent"
                border.color: root.accent
                border.width: 2
                opacity: 0.15
                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.55; duration: 1800; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 0.15; duration: 1800; easing.type: Easing.InOutSine }
                }
            }
            Behavior on border.color { ColorAnimation { duration: 180 } }
            transform: Translate { id: shakeOffset }
            SequentialAnimation { id: shake; NumberAnimation { target: shakeOffset; property: "x"; to: -12; duration: 60 } NumberAnimation { target: shakeOffset; property: "x"; to: 12; duration: 90 } NumberAnimation { target: shakeOffset; property: "x"; to: -6; duration: 70 } NumberAnimation { target: shakeOffset; property: "x"; to: 0; duration: 90 } }
            ColumnLayout {
                id: fields
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 28
                spacing: 16
                Text { Layout.alignment: Qt.AlignHCenter; text: root.verified ? "󰄬" : "󰌾"; color: root.accent; font.family: root.mono; font.pixelSize: 42 }
                Text { Layout.alignment: Qt.AlignHCenter; text: root.verified ? "IDENTITY VERIFIED" : root.secured ? "SESSION SECURED" : "VISUAL PREVIEW"; color: root.verified ? root.accent : "#F58BD8"; font.family: root.mono; font.pixelSize: 19; font.bold: true; font.letterSpacing: 2 }
                Text { Layout.alignment: Qt.AlignHCenter; text: "OPERATOR // SPRING"; color: "#857B9F"; font.family: root.mono; font.pixelSize: 12 }
                TextField {
                    id: password
                    Layout.fillWidth: true; Layout.preferredHeight: 48
                    enabled: root.ready; focus: true
                    echoMode: TextInput.Password; selectByMouse: false
                    inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
                    placeholderText: "Enter access credentials"; placeholderTextColor: "#857B9F"; color: "#E4DDF7"; font.family: root.mono; font.pixelSize: 14; leftPadding: 14
                    background: Rectangle { radius: 8; color: "#0B0E24"; border.color: password.activeFocus ? root.accent : "#35264F" }
                    Keys.onPressed: event => { if (event.matches(StandardKey.Copy) || event.matches(StandardKey.Cut) || event.matches(StandardKey.Paste)) event.accepted = true }
                    onAccepted: if (root.ready && text.length) { let secret = text; clear(); root.submitted(secret) }
                }
                Button {
                    id: resume
                    Layout.fillWidth: true; Layout.preferredHeight: 44
                    enabled: root.ready && password.length > 0
                    onClicked: { let secret = password.text; password.clear(); root.submitted(secret) }
                    background: Rectangle { radius: 8; color: resume.enabled ? root.accent : "#35264F" }
                    contentItem: Text { text: "RESUME TRANSMISSION"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; color: resume.enabled ? "#0B0E24" : "#857B9F"; font.family: root.mono; font.bold: true; font.pixelSize: 13 }
                }
                Text { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: "● " + root.status; color: root.accent; font.family: root.mono; font.pixelSize: 11; wrapMode: Text.Wrap }
            }
        }
    }
    Text { anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.margins: 32; text: "ARCH LINUX // SECURITY PROTOCOL 01"; color: "#857B9F"; font.family: root.mono; font.pixelSize: 12 }
    Text { anchors.bottom: parent.bottom; anchors.right: parent.right; anchors.margins: 32; text: root.secured ? "ACCESS RESTRICTED" : "DIAGNOSTIC MODE"; color: root.accent; font.family: root.mono; font.pixelSize: 12 }
}
