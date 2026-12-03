pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Quickshell
import Quickshell.Widgets
import "Singletons"
import Ryoku.Ui.Singletons

/**
 * One workspace as a postcard standing on the horizon: the wallpaper with every
 * window at its real place inside a chrome frame, casting a hard shadow on the sea.
 * At the start of the open zoom the card is the screen itself and shrinks from it.
 * Only the centred card is lit by the sun's coral rim; its windows answer the
 * pointer and a click on bare wallpaper enters it. A side card dims and a click
 * brings it to the centre. A workspace whose windows changed while you were
 * elsewhere holds an aqua glow until you look at it. The trailing card (wsId -1)
 * opens a fresh workspace.
 *
 * The card is laid out once at the carousel's large size and scaled by the
 * overview; whatever changes per frame stays outside the clip.
 */
Item {
    id: cell

    property real s: 1
    property var ov: null
    property int wsId: -1
    property int idx: 0
    property bool isAdd: false
    property real radius: 0
    // 1 for the card at the centre of the row, falling to 0 one card away.
    property real nearness: 0

    readonly property real reveal: cell.ov ? cell.ov.reveal : 1
    readonly property bool centred: cell.nearness > 0.5
    readonly property bool onScreen: !!cell.ov && !cell.isAdd && cell.wsId === cell.ov.activeWsId
    readonly property int targetWs: cell.isAdd ? (cell.ov ? cell.ov.newWsId : 0) : cell.wsId
    readonly property bool hot: !!cell.ov && cell.ov.dragging
        && cell.ov.dragTargetWs === cell.targetWs && cell.ov.dragTargetWs !== cell.ov.dragSrcWs
    readonly property bool changed: !cell.isAdd && !cell.onScreen && Seen.changed(cell.wsId)
    // the windows to draw: live, except while a rearrangement settles, when the
    // card keeps the picture it had so nothing flickers as windows change places.
    readonly property var liveLayout: (cell.ov && !cell.isAdd) ? cell.ov.windowCards(cell.wsId) : ({ cards: [] })
    property var frozenLayout: ({ cards: [] })
    readonly property var layout: (cell.ov && cell.ov.freeze) ? cell.frozenLayout : cell.liveLayout
    Connections {
        target: cell.ov
        function onSnapshot() { cell.frozenLayout = cell.liveLayout; }
    }

    // where the sun stands: -1 low on the left (morning), 0 overhead, 1 low on the
    // right (evening). Shadows fall to the other side, long when it is low and
    // short at noon, and there are none once it has set.
    readonly property real sunSide: Daylight.sunSide
    readonly property real sunLow: 1 - Math.sin(Math.PI * Daylight.sunT)
    readonly property real shadowLen: cell.height * (0.1 + 0.22 * cell.sunLow)
    readonly property real shadowSkew: -cell.sunSide * cell.shadowLen * 1.2

    // the hard shadow the postcard casts on the sea, away from the sun.
    Shape {
        visible: !cell.isAdd && Daylight.sunUp
        opacity: cell.reveal
        x: 0
        y: cell.height
        width: cell.width
        height: cell.shadowLen
        ShapePath {
            fillColor: Theme.shadowInk
            strokeColor: "transparent"
            startX: 0; startY: 0
            PathLine { x: cell.width; y: 0 }
            PathLine { x: cell.width + cell.shadowSkew; y: cell.shadowLen }
            PathLine { x: cell.shadowSkew; y: cell.shadowLen }
            PathLine { x: 0; y: 0 }
        }
    }

    // the sun's rim light, on the side the sun stands: the one mark of selection.
    RectangularShadow {
        anchors.fill: face
        radius: cell.radius
        blur: 54 * cell.s
        spread: 2 * cell.s
        offset: Qt.vector2d((Daylight.sunUp ? cell.sunSide * 10 : 0) * cell.s, -8 * cell.s)
        color: Qt.alpha(cell.hot ? Theme.chrome : Theme.coral, 0.9)
        opacity: Math.max(cell.nearness, cell.hot ? 1 : 0) * cell.reveal
        // the add card is see-through, so the glow would fill it; it lights its
        // dashed outline instead.
        visible: !cell.isAdd && opacity > 0.01
    }

    // the postcard's chrome frame, grown in with the zoom so the full-screen start
    // is the bare screen.
    Rectangle {
        visible: !cell.isAdd
        anchors.fill: face
        anchors.margins: -Theme.frame * cell.s
        radius: cell.radius + Theme.frame * cell.s
        color: Theme.chrome
        opacity: cell.reveal
        border.width: (cell.centred || cell.hot) ? 2 * cell.s : 0
        border.color: Theme.peach
    }

    ClippingRectangle {
        id: face
        anchors.fill: parent
        radius: cell.radius
        color: cell.isAdd ? "transparent" : Theme.cardBot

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

        // bare wallpaper: a click selects or enters; a press held still, or a drag,
        // lifts the whole workspace to rearrange the row.
        MouseArea {
            id: faceArea
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: faceArea.carrying ? Qt.ClosedHandCursor : Qt.PointingHandCursor
            preventStealing: true
            property real downX: 0
            property real downY: 0
            property bool carrying: false
            property bool lifted: false

            function lift(x, y) {
                if (!cell.ov || cell.isAdd)
                    return;
                var p = faceArea.mapToItem(cell.ov, x, y);
                faceArea.carrying = cell.ov.beginArrange(cell.idx, p.x);
                faceArea.lifted = faceArea.lifted || faceArea.carrying;
            }
            Timer {
                id: faceHold
                interval: Motion.hold
                onTriggered: faceArea.lift(faceArea.downX, faceArea.downY)
            }

            onPressed: (m) => {
                faceArea.downX = m.x;
                faceArea.downY = m.y;
                faceArea.carrying = false;
                faceArea.lifted = false;
                if (m.button === Qt.LeftButton)
                    faceHold.restart();
            }
            onPositionChanged: (m) => {
                if (!(faceArea.pressedButtons & Qt.LeftButton) || !cell.ov)
                    return;
                if (!faceArea.carrying && Math.abs(m.x - faceArea.downX) + Math.abs(m.y - faceArea.downY) > 7 * cell.s) {
                    faceHold.stop();
                    faceArea.lift(m.x, m.y);
                }
                if (faceArea.carrying)
                    cell.ov.moveArrange(faceArea.mapToItem(cell.ov, m.x, m.y).x);
            }
            onReleased: {
                faceHold.stop();
                if (faceArea.carrying) {
                    faceArea.carrying = false;
                    cell.ov.dropArrange();
                }
            }
            onCanceled: {
                faceHold.stop();
                if (faceArea.carrying) {
                    faceArea.carrying = false;
                    cell.ov.cancelArrange();
                }
            }
            onClicked: {
                if (!cell.ov || faceArea.lifted || cell.ov.arranging || cell.ov.freeze)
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
                idx: cell.idx
                win: entry
                interactive: cell.centred && !!cell.ov && cell.ov.reveal > 0.98
                radius: Theme.tileRadius * cell.s
            }
        }
    }

    // the add card: a dashed postcard outline and a drawn plus.
    Shape {
        visible: cell.isAdd
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: (cell.hot || cell.centred) ? Theme.chrome : Qt.alpha(Theme.chrome, 0.75)
            strokeWidth: (cell.centred ? 3 : 2) * cell.s
            strokeStyle: ShapePath.DashLine
            dashPattern: [4, 3]
            fillColor: (cell.hot || cell.centred) ? Qt.alpha(Theme.chrome, 0.2) : Qt.alpha(Theme.chrome, 0.1)
            PathRectangle {
                x: 1 * cell.s
                y: 1 * cell.s
                width: cell.width - 2 * cell.s
                height: cell.height - 2 * cell.s
                radius: cell.radius
            }
        }
    }
    Item {
        visible: cell.isAdd
        anchors.centerIn: parent
        width: cell.height * 0.22
        height: width
        Rectangle { anchors.centerIn: parent; width: parent.width; height: 3 * cell.s; radius: height / 2; color: Theme.chrome }
        Rectangle { anchors.centerIn: parent; width: 3 * cell.s; height: parent.height; radius: width / 2; color: Theme.chrome }
    }

    Text {
        anchors.centerIn: parent
        visible: !cell.isAdd && cell.layout.cards.length === 0
        text: I18n.tr("Empty workspace")
        color: Theme.subtle
        font.family: Theme.font
        font.pixelSize: Math.round(Theme.fLead * cell.s)
        opacity: cell.reveal
    }

    // side cards sink back under the haze so the sunlit one reads as the subject.
    Rectangle {
        visible: !cell.isAdd
        anchors.fill: parent
        radius: cell.radius
        color: Theme.navy
        opacity: 0.32 * (1 - cell.nearness) * cell.reveal
    }

    // the glow a changed workspace holds until it is seen.
    Item {
        visible: cell.changed
        opacity: cell.reveal
        x: cell.width - width / 2
        y: -height / 2
        width: 22 * cell.s
        height: width

        RectangularShadow {
            anchors.fill: parent
            radius: width / 2
            blur: 18 * cell.s
            color: Theme.aqua
        }
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: Theme.foam
            border.width: 2 * cell.s
            border.color: Theme.aqua
        }
    }
}
