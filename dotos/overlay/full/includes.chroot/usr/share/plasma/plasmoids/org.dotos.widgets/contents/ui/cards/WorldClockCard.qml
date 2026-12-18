import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: card
    property var board
    property string size
    property var zones: []
    function refresh() {
        if (!board) { return; }
        board.run("/usr/bin/dotos-widgets worldclock " + Plasmoid.configuration.worldClocks.replace(/[^A-Za-z0-9_\/ +-]/g, ""),
                  function (out) { try { card.zones = JSON.parse(out); } catch (e) { card.zones = []; } });
    }
    Component.onCompleted: refresh()
    Timer { interval: 30000; running: card.visible; repeat: true; onTriggered: card.refresh() }
    Repeater {
        model: card.zones
        delegate: RowLayout {
            required property var modelData
            Layout.fillWidth: true
            PlasmaComponents3.Label { Layout.fillWidth: true; text: modelData.city }
            PlasmaComponents3.Label { text: modelData.day + " " + modelData.time; color: Kirigami.Theme.highlightColor }
        }
    }
    Item { Layout.fillHeight: true }
}
