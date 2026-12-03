pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Widgets
import "Singletons"
import Ryoku.Ui.Singletons
import shell.services as Svc

/**
 * A workspace's caption, hanging below the horizon under its card: the number in
 * Michroma, a chip per app open there, and the window count. Under the centred
 * card a second line names the app and the window in focus. Set at one size for
 * every card, so the row reads as a list even while the cards change scale.
 */
Item {
    id: label

    property real s: 1
    property var ov: null
    property int wsId: -1
    property bool isAdd: false
    property real nearness: 0
    property color ink: Theme.ink
    property color inkSoft: Theme.inkSoft

    readonly property var cards: (label.ov && !label.isAdd) ? label.ov.windowCards(label.wsId).cards : []
    readonly property int position: label.ov ? (((label.wsId - 1) % label.ov.perDesktop) + 1) : label.wsId
    readonly property var apps: {
        var seen = ({}), out = [];
        for (var i = 0; i < label.cards.length && out.length < 5; i++) {
            var c = label.cards[i].cls;
            if (!c || seen[c])
                continue;
            seen[c] = true;
            var e = DesktopEntries.heuristicLookup(c);
            out.push({ cls: c, name: (e && e.name) ? e.name : c, icon: (e && e.icon) ? Svc.Icons.path(e.icon, true) : Svc.Icons.path(c, true) });
        }
        return out;
    }
    readonly property var focused: {
        var f = Wm.focusedWindow;
        for (var i = 0; i < label.cards.length; i++)
            if (f && label.cards[i].addr === f.id)
                return label.cards[i];
        return label.cards.length > 0 ? label.cards[0] : null;
    }
    readonly property string focusedApp: {
        if (!label.focused)
            return "";
        var e = DesktopEntries.heuristicLookup(label.focused.cls);
        return ((e && e.name) ? e.name : label.focused.cls).toUpperCase();
    }

    // as many app chips as fit beside the number without reaching the count.
    readonly property int maxChips: Math.max(1, Math.floor((label.width - 130 * label.s) / (38 * label.s)))

    height: 64 * label.s

    Row {
        id: head
        spacing: 10 * label.s
        visible: !label.isAdd

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: String(label.position)
            color: label.ink
            font.family: Theme.display
            font.pixelSize: Math.round(Theme.fNum * label.s)
        }

        Repeater {
            model: label.apps.slice(0, label.maxChips)
            delegate: Rectangle {
                id: chip
                required property var modelData
                anchors.verticalCenter: parent.verticalCenter
                width: 28 * label.s
                height: width
                radius: width / 2
                color: Theme.chrome
                border.width: 1
                border.color: Qt.alpha(Theme.navy, 0.12)

                IconImage {
                    anchors.centerIn: parent
                    implicitSize: 17 * label.s
                    source: chip.modelData.icon
                }
            }
        }
    }

    Text {
        visible: !label.isAdd
        anchors.right: parent.right
        anchors.verticalCenter: head.verticalCenter
        text: label.cards.length === 1 ? I18n.tr("1 window") : I18n.tr("%1 windows").arg(label.cards.length)
        color: label.inkSoft
        font.family: Theme.font
        font.pixelSize: Math.round(Theme.fSmall * label.s)
    }

    Text {
        visible: label.isAdd
        text: I18n.tr("New workspace")
        color: label.inkSoft
        font.family: Theme.font
        font.pixelSize: Math.round(Theme.fSmall * label.s)
    }

    Row {
        visible: !label.isAdd && !!label.focused
        anchors.top: head.bottom
        anchors.topMargin: 10 * label.s
        spacing: 12 * label.s
        opacity: Math.max(0, label.nearness * 2 - 1)

        Text {
            anchors.baseline: title.baseline
            text: label.focusedApp
            color: label.inkSoft
            font.family: Theme.display
            font.pixelSize: Math.round(Theme.fMicro * label.s)
            font.letterSpacing: Theme.trackMicro * label.s
        }
        Text {
            id: title
            width: Math.min(implicitWidth, label.width - 140 * label.s)
            elide: Text.ElideRight
            text: label.focused ? label.focused.title : ""
            color: label.ink
            font.family: Theme.font
            font.pixelSize: Math.round(Theme.fBody * label.s)
            font.weight: Font.Medium
        }
    }
}
