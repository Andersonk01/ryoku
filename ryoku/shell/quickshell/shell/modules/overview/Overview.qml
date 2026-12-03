pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import "Singletons"
import Ryoku.Ui.Singletons

/**
 * The overview body for one monitor, laid out like GNOME's:
 *
 *        (1)(2)(+)      [ 01 ][ 02 ][ 03 ][ + ]        the desktop pills and
 *                                                        the workspace strip
 *     ┌──┐  ╭───────────────────────────────╮  ┌──┐
 *     │01│  │   the selected workspace, its   │  │03│   a carousel: the centre
 *     │  │  │   windows at their real place   │  │  │   card is the subject,
 *     └──┘  ╰───────────────────────────────╯  └──┘   its neighbours peek in
 *
 * `reveal` runs 0..1 with the open zoom. At 0 the selected card is exactly the
 * screen; as it grows to 1 the card shrinks into the carousel, the backdrop and
 * the strip fade in and the neighbours slide in from the edges. Closing runs it
 * back, so the chosen workspace grows into the screen.
 *
 * The window manager has no native "desktop": a desktop is a block of workspace
 * ids (desktop d owns ids [d*perDesktop+1 .. d*perDesktop+perDesktop]). The
 * carousel and the strip hold the viewed desktop's occupied workspaces, the one
 * on screen, and a trailing "+" that opens the next free one.
 *
 * Motion model: scroll, Tab or the arrows move the SELECTION (the carousel
 * glides, nothing switches); Enter, a click on the centred card or a second click
 * on its thumbnail commits and closes. Drag a window onto a card, a thumbnail or
 * a desktop pill to move it.
 */
Item {
    id: root

    property real s: 1
    property string screenName: ""
    property bool active: false
    property bool dataReady: false
    property bool focusHere: false
    property real reveal: 0
    signal requestClose()

    // ---- monitor geometry (logical layout coordinates) ------------------------
    readonly property var mon: Wm.outputByName(root.screenName)
    readonly property real monScale: (root.mon && root.mon.scale > 0) ? root.mon.scale : 1
    readonly property real monLW: (root.mon && root.mon.width  > 0) ? root.mon.width  / root.monScale : 2560
    readonly property real monLH: (root.mon && root.mon.height > 0) ? root.mon.height / root.monScale : 1600
    // Window geometry is global layout coordinates, so the mini-map origin is the
    // output's own top-left, taken from its screen.
    readonly property var screen: {
        var list = Quickshell.screens;
        for (var i = 0; i < list.length; i++)
            if (list[i] && list[i].name === root.screenName)
                return list[i];
        return null;
    }
    readonly property real monX: root.screen ? root.screen.x : 0
    readonly property real monY: root.screen ? root.screen.y : 0
    readonly property real aspect: root.monLW > 0 ? root.monLH / root.monLW : 0.625
    // Active workspace shown on this output; the fixed model keys it numerically.
    readonly property int activeWsId: {
        var n = (root.mon && root.mon.activeWorkspace) ? Number(root.mon.activeWorkspace) : NaN;
        return isNaN(n) ? -1 : n;
    }

    // Windows of a workspace mapped into a card, as fractions of its width and
    // height. Positions normalise against the CONTENT BOUNDS -- the window bounding
    // box unioned with the monitor viewport. In a normal layout that is the
    // viewport, so a card is the plain mini-map of the screen; in the scrolling
    // layout the off-screen columns widen it and the whole tape shows, uniformly
    // scaled and letterboxed.
    function windowCards(wsId) {
        var out = { cards: [] };
        if (!root.mon)
            return out;
        var vx0 = root.monX, vy0 = root.monY;
        var cx0 = vx0, cy0 = vy0, cx1 = vx0 + root.monLW, cy1 = vy0 + root.monLH;
        var raw = [];
        var wins = Wm.windows;
        for (var i = 0; i < wins.length; i++) {
            var w = wins[i];
            if (!w || w.workspace !== String(wsId) || w.width <= 0 || w.height <= 0)
                continue;
            raw.push(w);
            cx0 = Math.min(cx0, w.x); cy0 = Math.min(cy0, w.y);
            cx1 = Math.max(cx1, w.x + w.width); cy1 = Math.max(cy1, w.y + w.height);
        }
        var cw = Math.max(1, cx1 - cx0), ch = Math.max(1, cy1 - cy0);
        var m = Math.min(1 / cw, root.aspect / ch);
        var ox = (1 - cw * m) / 2;
        var oy = (root.aspect - ch * m) / (2 * root.aspect);
        for (var j = 0; j < raw.length; j++) {
            var r = raw[j];
            out.cards.push({
                addr: r.id, tl: r.toplevel, cls: (r.appId || "").toLowerCase(), title: r.title || "",
                fx: ox + (r.x - cx0) * m, fy: oy + (r.y - cy0) * m / root.aspect,
                fw: r.width * m, fh: r.height * m / root.aspect
            });
        }
        return out;
    }

    // ---- desktops = blocks of workspace ids -----------------------------------
    readonly property int perDesktop: 10
    function deskOf(id) { return id > 0 ? Math.floor((id - 1) / root.perDesktop) : 0; }
    readonly property int activeDesktop: root.deskOf(root.activeWsId)

    readonly property var allWsIds: {
        var out = [];
        var all = Wm.workspaces;
        for (var i = 0; i < all.length; i++) {
            var w = all[i];
            if (!w || w.special || w.output !== root.screenName)
                continue;
            var id = Number(w.name);
            if (id > 0)
                out.push(id);
        }
        out.sort(function (a, b) { return a - b; });
        return out;
    }
    readonly property var globalWsIds: {
        var out = [];
        var all = Wm.workspaces;
        for (var i = 0; i < all.length; i++) {
            var w = all[i];
            if (!w || w.special)
                continue;
            var id = Number(w.name);
            if (id > 0)
                out.push(id);
        }
        out.sort(function (a, b) { return a - b; });
        return out;
    }
    readonly property int maxOccDesk: {
        var m = 0;
        for (var i = 0; i < root.allWsIds.length; i++)
            m = Math.max(m, root.deskOf(root.allWsIds[i]));
        return Math.max(m, root.activeDesktop);
    }
    readonly property int maxOccDeskGlobal: {
        var m = 0;
        for (var i = 0; i < root.globalWsIds.length; i++)
            m = Math.max(m, root.deskOf(root.globalWsIds[i]));
        return Math.max(m, root.activeDesktop);
    }
    readonly property int newDesktopIdx: root.maxOccDeskGlobal + 1
    // Only desktops that actually hold workspaces, then ONE trailing "add
    // desktop" pill.
    readonly property var deskList: {
        var out = [];
        var seen = ({});
        for (var i = 0; i < root.allWsIds.length; i++)
            seen[root.deskOf(root.allWsIds[i])] = true;
        seen[root.activeDesktop] = true;
        for (var d = 0; d <= root.maxOccDesk; d++)
            if (seen[d]) out.push(d);
        out.push(root.newDesktopIdx);
        return out;
    }
    property int viewedDesktop: 0
    function wsHasWindows(id) {
        var ws = Wm.workspaceByName(String(id));
        return !!ws && ws.occupied;
    }
    function deskDots(d) {
        var out = [];
        for (var i = 0; i < root.allWsIds.length; i++)
            if (root.deskOf(root.allWsIds[i]) === d)
                out.push(root.wsHasWindows(root.allWsIds[i]));
        return out;
    }
    function switchToDesktop(d) {
        root.viewedDesktop = d;
        var i = root.slotIndexOfWs(root.activeWsId);
        root.select(i >= 0 ? i : 0);
    }
    // "Add desktop": create AND move to a brand-new desktop's first workspace,
    // then close. Unlike switchToDesktop (which only previews), this takes you
    // to the new desktop.
    function createDesktop() {
        root.createAndEnterWs(root.newDesktopIdx * root.perDesktop + 1);
    }

    // ---- the viewed desktop's block + its occupancy ---------------------------
    readonly property int blockBase: root.viewedDesktop * root.perDesktop
    readonly property var wsList: {
        var out = [];
        for (var i = 0; i < root.allWsIds.length; i++)
            if (root.deskOf(root.allWsIds[i]) === root.viewedDesktop)
                out.push(root.allWsIds[i]);
        return out;
    }
    // first globally free id in this block, for the "+" slot. If this desktop is
    // full, fall through to the next globally empty desktop.
    readonly property int newWsId: {
        var used = ({});
        for (var i = 0; i < root.globalWsIds.length; i++)
            used[root.globalWsIds[i]] = true;
        var lo = root.blockBase + 1;
        var hi = root.blockBase + root.perDesktop;
        for (var id = lo; id <= hi; id++)
            if (!used[id])
                return id;
        return root.newDesktopIdx * root.perDesktop + 1;
    }
    // The viewed desktop's occupied workspaces plus the one on screen, then ONE
    // "+" slot that opens the next free workspace.
    readonly property var slotModel: {
        var out = [];
        for (var i = 0; i < root.wsList.length; i++) {
            var id = root.wsList[i];
            if (root.wsHasWindows(id) || id === root.activeWsId)
                out.push({ wsId: id, add: false });
        }
        out.push({ wsId: -1, add: true });
        return out;
    }
    readonly property int slotCount: root.slotModel.length
    function slotWs(i) {
        var slot = root.slotModel[i];
        return !slot ? root.noWs : (slot.add ? root.newWsId : slot.wsId);
    }

    // ---- layout ---------------------------------------------------------------
    readonly property real thumbH: Math.round(Math.min(root.height * 0.09, 96 * root.s))
    readonly property real thumbW: Math.round(root.thumbH / root.aspect)
    readonly property real thumbGap: Tokens.s4 * root.s
    readonly property real stripTop: Tokens.s6 * root.s
    readonly property real regionTop: root.stripTop + root.thumbH + Tokens.s7 * root.s
    readonly property real regionBottom: root.height - Tokens.s7 * root.s
    readonly property real cardH: Math.max(120 * root.s, Math.min(root.regionBottom - root.regionTop, root.width * 0.66 * root.aspect))
    readonly property real cardW: root.cardH / root.aspect
    readonly property real cardGap: Tokens.s7 * root.s
    readonly property real cardTop: root.regionTop + (root.regionBottom - root.regionTop - root.cardH) / 2

    function mix(a, b, t) { return a + (b - a) * t; }

    // ---- selection: scroll / Tab move it, Enter or click commits -------------
    property int selected: 0
    // the carousel position, gliding after `selected`; a card's distance from it
    // places and dims the card.
    property real track: 0
    NumberAnimation {
        id: glide
        target: root
        property: "track"
        duration: Motion.slide
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.curveSlide
    }
    onSelectedChanged: {
        glide.stop();
        glide.from = root.track;
        glide.to = root.selected;
        glide.start();
    }
    function select(i) {
        if (i >= 0 && i < root.slotCount)
            root.selected = i;
    }

    property bool seeded: false
    function trySeed() {
        if (root.seeded || !root.dataReady || root.activeWsId <= 0)
            return;
        root.viewedDesktop = root.activeDesktop;
        root.selected = Math.max(0, root.slotIndexOfWs(root.activeWsId));
        glide.stop();
        root.track = root.selected;
        root.seeded = true;
    }
    onDataReadyChanged: root.trySeed()
    // A workspace swipe while the overview is up moves the screen underneath:
    // the carousel follows it.
    onActiveWsIdChanged: {
        if (!root.seeded) {
            root.trySeed();
            return;
        }
        if (!root.active)
            return;
        if (root.activeDesktop !== root.viewedDesktop)
            root.viewedDesktop = root.activeDesktop;
        var i = root.slotIndexOfWs(root.activeWsId);
        if (i >= 0)
            root.selected = i;
    }
    // Re-seed each time the overview opens so the zoom starts from the workspace
    // on screen, not the one left selected by the previous open.
    onActiveChanged: {
        if (root.active) {
            root.seeded = false;
            root.trySeed();
        }
    }
    function slotIndexOfWs(id) {
        for (var i = 0; i < root.slotModel.length; i++)
            if (root.slotModel[i].wsId === id)
                return i;
        return -1;
    }
    function cycle(d) {
        var n = root.slotCount;
        if (n === 0) return;
        root.selected = ((root.selected + d) % n + n) % n;
    }
    function cycleDesktop(d) {
        var list = root.deskList;
        if (list.length === 0) return;
        var cur = list.indexOf(root.viewedDesktop);
        if (cur < 0) cur = 0;
        var nx = ((cur + d) % list.length + list.length) % list.length;
        root.switchToDesktop(list[nx]);
    }
    function activateSelected() {
        var slot = root.slotModel[root.selected];
        if (!slot)
            return;
        if (slot.add)
            root.createAndEnterWs(root.newWsId);
        else
            root.switchWs(slot.wsId);
    }
    // Esc and a click on bare backdrop: back to the workspace on screen, so the
    // closing zoom lands where the desktop actually is.
    function dismiss() {
        if (root.viewedDesktop !== root.activeDesktop)
            root.viewedDesktop = root.activeDesktop;
        var i = root.slotIndexOfWs(root.activeWsId);
        if (i >= 0)
            root.selected = i;
        root.requestClose();
    }

    // ---- actions --------------------------------------------------------------
    // Actions that dismiss the overview are DEFERRED until after it closes. The
    // overlay holds an exclusive keyboard grab; releasing it on close refocuses
    // the previously active window, which would undo a workspace/window switch
    // issued while the overlay was still up. So: close first, then switch once
    // the grab is released. The closing zoom covers the switch.
    property var pendingCommit: null
    Timer {
        id: commitTimer
        interval: 150
        repeat: false
        onTriggered: {
            var fn = root.pendingCommit;
            root.pendingCommit = null;
            if (fn)
                fn();
        }
    }
    function commitOnClose(fn) {
        root.pendingCommit = fn;
        root.requestClose();
        commitTimer.restart();
    }
    function switchWs(id) {
        root.commitOnClose(function () {
            Wm.focusWorkspace(String(id));
        });
    }
    function createAndEnterWs(id) {
        root.commitOnClose(function () {
            Wm.focusWorkspace(String(id));
        });
    }
    function focusWindow(id) {
        root.commitOnClose(function () {
            Wm.focusWindow(id);
        });
    }
    function moveWindow(id, wsId) {
        if (!id) return;
        Wm.moveWindowToWorkspace(id, String(wsId));
    }
    function closeWindow(id) {
        if (id)
            Wm.closeWindow(id);
    }
    function landingWsForDesk(d) {
        var lo = -1;
        for (var i = 0; i < root.allWsIds.length; i++)
            if (root.deskOf(root.allWsIds[i]) === d && (lo < 0 || root.allWsIds[i] < lo))
                lo = root.allWsIds[i];
        return lo > 0 ? lo : d * root.perDesktop + 1;
    }

    // ---- hand-tracked drag state ----------------------------------------------
    readonly property int noWs: -999
    property bool dragging: false
    property string dragAddr: ""
    property int dragSrcWs: noWs
    property int dragTargetWs: noWs
    property int dragTargetDesk: noWs
    property real dragX: 0
    property real dragY: 0
    property var dragTl: null
    function endDrag() {
        root.dragging = false;
        root.dragTargetWs = root.noWs;
        root.dragTargetDesk = root.noWs;
        root.dragSrcWs = root.noWs;
        root.dragAddr = "";
        root.dragTl = null;
    }
    function updateDrag(rx, ry) {
        root.dragX = rx;
        root.dragY = ry;
        var d = desks.deskAt(root, rx, ry);
        if (d !== root.noWs) {
            root.dragTargetDesk = d;
            root.dragTargetWs = root.noWs;
            return;
        }
        root.dragTargetDesk = root.noWs;
        var ws = root.slotUnder(thumbs, rx, ry);
        root.dragTargetWs = ws !== root.noWs ? ws : root.slotUnder(cards, rx, ry);
    }
    function commitDrop() {
        if (root.dragTargetDesk !== root.noWs && root.dragTargetDesk !== root.deskOf(root.dragSrcWs))
            root.moveWindow(root.dragAddr, root.landingWsForDesk(root.dragTargetDesk));
        else if (root.dragTargetWs !== root.noWs && root.dragTargetWs !== root.dragSrcWs)
            root.moveWindow(root.dragAddr, root.dragTargetWs);
    }
    // the workspace whose thumbnail or card lies under a point in root coords.
    function slotUnder(rep, px, py) {
        for (var i = 0; i < rep.count; i++) {
            var it = rep.itemAt(i);
            if (!it || !it.visible)
                continue;
            var p = it.mapFromItem(root, px, py);
            if (p.x >= 0 && p.y >= 0 && p.x <= it.width && p.y <= it.height)
                return root.slotWs(i);
        }
        return root.noWs;
    }

    // ---- backdrop -------------------------------------------------------------
    Backdrop {
        anchors.fill: parent
        reveal: root.reveal
        onDismissed: root.dismiss()
    }

    // ---- the carousel ---------------------------------------------------------
    // A card is laid out once at its carousel size and the zoom is a scale about
    // its corner: at reveal 0 it is scaled up to exactly the screen, at 1 it sits
    // in the carousel. Resizing instead would redraw every rounded clip's layers
    // on every frame. At reveal 0 the neighbours sit a screen away, out of view.
    // The repeaters count slots and look each one up, so a rebuilt model (any
    // window event) updates the cards in place instead of recreating them and
    // their captures.
    Repeater {
        id: cards
        model: root.slotCount
        delegate: WorkspaceCell {
            id: card
            required property int index
            readonly property var slot: root.slotModel[card.index] || ({ wsId: -1, add: true })
            readonly property real offset: card.index - root.track
            readonly property real zoom: root.mix(root.width / root.cardW, 1, root.reveal)
            width: root.cardW
            height: root.cardH
            transformOrigin: Item.TopLeft
            scale: card.zoom
            x: root.mix(0, (root.width - root.cardW) / 2, root.reveal) + card.offset * (root.cardW * card.zoom + root.cardGap * root.reveal)
            y: root.mix(0, root.cardTop, root.reveal)
            visible: Math.abs(card.offset) < 2.5
            z: 10 - Math.abs(card.offset)
            s: root.s
            ov: root
            idx: card.index
            wsId: card.slot.wsId
            isAdd: card.slot.add === true
            radius: Theme.cardRadius * root.s
            nearness: Math.max(0, 1 - Math.abs(card.offset))
        }
    }

    // ---- desktop pills + workspace strip ----------------------------------------
    DesktopStrip {
        id: desks
        x: Tokens.s6 * root.s
        y: root.stripTop + (root.thumbH - height) / 2 + root.mix(-Tokens.s5 * root.s, 0, root.reveal)
        s: root.s
        ov: root
        opacity: root.reveal * root.reveal
        z: 20
    }

    Row {
        id: strip
        x: (root.width - width) / 2
        y: root.mix(-root.thumbH - root.stripTop, root.stripTop, root.reveal)
        spacing: root.thumbGap
        opacity: root.reveal * root.reveal
        z: 20

        Repeater {
            id: thumbs
            model: root.slotCount
            delegate: WorkspaceThumb {
                id: th
                required property int index
                readonly property var slot: root.slotModel[th.index] || ({ wsId: -1, add: true })
                width: root.thumbW
                height: root.thumbH
                s: root.s
                ov: root
                idx: th.index
                wsId: th.slot.wsId
                isAdd: th.slot.add === true
            }
        }
    }

    // ---- scroll and two-finger swipes move the selection ----------------------
    property real wheelAcc: 0
    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: (e) => {
            var d = Math.abs(e.angleDelta.x) > Math.abs(e.angleDelta.y) ? e.angleDelta.x : e.angleDelta.y;
            root.wheelAcc += d;
            while (root.wheelAcc <= -120) { root.cycle(1); root.wheelAcc += 120; }
            while (root.wheelAcc >= 120) { root.cycle(-1); root.wheelAcc -= 120; }
        }
    }

    // ---- carried-window ghost -------------------------------------------------
    ClippingRectangle {
        visible: root.dragging
        z: 100
        width: 180 * root.s
        height: Math.round(180 * root.s * root.aspect)
        x: root.dragX - width / 2
        y: root.dragY - height / 2
        radius: Theme.tileRadius * root.s
        color: Theme.tileBg
        border.width: 2 * root.s
        border.color: Theme.ring
        contentInsideBorder: true

        ScreencopyView {
            anchors.fill: parent
            captureSource: root.dragTl
            live: false
            visible: root.dragTl !== null
        }
    }
}
