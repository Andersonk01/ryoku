pragma Singleton
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons

// The overview's sky keeps the time. Five keyframes through the day (night,
// dawn, noon, golden hour, dusk) are mixed by the current hour, and the sun walks
// a half circle from 06 to 18. Read by the sky, the sea and the clock.
Singleton {
    id: root

    property var now: new Date()
    Timer {
        interval: 20000
        repeat: true
        running: true
        onTriggered: root.now = new Date()
    }
    function refresh() { root.now = new Date(); }

    readonly property real hour: root.now.getHours() + root.now.getMinutes() / 60
    readonly property bool sunUp: root.hour >= 6 && root.hour <= 18
    // 0 at 06:00 on the left of the arc, 1 at 18:00 on the right.
    readonly property real sunT: Math.max(0, Math.min(1, (root.hour - 6) / 12))

    readonly property string time: {
        var d = root.now;
        var h = TimeFormat.is24h ? d.getHours() : (d.getHours() % 12 || 12);
        var hh = TimeFormat.is24h ? String(h).padStart(2, "0") : String(h);
        return hh + ":" + String(d.getMinutes()).padStart(2, "0");
    }
    readonly property string meridiem: TimeFormat.is24h ? "" : (root.now.getHours() < 12 ? "AM" : "PM")
    readonly property string date: Qt.formatDate(root.now, "dddd · MMMM d")

    // keyframes: hour, sky top, sky middle, sky at the horizon, sea top, sea bottom.
    readonly property var frames: [
        { h: 0,  top: "#0b1230", mid: "#18235a", hor: "#34407e", seaTop: "#1d5a6a", seaBot: "#0f3442" },
        { h: 5,  top: "#141c4a", mid: "#3a3f86", hor: "#8f7cc0", seaTop: "#2f7d8c", seaBot: "#1a4f60" },
        { h: 7,  top: "#3557c0", mid: "#9b8fd6", hor: "#f6c7a6", seaTop: "#5fc9c6", seaBot: "#3aa3ac" },
        { h: 12, top: "#2f53c4", mid: "#7f8fe0", hor: "#f6c7a6", seaTop: "#62d6cf", seaBot: "#43b8bd" },
        { h: 17, top: "#3045a6", mid: "#b48ac6", hor: "#f4a98a", seaTop: "#58c0c4", seaBot: "#3a9aa8" },
        { h: 19, top: "#1e2a6e", mid: "#7d5fa6", hor: "#f08c78", seaTop: "#3d93a6", seaBot: "#286a80" },
        { h: 21, top: "#0b1230", mid: "#18235a", hor: "#34407e", seaTop: "#1d5a6a", seaBot: "#0f3442" },
        { h: 24, top: "#0b1230", mid: "#18235a", hor: "#34407e", seaTop: "#1d5a6a", seaBot: "#0f3442" }
    ]

    function mixColor(a, b, t) {
        var ca = Qt.color(a), cb = Qt.color(b);
        return Qt.rgba(ca.r + (cb.r - ca.r) * t, ca.g + (cb.g - ca.g) * t, ca.b + (cb.b - ca.b) * t, 1);
    }
    function pick(key) {
        var f = root.frames, h = root.hour;
        for (var i = 0; i < f.length - 1; i++) {
            if (h >= f[i].h && h <= f[i + 1].h) {
                var t = (h - f[i].h) / Math.max(0.001, f[i + 1].h - f[i].h);
                return root.mixColor(f[i][key], f[i + 1][key], t);
            }
        }
        return Qt.color(f[0][key]);
    }

    readonly property color skyTop:     root.pick("top")
    readonly property color skyMid:     root.pick("mid")
    readonly property color skyHorizon: root.pick("hor")
    readonly property color seaTop:     root.pick("seaTop")
    readonly property color seaBottom:  root.pick("seaBot")
    // the deep end, under the bottom rail: dark enough for chrome ink at any hour.
    readonly property color seaDeep:    root.mixColor(root.seaBottom, "#0e1638", 0.55)
    // -1 with the sun low on the left (morning), 0 overhead, 1 low on the right.
    readonly property real sunSide: root.sunT * 2 - 1
    // the sea reads dark at night, so its ink turns to chrome.
    readonly property bool darkSea: root.hour < 6 || root.hour >= 19
}
