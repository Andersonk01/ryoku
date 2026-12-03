pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import "Singletons"
import Ryoku.Ui.Singletons

/**
 * The overview body for one monitor, set as a 1980s city pop sleeve. The horizon
 * at 58% height rules the screen:
 *
 *   13:24            . ' sun on the arc, 06..18 ' .           DESKTOP (1)(+)
 *   Thursday         '                             '
 *   30°C            ╭──╮   ╭────────────────╮   ╭──╮
 *                   │01│   │   the selected   │   │+ │       cards stand on the
 *  ─────────────────┴──┴───┴────────────────┴───┴──┴──────  horizon line
 *                   1 ◉◉   3 ◉  KITTY  Claude Code           captions hang below
 *   BATTERY  CPU  MEMORY  WI-FI  VOLUME          NOW PLAYING  ▶
 *
 * `reveal` runs 0..1 with the open zoom. At 0 the selected card is exactly the
 * screen; as it grows to 1 the card shrinks onto the horizon, the sky, the sea
 * and the credits fade in and the other cards arrive from the sides. Closing runs
 * it back, so the chosen workspace grows into the screen.
 *
 * The window manager has no native "desktop": a desktop is a block of workspace
 * ids (desktop d owns ids [d*perDesktop+1 .. d*perDesktop+perDesktop]). The row
 * holds the viewed desktop's occupied workspaces, the one on screen, and a
 * trailing "+" that opens the next free one.
 *
 * Motion model: scroll, Tab or the arrows move the SELECTION (the row glides
 * along the horizon, nothing switches); Enter or a click on the centred card
 * commits and closes. Drag a window onto a card or a desktop pill to move it.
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
    // the row held still while a rearrangement settles: the moves take the focus
    // from workspace to workspace, and an empty one on screen would drop out of
    // the row midway and recreate every card.
    property var frozenSlots: []
    readonly property var slotModel: root.freeze ? root.frozenSlots : root.liveSlots
    readonly property var liveSlots: {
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
    readonly property real horizonY: Math.round(root.height * 0.58)
    readonly property real margin: 40 * root.s
    readonly property real bigW: Math.round(root.width * 0.29)
    readonly property real bigH: Math.round(root.bigW * root.aspect)
    readonly property real smallScale: 0.46
    readonly property real cardGap: 40 * root.s
    readonly property real arcR: root.horizonY - 64 * root.s
    // the open zoom: how far the selected card is scaled up past its settled size.
    readonly property real zoomK: root.mix(root.width / root.bigW, 1, root.reveal)
    // ink for the captions on the open sea, which runs light by day and dark at
    // night; the bottom rail sits on the deep end and is always inked in chrome.
    readonly property color seaInk: Daylight.darkSea ? Theme.chrome : Theme.ink
    // secondary captions keep solid ink by day: low suns lay the cards' shadows
    // under them, and a softened navy loses its contrast there.
    readonly property color seaInkSoft: Daylight.darkSea ? Qt.alpha(Theme.chrome, 0.9) : Theme.ink
    readonly property color deepInk: Theme.chrome
    readonly property color deepInkSoft: Qt.alpha(Theme.chrome, 0.86)

    function mix(a, b, t) { return a + (b - a) * t; }
    function nearScale(k) { return root.mix(1, root.smallScale, Math.min(1, Math.abs(k))); }
    // how far a card's centre sits from the screen's centre once settled, for a
    // card k places from the selection (fractional while the row glides).
    function centreOffset(k) {
        var a = Math.abs(k), sign = k < 0 ? -1 : 1;
        var small = root.bigW * root.smallScale;
        var first = root.bigW / 2 + root.cardGap + small / 2;
        if (a <= 1)
            return sign * a * first;
        return sign * (first + (a - 1) * (small + root.cardGap));
    }
    // where card i sits in the carousel. Every card is laid out once at the large
    // size and placed by scale, so the zoom and the glide never resize a clipped
    // layer.
    function carouselBox(i) {
        var k = i - root.track;
        var n = root.nearScale(k);
        var z = root.zoomK;
        var w = root.bigW * n * z;
        var cx = root.width / 2 + root.centreOffset(k) * z;
        return {
            k: k, scale: n * z, near: Math.max(0, 1 - Math.abs(k)),
            x: cx - w / 2, w: w,
            y: root.mix(0, root.horizonY - root.bigH * n, root.reveal)
        };
    }
    // where card i is drawn now: the carousel, morphing into the arranging strip.
    // `vis` is the card's (gliding) place in the strip's previewed order, `carry`
    // how far it is lifted onto the pointer.
    function cardBox(i, vis, carry) {
        var c = root.carouselBox(i);
        var t = root.arrangeT;
        if (t <= 0 || i >= root.arrangeCount)
            return c;
        var base = root.stripW / root.bigW;
        var sc = base * (1 + 0.08 * carry);
        var w = root.bigW * sc;
        var slotX = root.stripX0 + vis * (root.stripW + root.stripGap) + (root.stripW - w) / 2;
        var sx = root.mix(slotX, root.arrangeX - w / 2, carry);
        var sy = root.horizonY - root.bigH * sc - 22 * root.s * carry;
        return {
            k: root.mix(c.k, 0, t), scale: root.mix(c.scale, sc, t),
            near: root.mix(c.near, carry, t),
            x: root.mix(c.x, sx, t), w: root.mix(c.w, w, t), y: root.mix(c.y, sy, t)
        };
    }

    // ---- arranging: pick a workspace up and drop it elsewhere in the row --------
    // A press held on a card (or a drag on its caption or bare wallpaper) lifts it:
    // the row becomes an even strip, the card rides the pointer and the others
    // glide apart. On drop the windows move between the workspace ids so the
    // contents take the new order; the cards keep the picture they had until the
    // window manager reports every move, then the strip settles back.
    property bool arranging: false
    property bool freeze: false
    property int arrangeIdx: -1
    property int arrangeTarget: -1
    property real arrangeX: 0
    // jumps the cards' places without a glide, the frame the frozen pictures are
    // swapped for the live ones.
    property bool visInstant: false
    property var pendingPlan: []
    property int followWs: -1
    signal snapshot()

    property real arrangeT: (root.arranging || root.freeze) ? 1 : 0
    Behavior on arrangeT {
        NumberAnimation {
            duration: Motion.slide
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.curveSlide
        }
    }

    readonly property int arrangeCount: Math.max(0, root.slotCount - 1)
    readonly property real stripGap: 28 * root.s
    readonly property real stripW: Math.min(root.bigW * 0.62,
        (root.width - 2 * root.margin - Math.max(0, root.arrangeCount - 1) * root.stripGap) / Math.max(1, root.arrangeCount))
    readonly property real stripX0: (root.width - (root.arrangeCount * root.stripW + Math.max(0, root.arrangeCount - 1) * root.stripGap)) / 2

    function previewIndex(i) {
        if (!(root.arranging || root.freeze) || root.arrangeIdx < 0 || i >= root.arrangeCount)
            return i;
        var from = root.arrangeIdx, to = root.arrangeTarget;
        if (i === from) return to;
        if (from < to && i > from && i <= to) return i - 1;
        if (from > to && i >= to && i < from) return i + 1;
        return i;
    }
    function canArrange(i) {
        return i >= 0 && i < root.arrangeCount && root.arrangeCount > 1
            && root.reveal > 0.98 && !root.dragging && !root.freeze && !root.arranging;
    }
    function beginArrange(i, px) {
        if (!root.canArrange(i))
            return false;
        root.arrangeIdx = i;
        root.arrangeTarget = i;
        root.arrangeX = px;
        root.arranging = true;
        return true;
    }
    function moveArrange(px) {
        if (!root.arranging)
            return;
        root.arrangeX = px;
        var slot = Math.floor((px - root.stripX0 + root.stripGap / 2) / (root.stripW + root.stripGap));
        root.arrangeTarget = Math.max(0, Math.min(root.arrangeCount - 1, slot));
    }
    function cancelArrange() {
        root.arranging = false;
        root.arrangeIdx = -1;
        root.arrangeTarget = -1;
    }
    function dropArrange() {
        if (!root.arranging)
            return;
        if (root.arrangeTarget === root.arrangeIdx) {
            root.cancelArrange();
            return;
        }
        root.snapshot();
        root.frozenSlots = root.liveSlots;
        root.freeze = true;
        root.arranging = false;
        if (root.applyArrange()) {
            settle.ticks = 0;
            settle.restart();
        } else {
            root.finishArrange();
        }
    }
    // move every window so that the workspace now at place p holds the windows of
    // the one previewed there; the ids keep their order, the contents change.
    function applyArrange() {
        var n = root.arrangeCount;
        var ids = [];
        for (var i = 0; i < n; i++)
            ids.push(root.slotModel[i].wsId);
        var order = ids.slice();
        var carried = order.splice(root.arrangeIdx, 1)[0];
        order.splice(root.arrangeTarget, 0, carried);
        var dest = ({});
        for (var p = 0; p < n; p++)
            dest[order[p]] = ids[p];
        var plan = [];
        var wins = Wm.windows;
        for (var j = 0; j < wins.length; j++) {
            var src = Number(wins[j].workspace);
            if (dest[src] !== undefined && dest[src] !== src)
                plan.push({ id: wins[j].id, to: dest[src] });
        }
        if (plan.length === 0)
            return false;
        // the screen should end where its own windows end; a move takes the focus
        // with it, so the screen is set once every move has landed (finishArrange).
        var follow = dest[root.activeWsId];
        root.followWs = follow !== undefined ? follow : root.activeWsId;
        root.pendingPlan = plan;
        Seen.paused = true;
        Seen.remap(dest);
        for (var q = 0; q < plan.length; q++)
            Wm.moveWindowToWorkspace(plan[q].id, plan[q].to);
        return true;
    }
    function planSettled() {
        var at = ({});
        var wins = Wm.windows;
        for (var i = 0; i < wins.length; i++)
            at[String(wins[i].id)] = wins[i].workspace;
        for (var q = 0; q < root.pendingPlan.length; q++)
            if (at[String(root.pendingPlan[q].id)] !== String(root.pendingPlan[q].to))
                return false;
        return true;
    }
    function finishArrange() {
        var follow = root.followWs;
        if (follow > 0 && follow !== root.activeWsId)
            Wm.focusWorkspace(String(follow));
        root.followWs = -1;
        Seen.paused = false;
        root.visInstant = true;
        root.freeze = false;
        root.arrangeIdx = -1;
        root.arrangeTarget = -1;
        root.pendingPlan = [];
        // the carousel comes back already centred on the screen's own workspace.
        var i = root.slotIndexOfWs(follow > 0 ? follow : root.activeWsId);
        if (i >= 0) {
            root.selected = i;
            glide.stop();
            root.track = i;
        }
        Qt.callLater(function () { root.visInstant = false; });
    }
    Timer {
        id: settle
        property int ticks: 0
        interval: 100
        repeat: true
        onTriggered: {
            settle.ticks++;
            // let the dropped card finish gliding into its place before the strip
            // turns back into the carousel.
            if ((root.planSettled() && settle.ticks * settle.interval >= Motion.standard) || settle.ticks > 15) {
                settle.stop();
                root.finishArrange();
            }
        }
    }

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

    // The card the zoom grows from or into is laid out at full screen size and
    // scaled down, so its first and last frames are the screen pixel for pixel;
    // the others stay at the carousel size to spare video memory.
    property int zoomIndex: -1

    property bool seeded: false
    function trySeed() {
        if (root.seeded || !root.dataReady || root.activeWsId <= 0)
            return;
        root.viewedDesktop = root.activeDesktop;
        root.selected = Math.max(0, root.slotIndexOfWs(root.activeWsId));
        glide.stop();
        root.track = root.selected;
        root.zoomIndex = root.selected;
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
            Daylight.refresh();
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
        if (root.arranging) {
            root.cancelArrange();
            return;
        }
        if (root.viewedDesktop !== root.activeDesktop)
            root.viewedDesktop = root.activeDesktop;
        var i = root.slotIndexOfWs(root.activeWsId);
        if (i >= 0)
            root.selected = i;
        root.zoomIndex = root.selected;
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
        root.zoomIndex = root.selected;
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
        root.dragTargetWs = root.slotUnder(cards, rx, ry);
    }
    function commitDrop() {
        if (root.dragTargetDesk !== root.noWs && root.dragTargetDesk !== root.deskOf(root.dragSrcWs))
            root.moveWindow(root.dragAddr, root.landingWsForDesk(root.dragTargetDesk));
        else if (root.dragTargetWs !== root.noWs && root.dragTargetWs !== root.dragSrcWs)
            root.moveWindow(root.dragAddr, root.dragTargetWs);
    }
    // the workspace whose card lies under a point in root coords.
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

    // ---- the sky and the sea ----------------------------------------------------
    // bare sky or sea dismisses; everything drawn on them takes its own clicks.
    MouseArea {
        anchors.fill: parent
        onClicked: root.dismiss()
    }

    // Opaque from the first frame: the zooming card covers the whole screen at
    // reveal 0, so the scenery appears only around it as it shrinks, and the
    // desktop never shows through as a second, ghost copy.
    Item {
        anchors.fill: parent

        Sky {
            id: sky
            width: parent.width
            height: root.horizonY
            s: root.s
            arcCX: root.width / 2
            arcR: root.arcR
        }
        Water {
            y: root.horizonY
            width: parent.width
            height: parent.height - root.horizonY
            s: root.s
            sunX: sky.sunX
        }
    }

    // The sun, the moon and the day's end hours ride above the postcards so the
    // clock stays legible when the sun is low; they fade in with the zoom, which
    // starts as the bare screen.
    Sun {
        anchors.fill: parent
        s: root.s
        sunX: sky.sunX
        sunY: sky.sunY
        moonX: sky.moonX
        moonY: sky.moonY
        arcCX: root.width / 2
        arcR: root.arcR
        horizonY: root.horizonY
        opacity: root.reveal
        // under the zooming card until the zoom settles, so the screen shrinks
        // alone; above every card once the row is at rest.
        z: root.reveal < 1 ? 9.5 : 12
    }

    // ---- the credits in the sky ----------------------------------------------------
    ClockBlock {
        x: root.margin
        y: 40 * root.s + root.mix(-24 * root.s, 0, root.reveal)
        s: root.s
        size: Math.round(root.height * 0.105)
        opacity: root.reveal * root.reveal
        z: 20
    }

    DesktopStrip {
        id: desks
        anchors.right: parent.right
        anchors.rightMargin: root.margin
        y: 48 * root.s + root.mix(-24 * root.s, 0, root.reveal)
        s: root.s
        ov: root
        opacity: root.reveal * root.reveal
        z: 20
    }

    // ---- the cards on the horizon, their captions below it ----------------------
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
            // place in the arranging strip and lift onto the pointer, both gliding.
            property real vis: root.previewIndex(card.index)
            Behavior on vis {
                enabled: !root.visInstant
                NumberAnimation { duration: Motion.standard; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveSlide }
            }
            property real carry: (root.arranging && card.index === root.arrangeIdx) ? 1 : 0
            Behavior on carry {
                NumberAnimation { duration: Motion.standard; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveSlide }
            }
            readonly property var box: root.cardBox(card.index, card.vis, card.carry)
            // layout size over the carousel size: 1, or the screen for the zoom card.
            readonly property real res: (root.bigW > 0 && card.index === root.zoomIndex) ? root.width / root.bigW : 1
            width: root.bigW * card.res
            height: root.bigH * card.res
            transformOrigin: Item.TopLeft
            x: card.box.x
            y: card.box.y
            scale: card.box.scale / card.res
            visible: Math.abs(card.box.k) < 3.5
            z: card.carry > 0 ? 30 : 10 - Math.abs(card.box.k)
            // the add card steps aside while the row is arranged.
            opacity: card.slot.add === true ? 1 - root.arrangeT : 1
            s: root.s * card.res
            ov: root
            idx: card.index
            wsId: card.slot.wsId
            isAdd: card.slot.add === true
            radius: Theme.cardRadius * root.s * card.res
            nearness: card.box.near
        }
    }

    Repeater {
        model: root.slotCount
        delegate: WorkspaceLabel {
            id: caption
            required property int index
            readonly property var slot: root.slotModel[caption.index] || ({ wsId: -1, add: true })
            readonly property var box: {
                var c = cards.itemAt(caption.index);
                return c ? c.box : root.carouselBox(caption.index);
            }
            x: caption.box.x
            y: root.horizonY + 20 * root.s
            width: caption.box.w
            visible: Math.abs(caption.box.k) < 3.5
            opacity: root.reveal * root.reveal * (caption.slot.add === true ? 1 - root.arrangeT : 1)
            z: 15
            s: root.s
            ov: root
            idx: caption.index
            wsId: caption.slot.wsId
            isAdd: caption.slot.add === true
            nearness: caption.box.near
            ink: root.seaInk
            inkSoft: root.seaInkSoft
        }
    }

    // ---- the machine and the record, along the bottom ------------------------------
    Rectangle {
        x: root.margin
        width: root.width - 2 * root.margin
        y: root.height - 118 * root.s
        height: Math.max(1, root.s)
        color: Qt.alpha(Theme.chrome, 0.7)
        opacity: root.reveal
        z: 20
    }

    StatusRail {
        x: root.margin
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 34 * root.s
        s: root.s
        live: root.active
        ink: root.deepInk
        inkSoft: root.deepInkSoft
        opacity: root.reveal * root.reveal
        z: 20
    }

    NowPlaying {
        anchors.right: parent.right
        anchors.rightMargin: root.margin
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 30 * root.s
        s: root.s
        live: root.active
        ink: root.deepInk
        inkSoft: root.deepInkSoft
        opacity: root.reveal * root.reveal
        z: 20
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
