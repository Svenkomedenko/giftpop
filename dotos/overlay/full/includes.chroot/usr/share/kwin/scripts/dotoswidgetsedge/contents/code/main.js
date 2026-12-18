/*
 * dotos: open the widgets board when the pointer (or a touch swipe)
 * hits the left screen edge. The board plasmoid stores its applet id
 * in kwinrc [Script-dotoswidgetsedge] AppletId at startup; we then
 * invoke its global shortcut ("activate widget <id>") via kglobalaccel.
 */
function openBoard() {
    var id = readConfig("AppletId", 0);
    if (!id) {
        return;
    }
    callDBus("org.kde.kglobalaccel", "/component/plasmashell",
             "org.kde.kglobalaccel.Component", "invokeShortcut",
             "activate widget " + id);
}

registerScreenEdge(KWin.ElectricLeft, openBoard);
try {
    registerTouchScreenEdge(KWin.ElectricLeft, openBoard);
} catch (e) {
    // touch edges are optional
}
