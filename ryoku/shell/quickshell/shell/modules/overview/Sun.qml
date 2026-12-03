pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import "Singletons"

/**
 * The sun and, at night, the crescent moon: the hands of the sky's clock, with
 * the day's two ends, 06 and 18, where it rises and sets. Drawn above the
 * postcards, in the way a sleeve's flat graphic sun overlaps what stands in
 * front of it, so the time stays legible when the sun is low and the cards stand
 * across its path. Its place on the arc comes from Sky.
 */
Item {
    id: sun

    property real s: 1
    property real sunX: 0
    property real sunY: 0
    property real moonX: 0
    property real moonY: 0
    property real arcCX: 0
    property real arcR: 0
    property real horizonY: 0

    // a soft haze and a flat coral disc.
    Shape {
        visible: Daylight.sunUp
        readonly property real r: 120 * sun.s
        x: sun.sunX - r
        y: sun.sunY - r
        width: 2 * r
        height: 2 * r
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            fillGradient: RadialGradient {
                centerX: 120 * sun.s
                centerY: 120 * sun.s
                centerRadius: 120 * sun.s
                focalX: centerX
                focalY: centerY
                GradientStop { position: 0.0;  color: Qt.alpha(Theme.peach, 0.75) }
                GradientStop { position: 0.35; color: Qt.alpha(Theme.peach, 0.35) }
                GradientStop { position: 1.0;  color: Qt.alpha(Theme.peach, 0) }
            }
            PathAngleArc {
                centerX: 120 * sun.s
                centerY: 120 * sun.s
                radiusX: 120 * sun.s
                radiusY: 120 * sun.s
                startAngle: 0
                sweepAngle: 360
            }
        }
    }

    Rectangle {
        visible: Daylight.sunUp
        width: 52 * sun.s
        height: width
        radius: width / 2
        x: sun.sunX - width / 2
        y: sun.sunY - height / 2
        color: Theme.coral
        antialiasing: true
    }

    Shape {
        visible: !Daylight.sunUp
        readonly property real r: 20 * sun.s
        x: sun.moonX - r
        y: sun.moonY - r
        width: 2 * r
        height: 2 * r
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: Theme.chrome
            strokeColor: "transparent"
            startX: 20 * sun.s
            startY: 0
            PathArc { x: 20 * sun.s; y: 40 * sun.s; radiusX: 20 * sun.s; radiusY: 20 * sun.s; direction: PathArc.Clockwise }
            PathArc { x: 20 * sun.s; y: 0; radiusX: 11 * sun.s; radiusY: 20 * sun.s; direction: PathArc.Counterclockwise }
        }
    }

    // the arc's two ends just above the horizon, over the sun's disc: sunrise and
    // sunset by day, sunset and sunrise by night.
    Repeater {
        model: Daylight.sunUp ? [{ h: "06", side: -1 }, { h: "18", side: 1 }]
                              : [{ h: "18", side: -1 }, { h: "06", side: 1 }]
        delegate: Rectangle {
            id: endChip
            required property var modelData
            width: endText.implicitWidth + 12 * sun.s
            height: endText.implicitHeight + 6 * sun.s
            radius: height / 2
            color: Qt.alpha(Theme.navy, 0.72)
            x: sun.arcCX + endChip.modelData.side * sun.arcR - width / 2
            y: sun.horizonY - height - 8 * sun.s

            Text {
                id: endText
                anchors.centerIn: parent
                text: endChip.modelData.h
                color: Theme.chrome
                font.family: Theme.display
                font.pixelSize: Math.round(Theme.fMicro * sun.s)
                font.letterSpacing: 1 * sun.s
            }
        }
    }
}
