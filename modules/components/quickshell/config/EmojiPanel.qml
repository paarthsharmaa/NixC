pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import "services"

// A searchable Unicode picker using the same bottom sheet as clipboard history.
Scope {
    id: root

    required property ShellScreen targetScreen
    property bool open: false
    property bool catalogReady: false
    property var entries: []
    property string query: ""
    property string prevWindow: ""
    property var prevWorkspace: null

    readonly property var filtered: {
        const q = root.query.trim().toLowerCase()
        if (q === "") return root.entries
        return root.entries.filter(e => e.name.toLowerCase().includes(q) || e.group.toLowerCase().includes(q))
    }

    Process {
        id: catalogProc
        command: ["cat", "/etc/xdg/quickshell/emoji.json"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.entries = JSON.parse(this.text)
                    root.catalogReady = true
                } catch (e) {
                    console.warn("Could not load emoji catalog:", e)
                }
            }
        }
    }

    function copy(emoji: string): void {
        if (emoji === "") return
        Quickshell.execDetached(["wl-copy", "--type", "text/plain;charset=utf-8", emoji])
        root.open = false
    }

    onOpenChanged: {
        if (open) {
            root.prevWindow = Hyprland.activeWindow?.address ?? ""
            root.prevWorkspace = Hyprland.focusedWorkspace
            root.query = ""
            if (!root.catalogReady && !catalogProc.running) catalogProc.running = true
        } else if (root.prevWindow !== "") {
            const addr = root.prevWindow
            const workspace = root.prevWorkspace
            root.prevWindow = ""
            root.prevWorkspace = null
            Qt.callLater(() => {
                if (Hyprland.focusedWorkspace === workspace)
                    Hyprland.dispatch("focuswindow address:" + addr)
            })
        }
    }

    LazyLoader {
        active: root.open

        PanelWindow {
            id: win

            screen: root.targetScreen
            anchors.bottom: true
            implicitWidth: 760 + 2 * shape.fillet
            implicitHeight: 430
            color: "transparent"

            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "quickshell:emoji"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

            HyprlandFocusGrab {
                windows: [win]
                active: true
                onCleared: root.open = false
            }

            NotchShape {
                id: shape
                edge: "bottom"
                bodyWidth: 760
                bodyHeight: win.height
                radius: 28
                fillet: 14
                color: Settings.notchColor === "black" ? "#000000" : Colors.background
            }

            Region { id: sheetMask; item: sheet }
            mask: sheetMask

            Item {
                id: sheet
                x: shape.fillet
                width: 760
                height: parent.height

                FocusScope {
                    anchors { fill: parent; margins: 18 }
                    focus: true

                    Rectangle {
                        id: searchBox
                        anchors { top: parent.top; left: parent.left; right: parent.right }
                        height: 48
                        radius: 14
                        color: Colors.color0
                        border.width: search.activeFocus ? 1 : 0
                        border.color: Colors.color8

                        TextInput {
                            id: search
                            anchors { fill: parent; leftMargin: 18; rightMargin: 18 }
                            verticalAlignment: TextInput.AlignVCenter
                            color: Colors.foreground
                            selectionColor: Colors.color8
                            clip: true
                            font.pixelSize: 16
                            font.family: "JetBrainsMono Nerd Font"
                            focus: true
                            Component.onCompleted: forceActiveFocus()

                            onTextChanged: { root.query = text; grid.currentIndex = 0 }
                            Keys.onEscapePressed: ev => { root.open = false; ev.accepted = true }
                            Keys.onReturnPressed: ev => { root.copy(grid.currentEmoji); ev.accepted = true }
                            Keys.onEnterPressed: ev => { root.copy(grid.currentEmoji); ev.accepted = true }
                            Keys.onDownPressed: ev => {
                                grid.currentIndex = Math.min(grid.count - 1, grid.currentIndex + 7)
                                ev.accepted = true
                            }
                            Keys.onUpPressed: ev => {
                                grid.currentIndex = Math.max(0, grid.currentIndex - 7)
                                ev.accepted = true
                            }
                            Keys.onPressed: ev => {
                                if (ev.key === Qt.Key_Right) {
                                    grid.currentIndex = Math.min(grid.count - 1, grid.currentIndex + 1)
                                    ev.accepted = true
                                } else if (ev.key === Qt.Key_Left) {
                                    grid.currentIndex = Math.max(0, grid.currentIndex - 1)
                                    ev.accepted = true
                                }
                            }

                            Text {
                                visible: search.text.length === 0
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Search emoji…"
                                color: Colors.color8
                                font: search.font
                            }
                        }
                    }

                    Text {
                        id: hint
                        anchors { top: searchBox.bottom; topMargin: 10; left: parent.left }
                        text: root.filtered.length + " emoji · enter copy · esc close"
                        color: Colors.color8
                        font.pixelSize: 12
                        font.family: "JetBrainsMono Nerd Font"
                    }

                    GridView {
                        id: grid
                        anchors { top: hint.bottom; topMargin: 10; left: parent.left; right: parent.right; bottom: parent.bottom }
                        cellWidth: width / 7
                        cellHeight: 96
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        highlightMoveDuration: 0
                        model: root.filtered

                        readonly property string currentEmoji:
                            root.filtered[currentIndex]?.emoji ?? ""

                        delegate: Rectangle {
                            id: tile
                            required property var modelData
                            required property int index

                            width: grid.cellWidth - 4
                            height: grid.cellHeight - 4
                            radius: 14
                            color: tile.index === grid.currentIndex || hover.containsMouse
                                ? Colors.color0 : "transparent"

                            Text {
                                anchors { top: parent.top; topMargin: 7; horizontalCenter: parent.horizontalCenter }
                                text: tile.modelData.emoji
                                font.family: "Noto Color Emoji"
                                font.pixelSize: 35
                            }

                            Text {
                                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; bottomMargin: 7 }
                                text: tile.modelData.name
                                textFormat: Text.PlainText
                                horizontalAlignment: Text.AlignHCenter
                                maximumLineCount: 2
                                elide: Text.ElideRight
                                color: Colors.foreground
                                font.pixelSize: 11
                                font.family: "JetBrainsMono Nerd Font"
                            }

                            MouseArea {
                                id: hover
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: root.copy(tile.modelData.emoji)
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: grid.count === 0
                            text: root.catalogReady ? "No matches" : "Loading emoji…"
                            color: Colors.color8
                            font.pixelSize: 14
                            font.family: "JetBrainsMono Nerd Font"
                        }
                    }
                }
            }
        }
    }
}
