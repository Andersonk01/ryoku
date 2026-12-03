pragma ComponentBehavior: Bound

import QtQuick
import "Singletons"
import Ryoku.Ui.Singletons

/**
 * The desktops, as small chrome pills in the sky's top right corner. A desktop is
 * a block of workspace ids (the window manager has no native group), so desktop d
 * owns ids [d*10+1 .. d*10+10]. The viewed desktop is a filled chrome pill, the
 * one on screen keeps a coral dot, the trailing "+" opens a fresh desktop. A
 * window dragged onto a pill moves to that desktop: deskAt() resolves the pill
 * under a point.
 */
Row {
    id: strip

    property real s: 1
    property var ov: null

    spacing: 10 * strip.s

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

    Text {
        anchors.verticalCenter: parent.verticalCenter
        rightPadding: 6 * strip.s
        text: I18n.tr("DESKTOP")
        color: Qt.alpha(Theme.chrome, 0.85)
        font.family: Theme.display
        font.pixelSize: Math.round(Theme.fMicro * strip.s)
        font.letterSpacing: Theme.trackMicro * strip.s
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
            readonly property bool filled: pill.viewed || pill.hot
            readonly property color ink: pill.filled ? Theme.navy : Theme.chrome

            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(height, label.implicitWidth + 24 * strip.s)
            height: 34 * strip.s
            radius: height / 2
            color: pill.filled ? Theme.chrome
                : area.containsMouse ? Qt.alpha(Theme.chrome, 0.18) : "transparent"
            border.width: Math.max(1, 1.5 * strip.s)
            border.color: Qt.alpha(Theme.chrome, pill.filled ? 1 : 0.75)
            Behavior on color { ColorAnimation { duration: Motion.highlight } }

            Text {
                id: label
                anchors.centerIn: parent
                visible: !pill.isNew
                text: String(pill.deskIdx + 1)
                color: pill.ink
                font.family: Theme.font
                font.pixelSize: Math.round(Theme.fBody * strip.s)
                font.weight: Font.Medium
            }

            Rectangle { anchors.centerIn: parent; visible: pill.isNew; width: 12 * strip.s; height: 1.5 * strip.s; radius: height / 2; color: pill.ink }
            Rectangle { anchors.centerIn: parent; visible: pill.isNew; width: 1.5 * strip.s; height: 12 * strip.s; radius: width / 2; color: pill.ink }

            Rectangle {
                visible: pill.onScreen && !pill.isNew
                width: 6 * strip.s
                height: width
                radius: width / 2
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.bottom
                anchors.topMargin: 5 * strip.s
                color: Theme.coral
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
