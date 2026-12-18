/* Runs helper commands through Plasma5Support's "executable" engine.
 * Kept in its own file so the board still loads if the module is absent. */
import QtQuick
import org.kde.plasma.plasma5support as P5Support

P5Support.DataSource {
    id: ds
    engine: "executable"
    connectedSources: []
    property var callbacks: ({})

    function run(cmd, cb) {
        callbacks[cmd] = cb;
        connectSource(cmd);
    }

    onNewData: (source, data) => {
        var cb = callbacks[source];
        delete callbacks[source];
        disconnectSource(source);
        if (cb) {
            cb(data["stdout"] || "", data["exit code"]);
        }
    }
}
