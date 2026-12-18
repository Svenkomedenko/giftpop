import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: card
    property var board
    property string size
    property string status: ""
    property string title: ""
    property string artist: ""

    function refresh() {
        if (!board) { return; }
        board.run("playerctl metadata --format '{{status}}|{{artist}}|{{title}}'", function (out) {
            var p = out.trim().split("|");
            card.status = p.length >= 3 ? p[0] : "";
            card.artist = p.length >= 3 ? p[1] : "";
            card.title = p.length >= 3 ? p.slice(2).join("|") : "";
        });
    }
    function act(a) { board.run("playerctl " + a, function () { card.refresh(); }); }
    Component.onCompleted: refresh()
    Timer { interval: 3000; running: card.visible; repeat: true; onTriggered: card.refresh() }

    PlasmaComponents3.Label {
        Layout.fillWidth: true
        elide: Text.ElideRight
        font.weight: Font.DemiBold
        text: card.title.length > 0 ? card.title : i18n("Nothing playing")
    }
    PlasmaComponents3.Label { Layout.fillWidth: true; elide: Text.ElideRight; opacity: 0.7; text: card.artist }
    Item { Layout.fillHeight: true }
    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        PlasmaComponents3.ToolButton { icon.name: "media-skip-backward"; onClicked: card.act("previous") }
        PlasmaComponents3.ToolButton {
            icon.name: card.status === "Playing" ? "media-playback-pause" : "media-playback-start"
            onClicked: card.act("play-pause")
        }
        PlasmaComponents3.ToolButton { icon.name: "media-skip-forward"; onClicked: card.act("next") }
    }
}
