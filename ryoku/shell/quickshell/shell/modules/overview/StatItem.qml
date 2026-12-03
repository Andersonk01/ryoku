pragma ComponentBehavior: Bound

import QtQuick
import "Singletons"

/**
 * One reading on the overview's bottom rail: a tracked Michroma label, the value
 * (and an optional quiet note beside it), and a thin meter when the reading has a
 * level. Inked for the sea it sits on.
 */
Column {
    id: stat

    property real s: 1
    property string label: ""
    property string value: ""
    property string note: ""
    // 0..1, or negative for a reading with no level.
    property real level: -1
    property color ink: Theme.ink
    property color inkSoft: Theme.inkSoft

    spacing: 6 * stat.s
    width: 132 * stat.s

    Text {
        text: stat.label
        color: stat.inkSoft
        font.family: Theme.display
        font.pixelSize: Math.round(Theme.fMicro * stat.s)
        font.letterSpacing: Theme.trackMicro * stat.s
    }

    Row {
        spacing: 6 * stat.s
        Text {
            id: valueText
            text: stat.value
            color: stat.ink
            font.family: Theme.font
            font.pixelSize: Math.round(Theme.fBody * stat.s)
            font.weight: Font.Medium
        }
        Text {
            visible: stat.note.length > 0
            anchors.baseline: valueText.baseline
            text: stat.note
            color: stat.inkSoft
            font.family: Theme.font
            font.pixelSize: Math.round(Theme.fSmall * stat.s)
        }
    }

    Rectangle {
        visible: stat.level >= 0
        width: 96 * stat.s
        height: Math.max(2, 2.5 * stat.s)
        radius: height / 2
        color: Qt.alpha(stat.ink, 0.16)

        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, stat.level))
            height: parent.height
            radius: parent.radius
            color: stat.ink
            Behavior on width { NumberAnimation { duration: Motion.standard; easing.type: Motion.easeStandard } }
        }
    }
}
