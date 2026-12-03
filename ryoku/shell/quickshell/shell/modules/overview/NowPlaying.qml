pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import Quickshell.Widgets
import "Singletons"
import Ryoku.Ui.Singletons
import shell.services as Svc

/**
 * The record on the sleeve: cover, title and artist, a progress line and the
 * play/pause button, for the player the shell already follows (Svc.Media). A
 * player that sends no cover gets a plain media mark, never something that could
 * pass for album art. Hidden when the player has no track.
 */
Row {
    id: np

    property real s: 1
    property bool live: false
    property color ink: Theme.ink
    property color inkSoft: Theme.inkSoft

    readonly property var player: Svc.Media.player
    readonly property real pos: np.player ? np.player.position : 0
    readonly property real len: np.player ? np.player.length : 0

    visible: Svc.Media.present
    spacing: 16 * np.s

    function clock(t) {
        var v = Math.max(0, Math.floor(t));
        var h = Math.floor(v / 3600), m = Math.floor(v / 60) % 60, sec = String(v % 60).padStart(2, "0");
        return h > 0 ? h + ":" + String(m).padStart(2, "0") + ":" + sec : m + ":" + sec;
    }

    // MPRIS does not signal position while playing; ask once a second while seen.
    Timer {
        interval: 1000
        repeat: true
        running: np.live && np.visible && !!np.player && np.player.isPlaying
        onTriggered: np.player.positionChanged()
    }

    Item {
        width: 56 * np.s
        height: width

        Rectangle {
            visible: Daylight.sunUp
            x: -Daylight.sunSide * 4 * np.s
            y: 4 * np.s
            width: parent.width
            height: parent.height
            radius: Theme.tileRadius * np.s
            color: Theme.shadowInk
        }

        ClippingRectangle {
            anchors.fill: parent
            radius: Theme.tileRadius * np.s
            color: Theme.navy

            Row {
                visible: cover.status !== Image.Ready
                anchors.centerIn: parent
                spacing: 4 * np.s
                Repeater {
                    model: [0.45, 0.8, 0.6]
                    delegate: Rectangle {
                        required property var modelData
                        anchors.bottom: parent.bottom
                        width: 5 * np.s
                        height: 22 * np.s * modelData
                        radius: width / 2
                        color: Theme.chrome
                    }
                }
            }
            Image {
                id: cover
                anchors.fill: parent
                source: np.player ? (np.player.trackArtUrl || "") : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                sourceSize.width: 112
            }
        }
    }

    Column {
        id: credits
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5 * np.s
        width: 280 * np.s

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: np.player ? ((np.player.trackTitle || "") + (np.player.trackArtist ? "  —  " + np.player.trackArtist : "")) : ""
            color: np.ink
            font.family: Theme.font
            font.pixelSize: Math.round(Theme.fBody * np.s)
            font.weight: Font.Medium
        }
        Row {
            id: progress
            visible: np.len > 0
            spacing: 8 * np.s
            Text {
                id: pausedText
                visible: !!np.player && !np.player.isPlaying
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.tr("Paused")
                color: np.inkSoft
                font.family: Theme.font
                font.pixelSize: Math.round(Theme.fSmall * np.s)
                font.weight: Font.Medium
            }
            Text {
                id: posText
                anchors.verticalCenter: parent.verticalCenter
                text: np.clock(np.pos)
                color: np.inkSoft
                font.family: Theme.display
                font.pixelSize: Math.round(Theme.fMicro * np.s)
            }
            // the line takes whatever the times and the state word leave.
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(40 * np.s, credits.width - posText.width - lenText.width
                    - (pausedText.visible ? pausedText.width + progress.spacing : 0) - 2 * progress.spacing)
                height: Math.max(2, 2.5 * np.s)
                radius: height / 2
                color: Qt.alpha(np.ink, 0.16)
                Rectangle {
                    width: parent.width * (np.len > 0 ? Math.min(1, np.pos / np.len) : 0)
                    height: parent.height
                    radius: parent.radius
                    color: np.ink
                }
            }
            Text {
                id: lenText
                anchors.verticalCenter: parent.verticalCenter
                text: np.clock(np.len)
                color: np.inkSoft
                font.family: Theme.display
                font.pixelSize: Math.round(Theme.fMicro * np.s)
            }
        }
    }

    Rectangle {
        id: button
        anchors.verticalCenter: parent.verticalCenter
        width: 46 * np.s
        height: width
        radius: width / 2
        color: press.containsMouse ? Theme.coral : Theme.navy
        Behavior on color { ColorAnimation { duration: Motion.highlight } }

        Row {
            anchors.centerIn: parent
            spacing: 4 * np.s
            visible: !!np.player && np.player.isPlaying
            Repeater {
                model: 2
                delegate: Rectangle { width: 4 * np.s; height: 14 * np.s; radius: 1.5 * np.s; color: Theme.chrome }
            }
        }
        Shape {
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: 2 * np.s
            width: 14 * np.s
            height: 16 * np.s
            visible: !(np.player && np.player.isPlaying)
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: Theme.chrome
                strokeColor: "transparent"
                startX: 0; startY: 0
                PathLine { x: 14 * np.s; y: 8 * np.s }
                PathLine { x: 0; y: 16 * np.s }
                PathLine { x: 0; y: 0 }
            }
        }

        MouseArea {
            id: press
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Svc.Media.toggle()
        }
    }
}
