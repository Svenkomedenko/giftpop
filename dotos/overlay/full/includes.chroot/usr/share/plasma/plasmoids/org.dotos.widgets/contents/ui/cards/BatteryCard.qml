import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents3

ColumnLayout {
    id: card
    property var board
    property string size
    property var state: ({ present: false })
    function refresh() {
        if (board) {
            board.run("/usr/bin/dotos-widgets battery", function (out) { try { card.state = JSON.parse(out); } catch (e) {} });
        }
    }
    Component.onCompleted: refresh()
    Timer { interval: 60000; running: card.visible; repeat: true; onTriggered: card.refresh() }
    PlasmaComponents3.Label {
        Layout.fillWidth: true
        wrapMode: Text.WordWrap
        text: card.state.present ? card.state.percent + "% · " + card.state.status : i18n("No battery (desktop or virtual machine)")
    }
    PlasmaComponents3.ProgressBar { Layout.fillWidth: true; from: 0; to: 100; value: card.state.present ? card.state.percent : 100 }
    Item { Layout.fillHeight: true }
}
