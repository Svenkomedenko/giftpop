/* The widgets board: header with date, "+" gallery and settings, then
 * a scrollable 2-column flow of cards (small = half width, medium =
 * full width, large = full width and double height). */
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

Item {
    id: boardItem
    property var board
    property var widgets: []

    readonly property var gallery: [
        ["weather", i18n("Weather"), "medium"], ["clock", i18n("Clock & calendar"), "small"],
        ["todo", i18n("To-do"), "small"], ["note", i18n("Sticky note"), "small"],
        ["photos", i18n("Photos"), "small"], ["media", i18n("Media"), "medium"],
        ["sysmon", i18n("System monitor"), "small"], ["news", i18n("News"), "large"],
        ["links", i18n("Quick links"), "small"], ["worldclock", i18n("World clock"), "small"],
        ["timer", i18n("Timer & stopwatch"), "small"], ["calculator", i18n("Calculator"), "small"],
        ["battery", i18n("Battery"), "small"], ["currency", i18n("Currency converter"), "small"],
        ["puzzle", i18n("Daily puzzle"), "small"]
    ]

    function load() {
        try {
            widgets = JSON.parse(Plasmoid.configuration.widgetsJson);
        } catch (e) {
            widgets = [];
        }
    }
    function save(list) {
        Plasmoid.configuration.widgetsJson = JSON.stringify(list);
        widgets = list;
    }
    function resize(i, size) { var l = widgets.slice(); l[i].size = size; save(l); }
    function move(i, d) {
        var l = widgets.slice(); var j = i + d;
        if (j < 0 || j >= l.length) { return; }
        var t = l[i]; l[i] = l[j]; l[j] = t; save(l);
    }
    function removeAt(i) { var l = widgets.slice(); l.splice(i, 1); save(l); }
    function add(type, size) { var l = widgets.slice(); l.unshift({ type: type, size: size }); save(l); }

    Component.onCompleted: load()
    Keys.onEscapePressed: board.expanded = false

    ColumnLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.largeSpacing

        RowLayout {
            Layout.fillWidth: true
            Kirigami.Heading {
                Layout.fillWidth: true
                level: 2
                text: Qt.formatDate(new Date(), "dddd, d. MMMM")
            }
            PlasmaComponents3.ToolButton {
                icon.name: "list-add"
                text: i18n("Add widgets")
                display: QQC2.AbstractButton.IconOnly
                PlasmaComponents3.ToolTip.text: text
                PlasmaComponents3.ToolTip.visible: hovered
                onClicked: galleryMenu.popup()
                PlasmaComponents3.Menu {
                    id: galleryMenu
                    Repeater {
                        model: boardItem.gallery
                        delegate: PlasmaComponents3.MenuItem {
                            required property var modelData
                            text: modelData[1]
                            onTriggered: boardItem.add(modelData[0], modelData[2])
                        }
                    }
                }
            }
            PlasmaComponents3.ToolButton {
                icon.name: "configure"
                display: QQC2.AbstractButton.IconOnly
                text: i18n("Widgets settings")
                onClicked: Plasmoid.internalAction("configure").trigger()
            }
        }

        PlasmaComponents3.ScrollView {
            id: scroll
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: availableWidth

            Flow {
                id: flow
                width: scroll.availableWidth
                spacing: Kirigami.Units.largeSpacing
                readonly property real colW: (width - spacing) / 2

                Repeater {
                    model: boardItem.widgets
                    delegate: CardFrame {
                        required property var modelData
                        required property int index
                        spec: modelData
                        cardIndex: index
                        count: boardItem.widgets.length
                        board: boardItem.board
                        width: modelData.size === "small" ? flow.colW : flow.width
                        height: modelData.size === "large" ? Kirigami.Units.gridUnit * 26
                              : modelData.size === "medium" ? Kirigami.Units.gridUnit * 12
                              : Kirigami.Units.gridUnit * 11
                        onResizeRequested: (size) => boardItem.resize(index, size)
                        onMoveRequested: (d) => boardItem.move(index, d)
                        onRemoveRequested: boardItem.removeAt(index)
                    }
                }
            }
        }
    }
}
