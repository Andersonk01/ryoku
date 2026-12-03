pragma ComponentBehavior: Bound

import QtQuick
import "Singletons"
import shell.services as Svc

/**
 * The sleeve's credit block in the sky: the time set oversized in Michroma with a
 * hard shadow cast away from the sun, and under it the date and the weather. The
 * one large thing on the screen; everything else is set small.
 */
Column {
    id: clock

    property real s: 1
    property real size: 112

    spacing: 10 * clock.s

    Row {
        spacing: 10 * clock.s

        Item {
            width: face.implicitWidth
            height: face.implicitHeight

            // the clock's hard shadow falls away from the sun like the cards'.
            Text {
                visible: Daylight.sunUp
                x: -Daylight.sunSide * 0.035 * clock.size
                y: 0.035 * clock.size
                text: Daylight.time
                color: Theme.shadowInk
                font: face.font
            }
            Text {
                id: face
                text: Daylight.time
                color: Theme.chrome
                font.family: Theme.display
                font.pixelSize: Math.round(clock.size)
            }
        }

        Text {
            visible: Daylight.meridiem.length > 0
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 0.16 * clock.size
            text: Daylight.meridiem
            color: Theme.chrome
            font.family: Theme.display
            font.pixelSize: Math.round(Theme.fLead * clock.s)
            font.letterSpacing: Theme.trackMicro * clock.s
        }
    }

    // set large so it keeps 3:1 on the paler sky below the clock.
    Text {
        text: Daylight.date
        color: Theme.chrome
        font.family: Theme.font
        font.pixelSize: Math.round(Theme.fTitle * clock.s)
        font.weight: Font.Medium
    }

    // the weather on its own navy chip, legible over any hour of the sky.
    Rectangle {
        visible: Svc.Weather.available
        width: weatherRow.implicitWidth + 28 * clock.s
        height: weatherRow.implicitHeight + 12 * clock.s
        radius: height / 2
        color: Qt.alpha(Theme.navy, 0.55)

        Row {
            id: weatherRow
            anchors.centerIn: parent
            spacing: 8 * clock.s

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 9 * clock.s
                height: width
                radius: width / 2
                color: Svc.Weather.isDay ? Theme.coral : Theme.lavender
            }
            Text {
                // the daemon sends "28°C"; the single ℃/℉ glyph after a thin space sets
                // tight where the face's free-standing degree sign leaves a gap.
                text: Svc.Weather.temp.replace(/\s*°\s*C\s*$/, "\u2009\u2103").replace(/\s*°\s*F\s*$/, "\u2009\u2109")
                    + (Svc.Weather.condition.length > 0 ? "  ·  " + Svc.Weather.condition : "")
                color: Theme.chrome
                font.family: Theme.font
                font.pixelSize: Math.round(Theme.fBody * clock.s)
                font.weight: Font.Medium
            }
        }
    }
}
