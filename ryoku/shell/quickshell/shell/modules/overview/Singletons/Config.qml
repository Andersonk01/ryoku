pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The overview's two outside inputs: the current wallpaper, so a workspace card
// can show the real desktop behind its windows, and the shell's font scale, which
// the surface folds into its size unit. Read only; the overview never writes.
Singleton {
    property alias fontScale: adapter.fontScale

    // The daemon writes the wallpaper's absolute path (+ newline) to
    // ~/.local/state/ryoku-wallpaper on every change. A cell renders it as a still
    // Image, so a live (video) wallpaper has no frame to decode: it reads as no
    // backdrop and the cell keeps its flat fill, matching Session.wallIsVideo.
    property string wallpaper: {
        var t = wallFile.text().trim();
        if (t.length === 0) return "";
        var p = t.toLowerCase();
        if (p.endsWith(".mp4") || p.endsWith(".webm") || p.endsWith(".mkv") || p.endsWith(".mov")) return "";
        return "file://" + t;
    }
    FileView {
        id: wallFile
        path: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/ryoku-wallpaper"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
    }

    FileView {
        path: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/ryoku/shell.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        JsonAdapter {
            id: adapter
            property real fontScale: 1.0
        }
    }
}
