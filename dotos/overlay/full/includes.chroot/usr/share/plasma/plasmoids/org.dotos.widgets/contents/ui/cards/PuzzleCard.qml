/* Daily "Lights Out": the same puzzle for everybody each day. */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: card
    property var board
    property string size
    property var cells: []
    property int moves: 0
    readonly property bool solved: cells.length > 0 && cells.every(function (c) { return !c; })

    function press(list, r, c) {
        [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1]].forEach(function (d) {
            var rr = r + d[0], cc = c + d[1];
            if (rr >= 0 && rr < 5 && cc >= 0 && cc < 5) { list[rr * 5 + cc] = !list[rr * 5 + cc]; }
        });
    }
    Component.onCompleted: {
        var d = new Date();
        var seed = d.getFullYear() * 10000 + (d.getMonth() + 1) * 100 + d.getDate();
        var l = []; for (var i = 0; i < 25; ++i) { l.push(false); }
        for (var k = 0; k < 9; ++k) { seed = (seed * 1103515245 + 12345) % 2147483648; press(l, Math.floor(seed / 7) % 5, Math.floor(seed / 11) % 5); }
        if (l.every(function (c) { return !c; })) { press(l, 2, 2); }
        cells = l;
    }
    Grid {
        Layout.alignment: Qt.AlignHCenter
        columns: 5
        spacing: 3
        Repeater {
            model: 25
            delegate: Rectangle {
                required property int index
                width: Kirigami.Units.gridUnit * 1.3; height: width; radius: width / 4
                color: card.cells[index] ? Kirigami.Theme.highlightColor
                     : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.12)
                MouseArea {
                    anchors.fill: parent
                    onClicked: { var l = card.cells.slice(); card.press(l, Math.floor(index / 5), index % 5); card.cells = l; card.moves++; }
                }
            }
        }
    }
    PlasmaComponents3.Label {
        Layout.alignment: Qt.AlignHCenter
        opacity: 0.7
        text: card.solved ? i18n("Solved in %1 moves!", card.moves) : i18n("Turn all lights off.")
    }
}
