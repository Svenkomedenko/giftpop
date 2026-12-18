import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: card
    property var board
    property string size
    property string mode: ""
    property double t0: 0
    property int seconds: 0
    function fmt(s) { var m = Math.floor(s / 60); var r = s % 60; return (m < 10 ? "0" : "") + m + ":" + (r < 10 ? "0" : "") + r; }

    Timer {
        id: tick
        interval: 1000
        repeat: true
        onTriggered: {
            var el = Math.floor((Date.now() - card.t0) / 1000);
            if (card.mode === "timer") {
                card.seconds = Math.max(0, minutes.value * 60 - el);
                if (card.seconds === 0) {
                    stop();
                    card.board.run("notify-send -i alarm-symbolic '" + i18n("Timer finished") + "'", null);
                }
            } else {
                card.seconds = el;
            }
        }
    }
    PlasmaComponents3.Label {
        Layout.alignment: Qt.AlignHCenter
        text: card.fmt(card.seconds)
        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 2.4
        font.weight: Font.Light
    }
    PlasmaComponents3.SpinBox { id: minutes; Layout.fillWidth: true; from: 1; to: 180; value: 5 }
    RowLayout {
        PlasmaComponents3.Button { text: i18n("Timer"); onClicked: { card.mode = "timer"; card.t0 = Date.now(); tick.restart(); } }
        PlasmaComponents3.Button { text: i18n("Stopwatch"); onClicked: { card.mode = "sw"; card.t0 = Date.now(); tick.restart(); } }
        PlasmaComponents3.Button { text: i18n("Stop"); onClicked: tick.stop() }
    }
}
