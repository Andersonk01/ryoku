pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Widgets
import "Singletons"
import Ryoku.Ui.Singletons

/**
 * One workspace as a card in the overview's carousel: the wallpaper with every
 * window at its real place, so at the start of the open zoom the card is the
 * screen itself and shrinks from it. The card in the centre is the focused one:
 * its windows answer the pointer and a click on bare wallpaper enters it. A side
 * card is dimmed and a click brings it to the centre. The trailing card (wsId
 * -1) opens a fresh workspace.
 */
Item {
    id: cell

    property real s: 1
    property var ov: null
    property int wsId: -1
    property int idx: 0
    property bool isAdd: false
    property real radius: 0
    // 1 for the card at the centre of the carousel, falling to 0 one card away.
    property real nearness: 0

    readonly property bool centred: cell.nearness > 0.5
    readonly property int targetWs: cell.isAdd ? (cell.ov ? cell.ov.newWsId : 0) : cell.wsId
    readonly property bool hot: !!cell.ov && cell.ov.dragging
        && cell.ov.dragTargetWs === cell.targetWs && cell.ov.dragTargetWs !== cell.ov.dragSrcWs
    readonly property var layout: (cell.ov && !cell.isAdd) ? cell.ov.windowCards(cell.wsId) : ({ cards: [] })

    ClippingRectangle {
        id: face
        anchors.fill: parent
        radius: cell.radius
        color: cell.isAdd ? Qt.alpha(Theme.cardTop, 0.55) : Theme.cardBot

        Image {
            anchors.fill: parent
            visible: !cell.isAdd && Config.wallpaper.length > 0
            source: Config.wallpaper
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
            smooth: true
            sourceSize.width: cell.ov ? Math.round(cell.ov.width) : 1920
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (!cell.ov)
                    return;
                if (!cell.centred)
                    cell.ov.select(cell.idx);
                else if (cell.isAdd)
                    cell.ov.createAndEnterWs(cell.ov.newWsId);
                else
                    cell.ov.switchWs(cell.wsId);
            }
        }

        Repeater {
            model: cell.layout.cards.length
            delegate: WindowTile {
                required property int index
                readonly property var entry: cell.layout.cards[index] || ({ fx: 0, fy: 0, fw: 0, fh: 0 })
                x: entry.fx * face.width
                y: entry.fy * face.height
                width: Math.max(20 * cell.s, entry.fw * face.width)
                height: Math.max(16 * cell.s, entry.fh * face.height)
                s: cell.s
                ov: cell.ov
                wsId: cell.wsId
                win: entry
                interactive: cell.centred && !!cell.ov && cell.ov.reveal > 0.98
                radius: Theme.tileRadius * cell.s
            }
        }

        // the add card's mark: a drawn plus on a disc that inverts to the bone
        // plate when a dragged window would land here.
        Rectangle {
            id: addMark
            readonly property color ink: cell.hot ? Theme.inkOnPlate : Theme.bright
            anchors.centerIn: parent
            visible: cell.isAdd
            width: Tokens.s7 * 1.5 * cell.s
            height: width
            radius: width / 2
            color: cell.hot ? Theme.plate : Qt.alpha(Theme.bright, 0.08)
            border.width: 1
            border.color: cell.hot ? Theme.plate : Theme.lineStrong
            Behavior on color { ColorAnimation { duration: Motion.highlight } }

            Rectangle { anchors.centerIn: parent; width: addMark.width * 0.36; height: 2 * cell.s; radius: height / 2; color: addMark.ink }
            Rectangle { anchors.centerIn: parent; width: 2 * cell.s; height: addMark.width * 0.36; radius: width / 2; color: addMark.ink }
        }

    }

    // Outside the clip on purpose: whatever changes per frame (the dimming as the
    // carousel glides, the fade with the zoom) stays off the clipped layer, which
    // is then drawn once per open.
    Text {
        anchors.centerIn: parent
        visible: !cell.isAdd && cell.layout.cards.length === 0
        text: I18n.tr("Empty workspace")
        color: Theme.subtle
        font.family: Theme.font
        font.pixelSize: Tokens.fBody * cell.s
        opacity: cell.ov ? cell.ov.reveal : 1
    }

    // side cards sink back so the centred one reads as the subject.
    Rectangle {
        anchors.fill: parent
        radius: cell.radius
        color: Theme.shadow
        opacity: 0.45 * (1 - cell.nearness)
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -1
        radius: cell.radius + 1
        color: "transparent"
        border.width: cell.hot ? 2 * cell.s : 1
        border.color: cell.hot ? Theme.ring : Theme.line
        opacity: cell.ov ? cell.ov.reveal : 1
        Behavior on border.color { ColorAnimation { duration: Motion.highlight } }
    }
}
