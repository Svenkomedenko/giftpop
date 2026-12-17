import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

ColumnLayout {
    property var board
    property string size
    PlasmaComponents3.ScrollView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        PlasmaComponents3.TextArea {
            wrapMode: TextEdit.Wrap
            placeholderText: i18n("Write a note…")
            text: Plasmoid.configuration.noteText
            onTextChanged: saveTimer.restart()
            Timer { id: saveTimer; interval: 800; onTriggered: Plasmoid.configuration.noteText = parent.text }
        }
    }
    PlasmaComponents3.Label {
        Layout.fillWidth: true
        opacity: 0.55
        font: Kirigami.Theme.smallFont
        wrapMode: Text.WordWrap
        text: i18n("Saved with your widgets. For more notes use Sticky Notes.")
    }
}
