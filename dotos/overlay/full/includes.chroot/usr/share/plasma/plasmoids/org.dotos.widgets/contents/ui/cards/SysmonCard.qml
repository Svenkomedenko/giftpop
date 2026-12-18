/* Uses Plasma's own system-monitor back-end (KSysGuard sensors). */
import QtQuick
import QtQuick.Layouts
import org.kde.ksysguard.sensors as Sensors
import org.kde.plasma.components as PlasmaComponents3

ColumnLayout {
    property var board
    property string size

    component Meter: RowLayout {
        property alias sensorId: s.sensorId
        property string name
        Layout.fillWidth: true
        Sensors.Sensor { id: s; updateRateLimit: 2000 }
        PlasmaComponents3.Label { text: name; Layout.preferredWidth: 40 }
        PlasmaComponents3.ProgressBar { Layout.fillWidth: true; from: 0; to: 100; value: s.value || 0 }
        PlasmaComponents3.Label { text: Math.round(s.value || 0) + "%"; Layout.preferredWidth: 36; horizontalAlignment: Text.AlignRight }
    }

    Meter { name: "CPU"; sensorId: "cpu/all/usage" }
    Meter { name: "RAM"; sensorId: "memory/physical/usedPercent" }
    Meter { name: i18n("Disk"); sensorId: "disk/all/usedPercent" }
    RowLayout {
        Sensors.Sensor { id: down; sensorId: "network/all/download"; updateRateLimit: 2000 }
        Sensors.Sensor { id: up; sensorId: "network/all/upload"; updateRateLimit: 2000 }
        PlasmaComponents3.Label { opacity: 0.7; text: "↓ " + down.formattedValue + "   ↑ " + up.formattedValue }
    }
    Item { Layout.fillHeight: true }
}
