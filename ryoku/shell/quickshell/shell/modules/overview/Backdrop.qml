pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import "Singletons"
import shell.services as Svc

/**
 * The overview's ground: the wallpaper, blurred and dimmed, faded in with the
 * zoom so the workspace cards float over the desktop's own picture instead of
 * over a blurred copy of its windows. A click on bare backdrop dismisses. The
 * picture is decoded small: the blur hides the resolution and the GPU only ever
 * filters a fraction of the screen.
 */
Item {
    id: root

    property real reveal: 0
    signal dismissed()

    readonly property bool hasWallpaper: Config.wallpaper.length > 0 && pic.status === Image.Ready

    Rectangle {
        anchors.fill: parent
        color: Theme.cardBot
        opacity: root.reveal
    }

    Image {
        id: pic
        anchors.fill: parent
        source: Config.wallpaper
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
        smooth: true
        sourceSize.width: Math.max(1, Math.round(root.width / 4))
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: pic
        visible: root.hasWallpaper
        opacity: root.reveal
        autoPaddingEnabled: false
        blurEnabled: !Svc.Perf.blurDisabled
        blur: 1
        blurMax: 32
        brightness: -0.18
        saturation: -0.1
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.shadow
        opacity: 0.22 * root.reveal
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.dismissed()
    }
}
