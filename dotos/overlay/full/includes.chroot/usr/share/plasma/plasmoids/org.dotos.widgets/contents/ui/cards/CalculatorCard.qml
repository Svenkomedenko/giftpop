import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: card
    property var board
    property string size

    // Small recursive-descent parser: + - * / % and parentheses, no eval().
    function calc(src) {
        var s = src.replace(/,/g, ".").replace(/\s+/g, ""); var i = 0;
        function num() {
            if (s[i] === "(") { i++; var v = expr(); if (s[i] !== ")") throw "paren"; i++; return v; }
            if (s[i] === "-") { i++; return -num(); }
            var m = /^[0-9]*\.?[0-9]+/.exec(s.slice(i)); if (!m) throw "num"; i += m[0].length; return parseFloat(m[0]);
        }
        function term() { var v = num(); while (s[i] === "*" || s[i] === "/" || s[i] === "%") { var o = s[i++]; var r = num(); v = o === "*" ? v * r : o === "/" ? v / r : v % r; } return v; }
        function expr() { var v = term(); while (s[i] === "+" || s[i] === "-") { var o = s[i++]; var r = term(); v = o === "+" ? v + r : v - r; } return v; }
        var res = expr(); if (i !== s.length) throw "trailing"; return res;
    }
    PlasmaComponents3.TextField {
        id: input
        Layout.fillWidth: true
        placeholderText: "12 * (3 + 4)"
        onAccepted: { try { result.text = String(Math.round(card.calc(text) * 1e10) / 1e10); } catch (e) { result.text = i18n("Error"); } }
    }
    PlasmaComponents3.Label {
        id: result
        Layout.alignment: Qt.AlignRight
        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 2.2
    }
    Item { Layout.fillHeight: true }
}
