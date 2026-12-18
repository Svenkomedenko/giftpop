import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami
import "../../code/net.js" as Net

ColumnLayout {
    property var board
    property string size
    readonly property var w: board && board.weather && board.weather.location === Plasmoid.configuration.locationName ? board.weather : null
    readonly property var cur: w && w.data ? w.data.current : null
    readonly property var daily: w && w.data ? w.data.daily : null
    spacing: Kirigami.Units.smallSpacing

    RowLayout {
        visible: !Plasmoid.configuration.locationConfirmed
        Layout.fillWidth: true
        PlasmaComponents3.Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            text: i18n("Location: %1 (default)", Plasmoid.configuration.locationName)
        }
        PlasmaComponents3.Button {
            text: i18n("Change")
            onClicked: Plasmoid.internalAction("configure").trigger()
        }
    }
    RowLayout {
        spacing: Kirigami.Units.largeSpacing
        Kirigami.Icon {
            Layout.preferredWidth: Kirigami.Units.iconSizes.large
            Layout.preferredHeight: Kirigami.Units.iconSizes.large
            source: cur ? Net.wmo(cur.weather_code)[0] : "weather-none-available"
        }
        PlasmaComponents3.Label {
            text: cur ? Math.round(cur.temperature_2m) + "°" : "--°"
            font.pointSize: Kirigami.Theme.defaultFont.pointSize * 2.6
            font.weight: Font.Light
        }
        ColumnLayout {
            Layout.fillWidth: true
            PlasmaComponents3.Label {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                text: cur ? Net.wmo(cur.weather_code)[1] + " · " + cur.relative_humidity_2m + "% · "
                            + Math.round(cur.wind_speed_10m) + " km/h"
                          : i18n("No connection")
            }
            PlasmaComponents3.Label {
                Layout.fillWidth: true
                elide: Text.ElideRight
                opacity: 0.7
                text: cur ? Plasmoid.configuration.locationName : i18n("Weather will appear when you are online.")
            }
        }
    }
    RowLayout {
        visible: daily !== null && size !== "small"
        Layout.fillWidth: true
        Repeater {
            model: daily ? Math.min(5, daily.time.length - 1) : 0
            delegate: ColumnLayout {
                required property int index
                Layout.fillWidth: true
                PlasmaComponents3.Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: Qt.formatDate(new Date(daily.time[index + 1] + "T12:00:00"), "ddd")
                }
                Kirigami.Icon {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                    Layout.preferredHeight: Kirigami.Units.iconSizes.medium
                    source: Net.wmo(daily.weather_code[index + 1])[0]
                }
                PlasmaComponents3.Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: Math.round(daily.temperature_2m_max[index + 1]) + "° / " + Math.round(daily.temperature_2m_min[index + 1]) + "°"
                }
            }
        }
    }
    Item { Layout.fillHeight: true }
    PlasmaComponents3.Label {
        Layout.fillWidth: true
        elide: Text.ElideRight
        opacity: 0.55
        font: Kirigami.Theme.smallFont
        text: (board && board.weatherOffline && w ? i18n("No connection — last update %1", Qt.formatTime(new Date(w.time), "hh:mm")) + " · " : "")
              + i18n("Data: Open-Meteo.com (CC BY 4.0)")
    }
}
