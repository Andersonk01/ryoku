pragma ComponentBehavior: Bound

import QtQuick
import "Singletons"

/**
 * The desktops as small pills in the overview's corner. A desktop is a block of
 * workspace ids (the window manager has no native group), so desktop d owns ids
 * [d*10+1 .. d*10+10]. The viewed desktop is filled in the accent, the one on
 * screen carries a ring; the trailing "+" opens a fresh desktop. A window dragged
 * onto a pill moves to that desktop: deskAt() resolves the pill under a point.
 */
Row {
    id: strip

    property real s: 1
    property var ov: null

    spacing: 8 * strip.s

    function deskAt(item, px, py) {
        for (var i = 0; i < pills.count; i++) {
            var pill = pills.itemAt(i);
            if (!pill)
                continue;
            var p = pill.mapFromItem(item, px, py);
            if (p.x >= 0 && p.y >= 0 && p.x <= pill.width && p.y <= pill.height)
                return pill.deskIdx;
        }
        return strip.ov ? strip.ov.noWs : -999;
    }

    Repeater {
        id: pills
        model: strip.ov ? strip.ov.deskList : []
        delegate: Rectangle {
            id: pill
            required property var modelData
            readonly property int deskIdx: pill.modelData
            readonly property bool isNew: !!strip.ov && strip.ov.deskDots(pill.deskIdx).length === 0
            readonly property bool viewed: !!strip.ov && strip.ov.viewedDesktop === pill.deskIdx
            readonly property bool onScreen: !!strip.ov && strip.ov.activeDesktop === pill.deskIdx
            readonly property bool hot: !!strip.ov && strip.ov.dragging && strip.ov.dragTargetDesk === pill.deskIdx

            width: Math.max(height, label.implicitWidth + 22 * strip.s)
            height: 30 * strip.s
            radius: height / 2
            color: (pill.viewed || pill.hot) ? Theme.brand
                : area.containsMouse ? Qt.alpha(Theme.bright, 0.16)
                : Qt.alpha(Theme.shadow, 0.35)
            border.width: (pill.onScreen && !pill.viewed) ? 2 * strip.s : 1
            border.color: (pill.onScreen && !pill.viewed) ? Theme.brand : Theme.hair
            Behavior on color { ColorAnimation { duration: Motion.highlight } }

            Text {
                id: label
                anchors.centerIn: parent
                text: pill.isNew ? "+" : String(pill.deskIdx + 1)
                color: Theme.bright
                font.family: Theme.font
                font.pixelSize: 13 * strip.s
                font.weight: Font.DemiBold
            }

            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (!strip.ov)
                        return;
                    if (pill.isNew)
                        strip.ov.createDesktop();
                    else
                        strip.ov.switchToDesktop(pill.deskIdx);
                }
            }
        }
    }
}
