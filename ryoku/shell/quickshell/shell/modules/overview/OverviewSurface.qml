pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import "Singletons"
import "../../services/lib/screens.js" as Screens

/**
 * Ryoku workspace overview: a full-screen layer the single resident shell
 * instantiates once per screen. Opening is one zoom: the workspace on screen
 * shrinks into a card of a carousel over the blurred wallpaper, and closing grows
 * the chosen card back into the screen. `reveal` carries that zoom from 0 to 1
 * and every part of the body is placed from it. Only the focused monitor grabs
 * the keyboard. Click a card or thumbnail to select and again to enter, click a
 * window to focus it, drag a window to move it, scroll or Tab/arrows to cycle,
 * Esc or click-out to dismiss.
 *
 * `active` drives the reveal and window mapping; the controller binds it to this
 * monitor's ShellState.overviewOpen. `screen` is the monitor this surface draws
 * on, injected by the per-screen Variants in shell.qml.
 */
Scope {
    id: root

    // The monitor this overview surface draws on, injected per-screen by shell.qml.
    property var screen: null

    // Reveal input the controller binds to this monitor's ShellState.overviewOpen.
    property bool active: false

    // Close request (Esc / click-out). The controller resets overviewOpen; we
    // never assign `active` here, which would destroy its binding to the flag
    // and leave the overview permanently unable to reopen.
    signal requestClose()

    function hide() {
        root.requestClose();
    }

    // The shell draws its own overview only where the compositor lacks a native
    // one and exposes window geometry to place the previews.
    readonly property bool available: !Wm.caps.nativeOverview && Wm.caps.windowGeometry

    readonly property string focusedMon: Wm.focusedOutput

    PanelWindow {
        id: win
        readonly property real s: Screens.monitorScale(root.screen, Wm.outputScale(root.screen ? root.screen.name : ""), 1.25) * Math.max(0.8, Math.min(1.4, Config.fontScale)) * Tokens.uiScaleFor(root.screen ? root.screen.name : "")
        readonly property bool isFocused: !root.focusedMon || root.focusedMon === (root.screen ? root.screen.name : "")
        readonly property bool shown: root.active && root.available

        // The zoom. The first frames after mapping are the expensive ones (every
        // layer and texture drawn for the first time), so the body is drawn
        // invisibly through them and the zoom starts only once the captures had a
        // beat to land and a few frames went out. Started earlier, the animation
        // clock runs through that long frame and the zoom jumps its first third.
        // The layer stays mapped until the zoom has run back to 0.
        property bool armed: false
        property bool leadDone: false
        property int warmFrames: 0
        Timer {
            id: lead
            interval: Motion.captureLead
            onTriggered: win.leadDone = true
        }
        FrameAnimation {
            running: win.shown && !win.armed
            onTriggered: {
                win.warmFrames++;
                if (win.leadDone && win.warmFrames >= Motion.warmFrames)
                    win.armed = true;
            }
        }
        property real reveal: (win.shown && win.armed) ? 1 : 0
        Behavior on reveal {
            NumberAnimation {
                duration: Motion.zoom
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Motion.curveZoom
            }
        }

        screen: root.screen
        visible: win.shown || win.reveal > 0
        color: "transparent"
        exclusiveZone: 0
        WlrLayershell.namespace: "overview"
        WlrLayershell.layer: WlrLayer.Overlay
        // Only the focused monitor grabs the keyboard, so keys never double-fire.
        WlrLayershell.keyboardFocus: (win.shown && win.isFocused) ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        anchors { top: true; bottom: true; left: true; right: true }
        // While the closing zoom runs the pointer already belongs to the desktop.
        mask: win.shown ? null : passThrough
        Region { id: passThrough }

        onShownChanged: {
            win.armed = false;
            win.leadDone = false;
            win.warmFrames = 0;
            if (win.shown) {
                lead.restart();
                if (win.isFocused)
                    kb.forceActiveFocus();
            } else {
                lead.stop();
            }
        }

        Overview {
            id: body
            anchors.fill: parent
            // near-zero, not hidden: a hidden subtree is not drawn, and drawing it
            // is what the warm-up frames are for.
            opacity: (win.armed || win.reveal > 0) ? 1 : 0.004
            s: win.s
            screenName: root.screen ? root.screen.name : ""
            active: win.shown
            reveal: win.reveal
            // The resident models are warm, so data is ready without polling.
            dataReady: true
            focusHere: win.isFocused
            onRequestClose: root.hide()
        }

        // Keyboard: only the focused monitor's window handles keys.
        Item {
            id: kb
            anchors.fill: parent
            focus: win.shown && win.isFocused
            Keys.onPressed: (e) => {
                if (!win.isFocused)
                    return;
                var alt = (e.modifiers & Qt.AltModifier) !== 0;
                var shift = (e.modifiers & Qt.ShiftModifier) !== 0;
                if (e.key === Qt.Key_Escape) {
                    body.dismiss(); e.accepted = true;
                } else if (alt && (e.key === Qt.Key_Tab || e.key === Qt.Key_Right || e.key === Qt.Key_Backtab || e.key === Qt.Key_Left)) {
                    // Super+Alt+Tab: step across DESKTOPS (the pills).
                    body.cycleDesktop((shift || e.key === Qt.Key_Backtab || e.key === Qt.Key_Left) ? -1 : 1);
                    e.accepted = true;
                } else if (e.key === Qt.Key_Tab || e.key === Qt.Key_Right || e.key === Qt.Key_Down) {
                    body.cycle(shift ? -1 : 1); e.accepted = true;
                } else if (e.key === Qt.Key_Backtab || e.key === Qt.Key_Left || e.key === Qt.Key_Up) {
                    body.cycle(-1); e.accepted = true;
                } else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
                    body.activateSelected(); e.accepted = true;
                }
            }
        }
    }
}
