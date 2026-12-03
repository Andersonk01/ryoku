pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import "Singletons"

/**
 * The sky above the horizon, and the clock it keeps: an airbrushed gradient that
 * follows the hour (Daylight), and the sun on a half circle standing on the
 * horizon, rising at 06 on the left and setting into the sea at 18 on the right,
 * centred over the selected card. By night the same arc counts the night, 18 to
 * 06, as the moon walks it. The stretch already gone is drawn solid, the rest
 * dotted, with a tick every hour and a numeral every three. The
 * sun and moon themselves (Sun.qml) are drawn above the cards; Sky only works out
 * where they stand.
 */
Item {
    id: sky

    property real s: 1
    property real arcCX: width / 2
    property real arcR: height * 0.9

    readonly property real startDeg: 180
    readonly property real spanDeg: 180
    function deg(t) { return sky.startDeg + sky.spanDeg * t; }
    readonly property real sunDeg: sky.deg(Daylight.sunT)
    readonly property real angle: sky.sunDeg * Math.PI / 180
    readonly property real sunX: sky.arcCX + sky.arcR * Math.cos(sky.angle)
    readonly property real sunY: sky.height + sky.arcR * Math.sin(sky.angle)
    // night before dawn: nothing of the day is gone yet; after dusk: all of it.
    readonly property real goneDeg: sky.spanDeg * (Daylight.sunUp ? Daylight.sunT : sky.moonT)
    // the moon's place on the same arc through the night, 18 on the left to 06.
    readonly property real moonT: ((Daylight.hour - 18 + 24) % 24) / 12
    readonly property real moonAngle: sky.deg(sky.moonT) * Math.PI / 180
    readonly property real moonX: sky.arcCX + sky.arcR * Math.cos(sky.moonAngle)
    readonly property real moonY: sky.height + sky.arcR * Math.sin(sky.moonAngle)

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0;  color: Daylight.skyTop }
            GradientStop { position: 0.55; color: Daylight.skyMid }
            GradientStop { position: 1.0;  color: Daylight.skyHorizon }
        }
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        // the day already gone.
        ShapePath {
            strokeColor: Qt.alpha(Theme.chrome, 0.85)
            strokeWidth: 1.5 * sky.s
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: sky.arcCX
                centerY: sky.height
                radiusX: sky.arcR
                radiusY: sky.arcR
                startAngle: sky.startDeg
                sweepAngle: sky.goneDeg
            }
        }
        // the day still to come.
        ShapePath {
            strokeColor: Qt.alpha(Theme.chrome, 0.7)
            strokeWidth: 1.5 * sky.s
            fillColor: "transparent"
            strokeStyle: ShapePath.DashLine
            dashPattern: [1, 5]
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: sky.arcCX
                centerY: sky.height
                radiusX: sky.arcR
                radiusY: sky.arcR
                startAngle: sky.startDeg + sky.goneDeg
                sweepAngle: sky.spanDeg - sky.goneDeg
            }
        }
    }

    // a tick every hour, labels every three.
    Repeater {
        model: 13
        delegate: Item {
            id: tick
            required property int index
            readonly property real a: sky.deg(tick.index / 12) * Math.PI / 180
            readonly property bool major: tick.index % 3 === 0
            x: sky.arcCX + sky.arcR * Math.cos(tick.a)
            y: sky.height + sky.arcR * Math.sin(tick.a)

            Rectangle {
                width: (tick.major ? 10 : 6) * sky.s
                height: 1.5 * sky.s
                x: 0
                y: -height / 2
                color: Qt.alpha(Theme.chrome, 0.8)
                antialiasing: true
                transformOrigin: Item.Left
                rotation: tick.a * 180 / Math.PI
            }

            // every third hour on a small navy chip, legible over any hour of the
            // sky. The day's ends, 06 and 18, are drawn above the cards (Sun.qml).
            Rectangle {
                visible: tick.major && !end
                readonly property bool end: tick.index === 0 || tick.index === 12
                readonly property real out: 30 * sky.s
                width: hourText.implicitWidth + 12 * sky.s
                height: hourText.implicitHeight + 6 * sky.s
                radius: height / 2
                color: Qt.alpha(Theme.navy, 0.55)
                x: out * Math.cos(tick.a) - width / 2
                y: out * Math.sin(tick.a) - height / 2

                Text {
                    id: hourText
                    anchors.centerIn: parent
                    text: String(((Daylight.sunUp ? 6 : 18) + tick.index) % 24).padStart(2, "0")
                    color: Theme.chrome
                    font.family: Theme.display
                    font.pixelSize: Math.round(Theme.fMicro * sky.s)
                    font.letterSpacing: 1 * sky.s
                }
            }
        }
    }
}
