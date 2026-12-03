pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Widgets
import "Singletons"
import Ryoku.Ui.Singletons
import shell.services as Svc

/**
 * One workspace in the strip along the top: a small map of the wallpaper with a
 * rounded block and app icon per window. It is drawn, not captured, so the strip
 * costs nothing per open. The selected thumbnail is ringed in the accent and the
 * workspace on screen carries a dot. A click brings it to the carousel's centre,
 * a second click enters it; a window dragged onto it moves there.
 */
Item {
    id: thumb

    property real s: 1
    property var ov: null
    property int wsId: -1
    property int idx: 0
    property bool isAdd: false

    readonly property int targetWs: thumb.isAdd ? (thumb.ov ? thumb.ov.newWsId : 0) : thumb.wsId
    readonly property bool selected: !!thumb.ov && thumb.ov.selected === thumb.idx
    readonly property bool active: !!thumb.ov && !thumb.isAdd && thumb.wsId === thumb.ov.activeWsId
    readonly property bool hot: !!thumb.ov && thumb.ov.dragging
        && thumb.ov.dragTargetWs === thumb.targetWs && thumb.ov.dragTargetWs !== thumb.ov.dragSrcWs
    readonly property var layout: (thumb.ov && !thumb.isAdd) ? thumb.ov.windowCards(thumb.wsId) : ({ cards: [] })

    scale: (area.containsMouse || thumb.hot) ? 1.04 : 1
    Behavior on scale { NumberAnimation { duration: Motion.fast; easing.type: Motion.easeStandard } }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -Tokens.s1 * thumb.s
        radius: Theme.thumbRadius * thumb.s + Tokens.s1 * thumb.s
        color: "transparent"
        border.width: 2 * thumb.s
        border.color: Theme.ring
        opacity: (thumb.selected || thumb.hot) ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Motion.fast } }
    }

    ClippingRectangle {
        id: face
        anchors.fill: parent
        radius: Theme.thumbRadius * thumb.s
        color: thumb.isAdd ? Qt.alpha(Theme.cardTop, 0.55) : Theme.cardBot
        border.width: 1
        border.color: area.containsMouse ? Theme.lineStrong : Theme.line

        Image {
            anchors.fill: parent
            visible: !thumb.isAdd && Config.wallpaper.length > 0
            source: Config.wallpaper
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
            smooth: true
            sourceSize.width: Math.round(thumb.width * 2)
        }

        Repeater {
            model: thumb.layout.cards.length
            delegate: Rectangle {
                id: block
                required property int index
                readonly property var modelData: thumb.layout.cards[block.index] || ({ fx: 0, fy: 0, fw: 0, fh: 0 })
                x: modelData.fx * face.width
                y: modelData.fy * face.height
                width: Math.max(6 * thumb.s, modelData.fw * face.width)
                height: Math.max(5 * thumb.s, modelData.fh * face.height)
                radius: Math.min(4 * thumb.s, width / 4)
                color: Qt.alpha(Theme.tileBg, 0.88)
                border.width: 1
                border.color: Theme.line

                IconImage {
                    anchors.centerIn: parent
                    implicitSize: Math.max(10 * thumb.s, Math.min(22 * thumb.s, Math.min(block.width, block.height) * 0.55))
                    source: {
                        var c = block.modelData.cls || "";
                        var e = c ? DesktopEntries.heuristicLookup(c) : null;
                        var p = (e && e.icon) ? Svc.Icons.path(e.icon, true) : "";
                        if (!p && c)
                            p = Svc.Icons.path(c, true);
                        return p;
                    }
                }
            }
        }

        Item {
            anchors.fill: parent
            visible: thumb.isAdd
            Rectangle { anchors.centerIn: parent; width: Tokens.s4 * thumb.s; height: 2 * thumb.s; radius: height / 2; color: thumb.hot ? Theme.ring : Theme.subtle }
            Rectangle { anchors.centerIn: parent; width: 2 * thumb.s; height: Tokens.s4 * thumb.s; radius: width / 2; color: thumb.hot ? Theme.ring : Theme.subtle }
        }
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        anchors.topMargin: Tokens.s2 * thumb.s
        width: 6 * thumb.s
        height: width
        radius: width / 2
        color: Theme.ring
        visible: thumb.active
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (!thumb.ov)
                return;
            if (!thumb.selected)
                thumb.ov.select(thumb.idx);
            else if (thumb.isAdd)
                thumb.ov.createAndEnterWs(thumb.ov.newWsId);
            else
                thumb.ov.switchWs(thumb.wsId);
        }
    }
}
