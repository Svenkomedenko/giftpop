/* Calamares installer slideshow for @DOTOS_EDITION_NAME@ (slideshow API 2) */
import QtQuick 2.0;
import calamares.slideshow 1.0;

Presentation
{
    id: presentation

    function nextSlide() {
        presentation.goToNextSlide();
    }

    Timer {
        id: advanceTimer
        interval: 15000
        running: presentation.activatedInCalamares
        repeat: true
        onTriggered: nextSlide()
    }

    component DotSlide: Slide {
        property string heading: ""
        property string body: ""
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#101624" }
                GradientStop { position: 1.0; color: "#1E2A4A" }
            }
            Image {
                id: logo
                source: "logo.png"
                width: 96; height: 96
                fillMode: Image.PreserveAspectFit
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: parent.height * 0.12
            }
            Text {
                id: title
                text: heading
                color: "#FFFFFF"
                font.pixelSize: 30
                font.weight: Font.DemiBold
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: logo.bottom
                anchors.topMargin: 24
            }
            Text {
                text: body
                color: "#C9D2E3"
                font.pixelSize: 17
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
                width: parent.width * 0.7
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: title.bottom
                anchors.topMargin: 18
            }
        }
    }

    DotSlide {
        heading: "Welcome to @DOTOS_EDITION_NAME@"
        body: "A calm, familiar desktop built on Debian. Sit back while the system is copied to your disk."
    }
    DotSlide {
        heading: "Everything you need, offline"
        body: "Office, mail, browser, photos, music, video and games are already installed. Find them in the Start menu with familiar names."
    }
    DotSlide {
        heading: "Widgets at a glance"
        body: "Press Win+W or click the weather button on the left of the taskbar to open the widgets board."
    }
    DotSlide {
        heading: "More apps with one click"
        body: "The App Store gives you Debian packages and Flathub apps. Updates arrive automatically."
    }

    function onActivate() {
        presentation.currentSlide = 0;
    }

    function onLeave() {
    }
}
