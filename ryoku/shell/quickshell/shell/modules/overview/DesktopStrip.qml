pragma ComponentBehavior: Bound

import QtQuick
import "Singletons"
import Ryoku.Ui.Singletons

/**
 * The desktops as small pills in the overview's corner. A desktop is a block of
 * workspace ids (the window manager has no native group), so desktop d owns ids
 * [d*10+1 .. d*10+10]. The viewed desktop is the bone plate, the one on screen
 * carries a bone ring; the trailing "+" opens a fresh desktop. A window dragged
 * onto a pill moves to that desktop: deskAt() resolves the pill under a point.
 */
Row {
    id: strip

    property real s: 1
    property var ov: null

    spacing: Tokens.s2 * strip.s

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

            readonly property color ink: (pill.viewed || pill.hot) ? Theme.inkOnPlate : Theme.bright

            width: Math.max(height, label.implicitWidth + Tokens.s5 * strip.s)
            height: Tokens.s6 * strip.s
            radius: height / 2
            color: (pill.viewed || pill.hot) ? Theme.plate
                : area.containsMouse ? Qt.alpha(Theme.bright, 0.14)
                : Qt.alpha(Theme.shadow, 0.4)
            border.width: (pill.onScreen && !pill.viewed) ? 2 * strip.s : 1
            border.color: (pill.viewed || pill.hot) ? Theme.plate
                : pill.onScreen ? Theme.ring
                : Theme.line
            Behavior on color { ColorAnimation { duration: Motion.highlight } }

            Text {
                id: label
                anchors.centerIn: parent
                visible: !pill.isNew
                text: String(pill.deskIdx + 1)
                color: pill.ink
                font.family: Theme.font
                font.pixelSize: Tokens.fBody * strip.s
                font.weight: Font.DemiBold
            }

            Rectangle { anchors.centerIn: parent; visible: pill.isNew; width: Tokens.s3 * strip.s; height: 2 * strip.s; radius: height / 2; color: pill.ink }
            Rectangle { anchors.centerIn: parent; visible: pill.isNew; width: 2 * strip.s; height: Tokens.s3 * strip.s; radius: width / 2; color: pill.ink }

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
