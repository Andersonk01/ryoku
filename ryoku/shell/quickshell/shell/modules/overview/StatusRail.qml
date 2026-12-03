pragma ComponentBehavior: Bound

import QtQuick
import "Singletons"
import Ryoku.Ui.Singletons
import shell.services as Svc

/**
 * The machine at a glance along the bottom of the sea: battery, CPU, memory,
 * Wi-Fi and volume. CPU and memory are only sampled while the overview is open.
 */
Row {
    id: rail

    property real s: 1
    property bool live: false
    property color ink: Theme.ink
    property color inkSoft: Theme.inkSoft

    spacing: 28 * rail.s

    onLiveChanged: Svc.Sysinfo.setActive(rail, rail.live)
    Component.onDestruction: Svc.Sysinfo.setActive(rail, false)

    readonly property var sink: Svc.Audio.sink
    readonly property real volume: (rail.sink && rail.sink.audio) ? rail.sink.audio.volume : 0
    readonly property bool muted: !!(rail.sink && rail.sink.audio && rail.sink.audio.muted)

    StatItem {
        visible: Svc.Battery.present
        s: rail.s
        ink: rail.ink
        inkSoft: rail.inkSoft
        label: I18n.tr("BATTERY")
        value: Svc.Battery.pct + "%"
        note: Svc.Battery.charging ? I18n.tr("charging") : (Svc.Battery.hasTime ? Svc.Battery.timeStr : "")
        level: Svc.Battery.frac
    }
    StatItem {
        s: rail.s
        ink: rail.ink
        inkSoft: rail.inkSoft
        label: I18n.tr("CPU")
        value: Math.round(Svc.Sysinfo.cpu * 100) + "%"
        level: Svc.Sysinfo.cpu
    }
    StatItem {
        s: rail.s
        ink: rail.ink
        inkSoft: rail.inkSoft
        label: I18n.tr("MEMORY")
        value: Svc.Sysinfo.memUsedGiB.toFixed(1) + " / " + Svc.Sysinfo.memTotalGiB.toFixed(1) + " GB"
        level: Svc.Sysinfo.mem
    }
    StatItem {
        s: rail.s
        ink: rail.ink
        inkSoft: rail.inkSoft
        label: Svc.Network.kind === "ethernet" ? I18n.tr("ETHERNET") : I18n.tr("WI-FI")
        value: Svc.Network.kind === "ethernet" ? I18n.tr("Connected")
            : (Svc.Network.wifiConnectivity === "Connected" && Svc.Network.activeSsid.length > 0
                ? Svc.Network.activeSsid : Svc.Network.wifiConnectivity)
    }
    StatItem {
        s: rail.s
        ink: rail.ink
        inkSoft: rail.inkSoft
        label: I18n.tr("VOLUME")
        value: rail.muted ? I18n.tr("Muted") : Math.round(rail.volume * 100) + "%"
        level: rail.muted ? 0 : Math.min(1, rail.volume)
    }
}
