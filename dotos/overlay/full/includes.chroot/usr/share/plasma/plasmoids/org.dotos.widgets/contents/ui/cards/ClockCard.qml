import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: card
    property var board
    property string size
    property date now: new Date()
    property var events: []
    spacing: 2

    function refresh() {
        now = new Date();
        if (board) {
            board.run("/usr/bin/dotos-widgets events 7", function (out) {
                try { card.events = JSON.parse(out); } catch (e) { card.events = []; }
            });
        }
    }
    Component.onCompleted: refresh()
    Timer { interval: 30000; running: card.visible; repeat: true; onTriggered: card.refresh() }

    PlasmaComponents3.Label {
        text: Qt.formatTime(card.now, "hh:mm")
        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 2.4
        font.weight: Font.Light
    }
    PlasmaComponents3.Label { text: Qt.formatDate(card.now, "dddd, d. MMMM yyyy"); opacity: 0.7 }
    PlasmaComponents3.Label { text: i18n("Upcoming"); font.weight: Font.DemiBold; Layout.topMargin: Kirigami.Units.smallSpacing }
    Repeater {
        model: card.events
        delegate: PlasmaComponents3.Label {
            required property var modelData
            Layout.fillWidth: true
            elide: Text.ElideRight
            text: Qt.formatDateTime(new Date(modelData.start), modelData.allday ? "dd.MM." : "dd.MM. hh:mm") + "  " + modelData.summary
        }
    }
    PlasmaComponents3.Label { visible: card.events.length === 0; text: i18n("No upcoming events"); opacity: 0.6 }
    Item { Layout.fillHeight: true }
    PlasmaComponents3.Button {
        text: i18n("Open Calendar")
        onClicked: card.board.run("sh -c 'merkuro-calendar || korganizer'", null)
    }
}
