import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents3
import "../../code/net.js" as Net

GridLayout {
    property var board
    property string size
    columns: size === "small" ? 1 : 2
    Repeater {
        model: Net.parsePairs(Plasmoid.configuration.links)
        delegate: PlasmaComponents3.Button {
            required property var modelData
            Layout.fillWidth: true
            text: modelData.name
            icon.name: "internet-web-browser"
            onClicked: Qt.openUrlExternally(modelData.url)
        }
    }
}
