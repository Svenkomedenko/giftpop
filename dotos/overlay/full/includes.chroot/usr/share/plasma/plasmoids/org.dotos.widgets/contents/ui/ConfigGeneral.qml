/* Settings page of the dotos widgets board (right-click > Configure). */
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import "../code/net.js" as Net

KCM.SimpleKCM {
    id: page
    property alias cfg_boardEnabled: enabledBox.checked
    property string cfg_locationName
    property real cfg_latitude
    property real cfg_longitude
    property bool cfg_locationConfirmed
    property alias cfg_fahrenheit: fahrenheitBox.checked
    property alias cfg_feeds: feedsArea.text
    property alias cfg_links: linksArea.text
    property alias cfg_worldClocks: zonesField.text
    property alias cfg_photoFolder: photoField.text
    property var results: []
    property string status: ""

    function search() {
        status = i18n("Searching…");
        Net.get(Net.geocodeUrl(searchField.text), function (err, text) {
            if (err) { page.status = i18n("No connection."); page.results = []; return; }
            try {
                var r = JSON.parse(text).results || [];
                page.results = r.map(function (x) {
                    return { name: [x.name, x.admin1, x.country].filter(function (v) { return v; }).join(", "),
                             lat: x.latitude, lon: x.longitude };
                });
                page.status = page.results.length ? "" : i18n("No results.");
            } catch (e) { page.status = i18n("No results."); }
        });
    }

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: enabledBox
            Kirigami.FormData.label: i18n("Widgets board:")
            text: i18n("Enabled (Win+W, weather button, left screen edge)")
        }
        QQC2.Label {
            Kirigami.FormData.label: i18n("Weather location:")
            text: page.cfg_locationName + (page.cfg_locationConfirmed ? "" : i18n(" (default)"))
        }
        RowLayout {
            QQC2.TextField { id: searchField; placeholderText: i18n("City, e.g. Split"); onAccepted: page.search() }
            QQC2.Button { text: i18n("Search"); onClicked: page.search() }
        }
        QQC2.Label { visible: page.status.length > 0; text: page.status; opacity: 0.7 }
        Repeater {
            model: page.results
            delegate: QQC2.Button {
                required property var modelData
                text: modelData.name
                onClicked: {
                    page.cfg_locationName = modelData.name;
                    page.cfg_latitude = modelData.lat;
                    page.cfg_longitude = modelData.lon;
                    page.cfg_locationConfirmed = true;
                    page.results = [];
                }
            }
        }
        QQC2.CheckBox { id: fahrenheitBox; text: i18n("Use °F instead of °C") }
        QQC2.TextArea {
            id: feedsArea
            Kirigami.FormData.label: i18n("News feeds (Name | URL):")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 26
            Layout.preferredHeight: Kirigami.Units.gridUnit * 5
            wrapMode: TextEdit.NoWrap
        }
        QQC2.TextArea {
            id: linksArea
            Kirigami.FormData.label: i18n("Quick links (Name | URL):")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 26
            Layout.preferredHeight: Kirigami.Units.gridUnit * 5
            wrapMode: TextEdit.NoWrap
        }
        QQC2.TextField {
            id: zonesField
            Kirigami.FormData.label: i18n("World clock zones:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 26
            placeholderText: "Europe/London America/New_York"
        }
        QQC2.TextField {
            id: photoField
            Kirigami.FormData.label: i18n("Photo folder:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 26
            placeholderText: i18n("Empty = Pictures folder")
        }
        QQC2.Label {
            Layout.preferredWidth: Kirigami.Units.gridUnit * 26
            wrapMode: Text.WordWrap
            opacity: 0.7
            text: i18n("Weather and location search: Open-Meteo.com (CC BY 4.0). Currency: European Central Bank reference rates. Network data is refreshed at most every 30 minutes.")
        }
    }
}
