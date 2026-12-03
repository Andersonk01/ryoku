pragma Singleton
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons

// What each workspace held the last time it was on screen, so a workspace whose
// windows changed while you were elsewhere can hold a glow until you look at it.
// The workspace on screen is always being seen; a workspace never seen since the
// shell started has nothing to compare and never glows.
Singleton {
    id: root

    property var marks: ({})

    function signature(wsId) {
        var ids = [];
        var wins = Wm.windows;
        for (var i = 0; i < wins.length; i++)
            if (wins[i] && wins[i].workspace === String(wsId))
                ids.push(String(wins[i].id));
        ids.sort();
        return ids.join(",");
    }
    function markSeen(wsId) {
        var key = String(wsId);
        var sig = root.signature(wsId);
        if (root.marks[key] === sig)
            return;
        var next = Object.assign({}, root.marks);
        next[key] = sig;
        root.marks = next;
    }
    function changed(wsId) {
        var key = String(wsId);
        return root.marks[key] !== undefined && root.marks[key] !== root.signature(wsId);
    }

    readonly property var onScreen: Wm.focusedWorkspace
    onOnScreenChanged: if (root.onScreen) root.markSeen(root.onScreen.name)
    Connections {
        target: Wm
        function onWindowsChanged() {
            if (root.onScreen)
                root.markSeen(root.onScreen.name);
        }
    }
    Component.onCompleted: if (root.onScreen) root.markSeen(root.onScreen.name)
}
