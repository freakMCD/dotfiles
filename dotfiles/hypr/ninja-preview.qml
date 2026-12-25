// Click-through live preview of the game, top right.
// Toggled from hyprland.lua (Super+P).
import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
    id: root

    readonly property real size: 0.3      // fraction of the screen
    readonly property real alpha: 0.5
    readonly property int fps: 5          // lower = less GPU use

    // Zoom into one part of the game. 1 = show all of it
    readonly property real zoom: 1.5
    readonly property real focusX: 0.58   // 0 = left, 1 = right
    readonly property real focusY: 0.5    // 0 = top,  1 = bottom

    readonly property string appId: "ninja" // from `firefox --name ninja`

    readonly property var game:
        ToplevelManager.toplevels.values.find(w => w.appId === appId) ?? null

    LazyLoader {
        // Hide it while the game itself has focus
        active: root.game !== null && !root.game.activated

        PanelWindow {
            screen: Quickshell.screens[0]
            anchors { top: true; right: true }
            implicitWidth: screen.width * root.size
            implicitHeight: screen.height * root.size

            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "ninja-preview"
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            mask: Region {}               // clicks go to the window below

            Item {
                id: frame
                anchors { top: parent.top; right: parent.right }
                width: view.width / root.zoom
                height: view.height / root.zoom
                clip: true

                ScreencopyView {
                    id: view
                    // Center on the focus point, without going past the edges
                    x: Math.min(0, Math.max(frame.width - width, frame.width / 2 - root.focusX * width))
                    y: Math.min(0, Math.max(frame.height - height, frame.height / 2 - root.focusY * height))
                    constraintSize: Qt.size(frame.parent.width * root.zoom, frame.parent.height * root.zoom)
                    captureSource: root.game
                    opacity: root.alpha
                }
            }

            // Ask for a new picture `fps` times a second...
            Timer {
                interval: 1000 / root.fps
                running: view.hasContent
                repeat: true
                onTriggered: {
                    view.captureFrame();
                    nudge.restart();
                }
            }

            // ...then redraw one invisible pixel: Hyprland only delivers the
            // picture when something on the screen changes.
            Timer {
                id: nudge
                interval: 15
                onTriggered: pixel.odd = !pixel.odd
            }

            Rectangle {
                id: pixel
                property bool odd: false
                width: 1
                height: 1
                color: odd ? "#01000000" : "#02000000"
            }
        }
    }
}
