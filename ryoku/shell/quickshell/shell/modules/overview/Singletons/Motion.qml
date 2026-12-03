pragma Singleton
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services

// Overview motion budget, matched to the shell's tokens so the open/close and
// the window glides read like the rest of the desktop (docs/ui-ux.md: keep
// durations and easing consistent, no bespoke curves).
Singleton {
    id: root

    // reduceMotion, lowPowerMode or the Power Saver profile collapse every duration
    // to an instant cut so a weak GPU stops repainting through the expo reveal. The
    // decision is Perf's, shared with the rest of the shell (services/Perf.qml).
    readonly property bool reduce: Perf.reduceMotion

    readonly property int fast:     reduce ? 0 : 140
    readonly property int standard: reduce ? 0 : 300
    readonly property int easeStandard: Easing.OutCubic
    readonly property int easeExpo:     Easing.OutExpo
    // tile drag snap-back and the active-cell ring track quickly.
    readonly property int highlight: reduce ? 0 : 90

    // Open and close are one zoom: the current workspace shrinks from the whole
    // screen into its card and grows back. It is the felt moment, so it gets the
    // long duration on the standard curve, which spreads the travel over the first
    // half instead of spending it in a few frames like the emphasized one.
    readonly property int zoom:  reduce ? 0 : Tokens.durLarge
    readonly property int slide: reduce ? 0 : Tokens.durNormal
    readonly property var curveZoom:  Tokens.curveStandard
    readonly property var curveSlide: Tokens.curveStandard
    // The zoom starts from a picture of the screen, so it waits this long for the
    // window captures to land rather than opening on app icons, and for this many
    // frames, so the first and heaviest one is not inside the animation.
    readonly property int captureLead: 90
    // how long a press rests on a workspace before it lifts for rearranging.
    readonly property int hold: 380
    readonly property int warmFrames: 3
}
