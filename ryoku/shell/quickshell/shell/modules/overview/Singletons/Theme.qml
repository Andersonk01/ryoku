pragma Singleton
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons as Ui

// The overview's world: a 1980s city pop sleeve. A sky and a pool-aqua sea meet at
// one chrome horizon; the cards are postcards standing on it under a coral sun.
// Every colour, face and radius the overview draws comes from here (the sky and
// sea keyframes through the day live in Daylight).
Singleton {
    // the sleeve palette.
    readonly property color navy:     "#0e1638"
    readonly property color cobalt:   "#2f53c4"
    readonly property color lavender: "#9b8fd6"
    readonly property color coral:    "#f08c78"
    readonly property color peach:    "#f6c7a6"
    readonly property color aqua:     "#62d6cf"
    readonly property color foam:     "#bff4ef"
    readonly property color chrome:   "#f7f4ee"

    // ink on the sea and the postcards, and the flat hard shadows cast away from
    // the sun (offset, never blurred).
    readonly property color ink:       navy
    readonly property color inkSoft:   Qt.alpha(navy, 0.85)
    readonly property color shadowInk: Qt.alpha(navy, 0.2)

    // window previews and the controls over them.
    readonly property color tileBg:     "#17204a"
    readonly property color shadow:     navy
    readonly property color bright:     chrome
    readonly property color subtle:     Qt.alpha(chrome, 0.78)
    readonly property color ring:       chrome
    readonly property color plate:      coral
    readonly property color inkOnPlate: chrome
    readonly property color line:       Qt.alpha(chrome, 0.34)
    readonly property color lineStrong: Qt.alpha(chrome, 0.6)
    readonly property color cardBot:    navy

    // faces: Michroma for the clock, numerals and tracked micro labels, Zen Maru
    // Gothic for everything read as language. Both ship with the module (SIL OFL,
    // fonts/), so the sleeve never falls back to the platform sans.
    FontLoader { id: michroma;   source: Qt.resolvedUrl("../fonts/Michroma-Regular.ttf") }
    FontLoader { id: zenRegular; source: Qt.resolvedUrl("../fonts/ZenMaruGothic-Regular.ttf") }
    FontLoader { id: zenMedium;  source: Qt.resolvedUrl("../fonts/ZenMaruGothic-Medium.ttf") }
    readonly property string display: michroma.status === FontLoader.Ready ? michroma.name : "Michroma"
    readonly property string font:    zenRegular.status === FontLoader.Ready ? zenRegular.name : "Zen Maru Gothic"

    // the type ramp, scaled per surface by the overview's `s`.
    readonly property int fMicro: 10
    readonly property int fSmall: 13
    readonly property int fBody:  15
    readonly property int fLead:  18
    readonly property int fTitle: 24
    readonly property int fNum:   22
    readonly property real trackMicro: 2.4

    // geometry.
    readonly property int cardRadius:  Ui.Tokens.radius * 3
    readonly property int tileRadius:  Ui.Tokens.radius
    readonly property int frame:       6
}
