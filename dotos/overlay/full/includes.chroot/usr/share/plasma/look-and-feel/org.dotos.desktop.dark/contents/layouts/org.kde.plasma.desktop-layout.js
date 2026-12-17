/*
 * dotos default desktop layout for Plasma 6.
 * Bottom taskbar (not floating), weather/widgets button on the left,
 * Start button + pinned/running apps centred between two flexible
 * spacers, system tray, clock and "show desktop" on the right.
 * The desktop itself stays empty except for the wallpaper.
 */
function setOptional(obj, prop, value) {
    try { obj[prop] = value; } catch (e) { /* older Plasma: ignore */ }
}

var panel = new Panel;
panel.location = "bottom";
panel.height = 2 * Math.floor(gridUnit * 2.4 / 2);
panel.hiding = "none";
setOptional(panel, "floating", false);
setOptional(panel, "lengthMode", "fill");

// Widgets board (weather button). Win+W toggles it.
var board = panel.addWidget("org.dotos.widgets");
board.currentConfigGroup = ["Shortcuts"];
board.writeConfig("global", "Meta+W");

panel.addWidget("org.kde.plasma.panelspacer");

// Start menu
var kickoff = panel.addWidget("org.kde.plasma.kickoff");
kickoff.currentConfigGroup = ["Shortcuts"];
kickoff.writeConfig("global", "Alt+F1");
kickoff.currentConfigGroup = ["General"];
kickoff.writeConfig("icon", "dotos-start");
kickoff.writeConfig("favoritesPortedToKAstats", false);
kickoff.writeConfig("favorites", [
    "org.kde.kwrite.desktop",
    "org.kde.kcalc.desktop",
    "org.kde.kolourpaint.desktop",
    "org.kde.gwenview.desktop",
    "org.kde.spectacle.desktop",
    "libreoffice-writer.desktop",
    "libreoffice-calc.desktop",
    "libreoffice-impress.desktop",
    "thunderbird.desktop",
    "org.kde.merkuro.calendar.desktop",
    "org.kde.kclock.desktop",
    "vlc.desktop",
    "org.kde.elisa.desktop",
    "org.kde.plasma-systemmonitor.desktop",
    "org.kde.kpat.desktop"
]);
kickoff.writeConfig("favoritesDisplay", 0);       // grid
kickoff.writeConfig("applicationsDisplay", 1);    // list
kickoff.writeConfig("showActionButtonCaptions", false);
kickoff.writeConfig("alphaSort", true);

// Pinned apps + running windows (icons only)
var tasks = panel.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", [
    "applications:org.kde.dolphin.desktop",
    "preferred://browser",
    "applications:org.kde.discover.desktop",
    "applications:systemsettings.desktop"
]);
tasks.writeConfig("maxStripes", 1);
tasks.writeConfig("indicateAudioStreams", true);
tasks.writeConfig("groupingStrategy", 1);

panel.addWidget("org.kde.plasma.panelspacer");

panel.addWidget("org.kde.plasma.systemtray");
var clock = panel.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", true);
clock.writeConfig("dateDisplayFormat", "BelowTime");
clock.writeConfig("dateFormat", "shortDate");
clock.writeConfig("use24hFormat", 2);
panel.addWidget("org.kde.plasma.showdesktop");

// Wallpaper on every desktop (light/dark variants live in the package)
var all = desktops();
for (var i = 0; i < all.length; ++i) {
    var d = all[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file:///usr/share/wallpapers/dotos-bloom/");
}
