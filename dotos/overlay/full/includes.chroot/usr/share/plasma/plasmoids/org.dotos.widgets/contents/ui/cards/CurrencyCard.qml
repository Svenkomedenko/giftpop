import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: card
    property var board
    property string size
    readonly property var rates: board ? board.rates : null
    readonly property var codes: rates ? Object.keys(rates).sort() : []
    Component.onCompleted: if (board) board.refreshRates()

    PlasmaComponents3.TextField { id: amount; Layout.fillWidth: true; text: "100" }
    RowLayout {
        PlasmaComponents3.ComboBox {
            id: from; Layout.fillWidth: true; model: card.codes
            currentIndex: card.codes.indexOf(Plasmoid.configuration.currencyFrom)
            onActivated: Plasmoid.configuration.currencyFrom = currentText
        }
        PlasmaComponents3.Label { text: "→" }
        PlasmaComponents3.ComboBox {
            id: to; Layout.fillWidth: true; model: card.codes
            currentIndex: card.codes.indexOf(Plasmoid.configuration.currencyTo)
            onActivated: Plasmoid.configuration.currencyTo = currentText
        }
    }
    PlasmaComponents3.Label {
        Layout.alignment: Qt.AlignRight
        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.8
        text: {
            if (!card.rates || from.currentIndex < 0 || to.currentIndex < 0) { return ""; }
            var a = parseFloat(amount.text.replace(",", "."));
            return isNaN(a) ? "" : (a / card.rates[from.currentText] * card.rates[to.currentText]).toFixed(2) + " " + to.currentText;
        }
    }
    Item { Layout.fillHeight: true }
    PlasmaComponents3.Label {
        opacity: 0.55
        font: Kirigami.Theme.smallFont
        text: card.rates ? i18n("Reference rates: European Central Bank") : i18n("No connection — rates unavailable.")
    }
}
