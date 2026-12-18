/* A rounded card with a title and a "…" menu (resize, reorder, remove).
 * The card body is loaded from cards/<Type>Card.qml; if a card cannot be
 * loaded (missing QML module) a friendly placeholder is shown. */
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

Rectangle {
    id: frame
    property var spec
    property int cardIndex
    property int count
    property var board
    signal resizeRequested(string size)
    signal moveRequested(int delta)
    signal removeRequested()

    readonly property var titles: ({
        weather: i18n("Weather"), clock: i18n("Clock & calendar"), todo: i18n("To-do"),
        note: i18n("Sticky note"), photos: i18n("Photos"), media: i18n("Media"),
        sysmon: i18n("System monitor"), news: i18n("News"), links: i18n("Quick links"),
        worldclock: i18n("World clock"), timer: i18n("Timer & stopwatch"), calculator: i18n("Calculator"),
        battery: i18n("Battery"), currency: i18n("Currency converter"), puzzle: i18n("Daily puzzle")
    })
    readonly property var files: ({
        weather: "WeatherCard", clock: "ClockCard", todo: "TodoCard", note: "NoteCard", photos: "PhotosCard",
        media: "MediaCard", sysmon: "SysmonCard", news: "NewsCard", links: "LinksCard",
        worldclock: "WorldClockCard", timer: "TimerCard", calculator: "CalculatorCard",
        battery: "BatteryCard", currency: "CurrencyCard", puzzle: "PuzzleCard"
    })

    radius: Kirigami.Units.cornerRadius * 2
    color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.06)
    border.color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.10)
    clip: true

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.smallSpacing

        RowLayout {
            Layout.fillWidth: true
            PlasmaComponents3.Label {
                Layout.fillWidth: true
                text: frame.titles[frame.spec.type] || frame.spec.type
                font.weight: Font.DemiBold
                opacity: 0.75
                elide: Text.ElideRight
            }
            PlasmaComponents3.ToolButton {
                icon.name: "overflow-menu"
                display: QQC2.AbstractButton.IconOnly
                text: i18n("Widget options")
                onClicked: cardMenu.popup()
                PlasmaComponents3.Menu {
                    id: cardMenu
                    PlasmaComponents3.MenuItem { text: i18n("Small"); checkable: true; checked: frame.spec.size === "small"; onTriggered: frame.resizeRequested("small") }
                    PlasmaComponents3.MenuItem { text: i18n("Medium"); checkable: true; checked: frame.spec.size === "medium"; onTriggered: frame.resizeRequested("medium") }
                    PlasmaComponents3.MenuItem { text: i18n("Large"); checkable: true; checked: frame.spec.size === "large"; onTriggered: frame.resizeRequested("large") }
                    PlasmaComponents3.MenuSeparator {}
                    PlasmaComponents3.MenuItem { text: i18n("Move up"); enabled: frame.cardIndex > 0; onTriggered: frame.moveRequested(-1) }
                    PlasmaComponents3.MenuItem { text: i18n("Move down"); enabled: frame.cardIndex < frame.count - 1; onTriggered: frame.moveRequested(1) }
                    PlasmaComponents3.MenuSeparator {}
                    PlasmaComponents3.MenuItem { text: i18n("Remove widget"); icon.name: "edit-delete"; onTriggered: frame.removeRequested() }
                }
            }
        }

        Loader {
            id: body
            Layout.fillWidth: true
            Layout.fillHeight: true
            source: "cards/" + (frame.files[frame.spec.type] || "MissingCard") + ".qml"
            onLoaded: {
                item.board = frame.board;
                item.size = Qt.binding(function () { return frame.spec.size; });
            }
        }
        PlasmaComponents3.Label {
            visible: body.status === Loader.Error
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            opacity: 0.7
            text: i18n("This widget is not available on this system.")
        }
    }
}
