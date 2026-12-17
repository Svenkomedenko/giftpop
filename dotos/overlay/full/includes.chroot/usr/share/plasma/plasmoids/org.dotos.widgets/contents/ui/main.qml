/*
 * dotos widgets board for Plasma 6.
 * Compact: weather button (icon + temperature) at the left end of the
 * taskbar. Full: the widgets board (2-column grid of rounded cards).
 * Opens with Win+W (applet global shortcut), a click, or the left
 * screen edge (KWin script "dotoswidgetsedge"). Esc / click outside
 * close it. Network data is refreshed at most every 30 minutes and
 * nothing is fetched during login (first fetch after 20 s).
 */
import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami
import "../code/net.js" as Net

PlasmoidItem {
    id: root

    property var weather: Net.cached(Plasmoid.configuration.weatherCache)
    property bool weatherOffline: false
    property var newsItems: (Net.cached(Plasmoid.configuration.newsCache) || {items: []}).items
    property bool newsOffline: false
    property var rates: (Net.cached(Plasmoid.configuration.ratesCache) || {rates: null}).rates
    property bool ratesOffline: false
    readonly property bool enabledBoard: Plasmoid.configuration.boardEnabled
    readonly property var exec: execLoader.item   // may be null if Plasma5Support is missing

    preferredRepresentation: compactRepresentation
    hideOnWindowDeactivate: true
    toolTipMainText: i18n("Widgets")
    toolTipSubText: weather && weather.data && weather.data.current
        ? weather.location + ": " + Net.wmo(weather.data.current.weather_code)[1] + ", "
          + Math.round(weather.data.current.temperature_2m) + "°"
        : i18n("Weather, calendar, news and more (Win+W)")

    onExpandedChanged: {
        if (expanded && !enabledBoard) {
            expanded = false;
            Plasmoid.internalAction("configure").trigger();
        } else if (expanded) {
            refreshWeather(false);
            refreshNews(false);
        }
    }

    // ---------------------------------------------------------- data
    function refreshWeather(force) {
        var c = Net.fresh(Plasmoid.configuration.weatherCache);
        if (!force && c && c.location === Plasmoid.configuration.locationName) {
            return;
        }
        Net.get(Net.weatherUrl(Plasmoid.configuration.latitude, Plasmoid.configuration.longitude,
                               Plasmoid.configuration.fahrenheit), function (err, text) {
            if (err) {
                weatherOffline = true;
                return;
            }
            try {
                var w = { time: Date.now(), location: Plasmoid.configuration.locationName, data: JSON.parse(text) };
                Plasmoid.configuration.weatherCache = JSON.stringify(w);
                weather = w;
                weatherOffline = false;
            } catch (e) {
                weatherOffline = true;
            }
        });
    }

    function refreshNews(force) {
        if (!force && Net.fresh(Plasmoid.configuration.newsCache)) {
            return;
        }
        var feeds = Net.parsePairs(Plasmoid.configuration.feeds);
        var collected = [];
        var pending = feeds.length;
        if (pending === 0) {
            newsItems = [];
            return;
        }
        feeds.forEach(function (f) {
            Net.get(f.url, function (err, xml) {
                if (!err) {
                    collected = collected.concat(Net.parseFeed(xml, f.name, 6));
                }
                if (--pending === 0) {
                    if (collected.length > 0) {
                        newsItems = collected;
                        newsOffline = false;
                        Plasmoid.configuration.newsCache = JSON.stringify({ time: Date.now(), items: collected });
                    } else {
                        newsOffline = true;
                    }
                }
            });
        });
    }

    function refreshRates() {
        if (Net.fresh(Plasmoid.configuration.ratesCache)) {
            return;
        }
        Net.get("https://www.ecb.europa.eu/stats/eurofxref/eurofxref-daily.xml", function (err, xml) {
            if (err) {
                ratesOffline = true;
                return;
            }
            rates = Net.parseEcb(xml);
            ratesOffline = false;
            Plasmoid.configuration.ratesCache = JSON.stringify({ time: Date.now(), rates: rates });
        });
    }

    function run(cmd, cb) {
        if (exec) {
            exec.run(cmd, cb);
        } else if (cb) {
            cb("", 1);
        }
    }

    Loader {
        id: execLoader
        source: "Exec.qml"
    }

    // First fetch 20 s after login, then every 30 minutes.
    Timer {
        interval: 20000
        running: true
        onTriggered: {
            refreshWeather(false);
            root.run("/usr/bin/dotos-widgets kwin-edge-sync " + Plasmoid.id, null);
        }
    }
    Timer {
        interval: Net.REFRESH_MS
        running: true
        repeat: true
        onTriggered: refreshWeather(true)
    }

    Connections {
        target: Plasmoid.configuration
        function onLocationNameChanged() { refreshWeather(true); }
        function onFahrenheitChanged() { refreshWeather(true); }
        function onFeedsChanged() { refreshNews(true); }
    }

    // ---------------------------------------------------------- compact
    compactRepresentation: MouseArea {
        id: compact
        Layout.minimumWidth: row.implicitWidth + Kirigami.Units.smallSpacing * 2
        Layout.preferredWidth: Layout.minimumWidth
        hoverEnabled: true
        onClicked: root.expanded = !root.expanded

        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: 6
            color: Kirigami.Theme.highlightColor
            opacity: compact.containsMouse || root.expanded ? 0.18 : 0
        }
        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: Kirigami.Units.smallSpacing
            Kirigami.Icon {
                Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                Layout.preferredHeight: Layout.preferredWidth
                source: !root.enabledBoard ? "dotos-widgets"
                       : (root.weather && root.weather.data && root.weather.data.current
                          ? Net.wmo(root.weather.data.current.weather_code)[0] : "weather-few-clouds")
            }
            PlasmaComponents3.Label {
                visible: root.enabledBoard
                text: root.weather && root.weather.data && root.weather.data.current
                      ? Math.round(root.weather.data.current.temperature_2m) + "°" : ""
            }
        }
    }

    // ---------------------------------------------------------- board
    fullRepresentation: Board {
        Layout.preferredWidth: Kirigami.Units.gridUnit * 30
        Layout.preferredHeight: Math.round(Screen.desktopAvailableHeight * 0.85)
        Layout.minimumWidth: Kirigami.Units.gridUnit * 24
        Layout.minimumHeight: Kirigami.Units.gridUnit * 24
        board: root
    }
}
