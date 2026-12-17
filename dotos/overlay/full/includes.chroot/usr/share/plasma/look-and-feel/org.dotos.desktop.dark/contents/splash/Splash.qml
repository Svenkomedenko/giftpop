/* dotos login splash (KSplashQML) */
import QtQuick 2.15

Rectangle {
    id: root
    color: "#101624"
    property int stage

    Image {
        id: logo
        source: "images/logo.png"
        width: 128; height: 128
        sourceSize.width: 256; sourceSize.height: 256
        fillMode: Image.PreserveAspectFit
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -30
    }

    Row {
        id: dots
        spacing: 14
        anchors.top: logo.bottom
        anchors.topMargin: 40
        anchors.horizontalCenter: parent.horizontalCenter
        Repeater {
            model: 5
            Rectangle {
                width: 10; height: 10; radius: 5
                color: "#FFFFFF"
                opacity: index < root.stage + 1 ? 1.0 : 0.25
                Behavior on opacity { NumberAnimation { duration: 250 } }
            }
        }
    }
}
