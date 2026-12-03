pragma ComponentBehavior: Bound

import QtQuick
import "Singletons"

/**
 * The sea below the horizon: a pool-aqua gradient that darkens with the hour, the
 * chrome horizon line the whole layout stands on, and the sun's reflection as a
 * column of short glints under it, kept below the captions.
 */
Item {
    id: water

    property real s: 1
    property real sunX: width / 2

    // the pool deepens toward the viewer: the band the bottom rail sits on is
    // always dark enough for chrome ink, whatever the hour.
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0;  color: Daylight.seaTop }
            GradientStop { position: 0.5;  color: Daylight.seaBottom }
            GradientStop { position: 0.72; color: Daylight.seaDeep }
            GradientStop { position: 1.0;  color: Daylight.seaDeep }
        }
    }

    Rectangle {
        width: parent.width
        height: Math.max(1, 2 * water.s)
        color: Theme.chrome
        opacity: 0.9
    }

    Repeater {
        model: Daylight.sunUp ? 16 : 0
        delegate: Rectangle {
            required property int index
            readonly property real t: index / 15
            width: (40 - 24 * t) * water.s
            height: Math.max(1, 1.5 * water.s)
            radius: height / 2
            x: water.sunX - width / 2
            y: (100 + index * 12) * water.s
            color: Theme.chrome
            opacity: 0.7 * (1 - t)
        }
    }
}
