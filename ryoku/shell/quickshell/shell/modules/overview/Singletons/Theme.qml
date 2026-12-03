pragma Singleton
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons as Ui

// Overview palette + geometry, a focused twin of the shell Theme (docs/ui-ux.md
// tokens). The cards are rounded like the windows they hold, so the open zoom
// reads as the desktop itself shrinking.
Singleton {
    // warm-white text ramp (website --ink).
    readonly property color bright:   "#f3ede1"
    readonly property color subtle:   "#c7bfae"

    // near-black canvas (website --paper), or palette surfaces when matching.
    readonly property color cardTop:  Config.matchWallpaper ? Scheme.base     : "#16110b"
    readonly property color cardBot:  Config.matchWallpaper ? Scheme.deep     : "#0f0c07"
    readonly property color tileBg:   Config.matchWallpaper ? Scheme.elevated : "#1b150e"
    readonly property color shadow:   "#000000"

    // emphasis is inversion, not colour (docs/ui-ux.md): what is selected, what a
    // dragged window would land on and the control under the pointer turn to the
    // bone plate with dark ink, or take a bone ring. Hairlines come from the same
    // ink, so the overview carries no accent of its own.
    readonly property color plate:      Ui.Tokens.bone
    readonly property color inkOnPlate: Ui.Tokens.inkOnBone
    readonly property color ring:       Ui.Tokens.bone
    readonly property color line:       Ui.Tokens.line
    readonly property color lineStrong: Ui.Tokens.lineStrong

    // type stack.
    readonly property string font:    Config.fontFamily.length > 0 ? Config.fontFamily : "Space Grotesk"

    // geometry, from the shared radius token: the big workspace card, the strip
    // thumbnails, and the window tiles and pills inside them.
    readonly property int cardRadius:  Ui.Tokens.radius * 3
    readonly property int thumbRadius: Ui.Tokens.radius * 2
    readonly property int tileRadius:  Ui.Tokens.radius
}
