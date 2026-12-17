import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents3

ColumnLayout {
    id: card
    property var board
    property string size
    property var items: []
    function load() { try { items = JSON.parse(Plasmoid.configuration.todoJson); } catch (e) { items = []; } }
    function save(l) { Plasmoid.configuration.todoJson = JSON.stringify(l); items = l; }
    Component.onCompleted: load()

    PlasmaComponents3.TextField {
        Layout.fillWidth: true
        placeholderText: i18n("Add a task and press Enter")
        onAccepted: {
            if (text.trim().length > 0) {
                var l = card.items.slice(); l.push({ text: text.trim(), done: false }); card.save(l); text = "";
            }
        }
    }
    PlasmaComponents3.ScrollView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        ListView {
            model: card.items
            delegate: PlasmaComponents3.CheckBox {
                required property var modelData
                required property int index
                width: ListView.view.width
                text: modelData.text
                checked: modelData.done
                onToggled: { var l = card.items.slice(); l[index].done = checked; card.save(l); }
            }
        }
    }
    PlasmaComponents3.Button {
        text: i18n("Clear completed")
        onClicked: card.save(card.items.filter(function (i) { return !i.done; }))
    }
}
