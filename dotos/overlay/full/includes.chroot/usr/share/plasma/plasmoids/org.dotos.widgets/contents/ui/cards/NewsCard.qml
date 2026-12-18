import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

ColumnLayout {
    property var board
    property string size
    readonly property var items: board ? board.newsItems : []

    PlasmaComponents3.Label {
        visible: items.length === 0
        Layout.fillWidth: true
        wrapMode: Text.WordWrap
        opacity: 0.7
        text: i18n("No connection — headlines will appear when you are online.")
    }
    PlasmaComponents3.ScrollView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        ListView {
            spacing: Kirigami.Units.smallSpacing
            model: items.slice(0, size === "large" ? 12 : 4)
            delegate: MouseArea {
                required property var modelData
                width: ListView.view.width
                height: col.implicitHeight
                cursorShape: Qt.PointingHandCursor
                onClicked: if (modelData.link) Qt.openUrlExternally(modelData.link)
                ColumnLayout {
                    id: col
                    width: parent.width
                    spacing: 0
                    PlasmaComponents3.Label { text: modelData.source; color: Kirigami.Theme.highlightColor; font: Kirigami.Theme.smallFont }
                    PlasmaComponents3.Label { Layout.fillWidth: true; wrapMode: Text.WordWrap; text: modelData.title }
                }
            }
        }
    }
    PlasmaComponents3.Label {
        visible: board && board.newsOffline && items.length > 0
        opacity: 0.55
        font: Kirigami.Theme.smallFont
        text: i18n("No connection — showing saved headlines")
    }
}
