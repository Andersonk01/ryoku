pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import "Singletons"
import Ryoku.Ui.Singletons
import shell.services as Svc

/**
 * One window inside a workspace card: a one-shot capture over its app icon, at
 * the window's real place on the desktop. On the focused card it answers the
 * pointer like a window in GNOME's overview: hover rings it and names it, the
 * round button closes it, a click focuses it, and a press-drag carries it to
 * another workspace or desktop. A press held still instead lifts its whole
 * workspace to rearrange the row. On a side card it only shows.
 */
Item {
    id: tile

    property real s: 1
    property var ov: null
    property int wsId: -1
    // the workspace card's place in the row, for lifting the whole workspace.
    property int idx: -1
    property var win: ({})
    property bool interactive: false
    property real radius: 0

    readonly property string addr: tile.win.addr || ""
    readonly property bool carried: !!tile.ov && tile.ov.dragging && tile.addr === tile.ov.dragAddr
    readonly property bool hot: tile.interactive && hover.hovered && !(tile.ov && tile.ov.dragging)

    opacity: tile.carried ? 0.25 : 1
    scale: tile.hot ? 1.025 : 1
    z: tile.hot ? 2 : 1
    Behavior on opacity { NumberAnimation { duration: Motion.highlight } }
    Behavior on scale { NumberAnimation { duration: Motion.fast; easing.type: Motion.easeStandard } }

    HoverHandler {
        id: hover
        enabled: tile.interactive
    }

    ClippingRectangle {
        id: face
        anchors.fill: parent
        radius: tile.radius
        color: shot.hasContent ? "transparent" : Theme.tileBg

        IconImage {
            anchors.centerIn: parent
            visible: !shot.hasContent
            implicitSize: Math.max(16 * tile.s, Math.min(56 * tile.s, Math.min(tile.width, tile.height) * 0.4))
            source: {
                var c = tile.win.cls || "";
                var e = c ? DesktopEntries.heuristicLookup(c) : null;
                var p = (e && e.icon) ? Svc.Icons.path(e.icon, true) : "";
                if (!p && c)
                    p = Svc.Icons.path(c, true);
                return p;
            }
        }

        // One capture per open, not live: the overview is a momentary picker and
        // per-frame window capture halves its frame rate. The capture outlives the
        // open, so the closing zoom grows the same picture back into the screen.
        ScreencopyView {
            id: shot
            anchors.fill: parent
            captureSource: tile.win.tl || null
            live: false
        }

        Connections {
            target: tile.ov
            // The first open captures on its own; a later one refreshes the
            // picture kept from the last.
            function onActiveChanged() {
                if (tile.ov.active && shot.hasContent)
                    shot.captureFrame();
            }
        }

        // A capture asked for while its window is still changing workspace (a
        // rearrangement) can come back empty; ask again a few times.
        Timer {
            id: recapture
            property int tries: 0
            interval: 300
            repeat: true
            running: false
            onTriggered: {
                if (shot.hasContent || !shot.captureSource || recapture.tries >= 3) {
                    recapture.stop();
                    return;
                }
                recapture.tries++;
                shot.captureFrame();
            }
        }
        Connections {
            target: shot
            function onCaptureSourceChanged() {
                recapture.tries = 0;
                if (shot.captureSource)
                    recapture.restart();
            }
        }
    }

    // the chrome ring a hovered window takes, standing a hairline off its edge.
    Rectangle {
        anchors.fill: parent
        anchors.margins: -Tokens.s1 * tile.s
        radius: tile.radius + Tokens.s1 * tile.s
        color: "transparent"
        border.width: 2 * tile.s
        border.color: Theme.ring
        opacity: tile.hot ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Motion.fast } }
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Tokens.s3 * tile.s
        width: Math.min(parent.width - Tokens.s5 * tile.s, label.implicitWidth + Tokens.s5 * tile.s)
        height: label.implicitHeight + Tokens.s2 * tile.s
        radius: height / 2
        color: Qt.alpha(Theme.shadow, 0.72)
        border.width: 1
        border.color: Theme.line
        visible: (tile.win.title || "").length > 0 && width > Tokens.s7 * tile.s
        opacity: tile.hot ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Motion.fast } }

        Text {
            id: label
            anchors.centerIn: parent
            width: Math.min(implicitWidth, parent.width - Tokens.s5 * tile.s)
            text: tile.win.title || ""
            elide: Text.ElideRight
            color: Theme.bright
            font.family: Theme.font
            font.pixelSize: Math.round(Theme.fSmall * tile.s)
        }
    }

    MouseArea {
        id: pointer
        anchors.fill: parent
        enabled: tile.interactive || pointer.carrying
        hoverEnabled: true
        preventStealing: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        property real downX: 0
        property real downY: 0
        property bool armed: false
        property bool carrying: false
        property int button: Qt.LeftButton

        // held still, the press lifts the whole workspace instead of this window.
        Timer {
            id: tileHold
            interval: Motion.hold
            onTriggered: {
                if (!pointer.armed || !tile.ov || tile.ov.dragging)
                    return;
                var p = pointer.mapToItem(tile.ov, pointer.downX, pointer.downY);
                pointer.carrying = tile.ov.beginArrange(tile.idx, p.x);
                if (pointer.carrying)
                    pointer.armed = false;
            }
        }

        // left arms a drag-or-focus; right never drags, it enters the workspace.
        onPressed: (m) => {
            pointer.button = m.button;
            pointer.armed = m.button === Qt.LeftButton;
            pointer.carrying = false;
            pointer.downX = m.x;
            pointer.downY = m.y;
            if (pointer.armed)
                tileHold.restart();
        }
        onPositionChanged: (m) => {
            if (pointer.carrying && tile.ov) {
                tile.ov.moveArrange(pointer.mapToItem(tile.ov, m.x, m.y).x);
                return;
            }
            if (!pointer.armed || !tile.ov)
                return;
            if (!tile.ov.dragging) {
                if (Math.abs(m.x - pointer.downX) + Math.abs(m.y - pointer.downY) < 7 * tile.s)
                    return;
                tileHold.stop();
                tile.ov.dragging = true;
                tile.ov.dragAddr = tile.addr;
                tile.ov.dragSrcWs = tile.wsId;
                tile.ov.dragTl = tile.win.tl || null;
            }
            var p = pointer.mapToItem(tile.ov, m.x, m.y);
            tile.ov.updateDrag(p.x, p.y);
        }
        onReleased: {
            tileHold.stop();
            if (pointer.carrying) {
                pointer.carrying = false;
                if (tile.ov)
                    tile.ov.dropArrange();
                return;
            }
            if (tile.ov && tile.ov.dragging) {
                tile.ov.commitDrop();
                tile.ov.endDrag();
            } else if (pointer.button === Qt.RightButton && tile.ov) {
                tile.ov.switchWs(tile.wsId);
            } else if (pointer.armed && tile.ov) {
                tile.ov.focusWindow(tile.addr);
            }
            pointer.armed = false;
        }
        onCanceled: {
            tileHold.stop();
            if (tile.ov) {
                if (pointer.carrying)
                    tile.ov.cancelArrange();
                tile.ov.endDrag();
            }
            pointer.carrying = false;
            pointer.armed = false;
        }
    }

    // close: a drawn cross on a dark disc that turns coral under the pointer.
    Rectangle {
        id: closeBtn
        readonly property color ink: closeArea.containsMouse ? Theme.inkOnPlate : Theme.bright
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: Tokens.s2 * tile.s
        width: Tokens.s5 * tile.s
        height: width
        radius: width / 2
        color: closeArea.containsMouse ? Theme.plate : Qt.alpha(Theme.shadow, 0.72)
        border.width: 1
        border.color: closeArea.containsMouse ? Theme.plate : Theme.lineStrong
        visible: tile.interactive
        opacity: tile.hot ? 1 : 0
        scale: tile.hot ? 1 : 0.6
        Behavior on opacity { NumberAnimation { duration: Motion.fast } }
        Behavior on scale { NumberAnimation { duration: Motion.fast; easing.type: Motion.easeExpo } }
        Behavior on color { ColorAnimation { duration: Motion.highlight } }

        Repeater {
            model: [45, -45]
            delegate: Rectangle {
                required property var modelData
                anchors.centerIn: parent
                width: closeBtn.width * 0.42
                height: Math.max(1.5, 1.5 * tile.s)
                radius: height / 2
                rotation: modelData
                antialiasing: true
                color: closeBtn.ink
            }
        }

        MouseArea {
            id: closeArea
            anchors.fill: parent
            enabled: tile.hot
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: if (tile.ov) tile.ov.closeWindow(tile.addr)
        }
    }
}
