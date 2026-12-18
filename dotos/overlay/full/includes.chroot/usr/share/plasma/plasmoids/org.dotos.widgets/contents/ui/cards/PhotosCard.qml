import QtQuick
import QtQuick.Layouts
import QtCore
import Qt.labs.folderlistmodel
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

Item {
    id: card
    property var board
    property string size
    property int idx: 0
    readonly property url folderUrl: Plasmoid.configuration.photoFolder.length > 0
        ? "file://" + Plasmoid.configuration.photoFolder
        : StandardPaths.writableLocation(StandardPaths.PicturesLocation)

    FolderListModel {
        id: photos
        folder: card.folderUrl
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.gif", "*.bmp", "*.JPG", "*.JPEG", "*.PNG"]
        showDirs: false
    }
    Timer { interval: 20000; running: card.visible && photos.count > 1; repeat: true; onTriggered: card.idx = (card.idx + 1) % photos.count }

    Image {
        anchors.fill: parent
        visible: photos.count > 0
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize.width: width * 2
        source: photos.count > 0 ? photos.get(card.idx % photos.count, "fileUrl") : ""
        MouseArea { anchors.fill: parent; onClicked: Qt.openUrlExternally(parent.source) }
    }
    ColumnLayout {
        anchors.centerIn: parent
        visible: photos.count === 0
        Kirigami.Icon { Layout.alignment: Qt.AlignHCenter; source: "image-x-generic"; Layout.preferredWidth: 48; Layout.preferredHeight: 48 }
        PlasmaComponents3.Label { text: i18n("Add photos to your Pictures folder"); opacity: 0.7 }
    }
}
