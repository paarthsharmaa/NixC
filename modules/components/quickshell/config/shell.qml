//@ pragma ShellId nixc
//@ pragma CacheDir $BASE/nixc

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import "services"

ShellRoot {
    id: root

    ScreenCorners {}

    readonly property ShellScreen focusedScreen: {
        const name = Hyprland.focusedMonitor?.name
        return Quickshell.screens.find(screen => screen.name === name)
            ?? Quickshell.screens[0] ?? null
    }

    property bool   osdVisible: false
    property string osdType: ""

    Timer {
        id: osdTimer

        interval: 1200

        onTriggered:
            root.osdVisible = false
    }

    Timer {
        id: brightnessRefreshTimer

        interval: 35
        repeat: false

        onTriggered:
            Bright.refresh()
    }

    function showOsd(type: string): void {
        root.osdType = type
        root.osdVisible = true

        osdTimer.restart()
    }

    property string panel: ""

    // First-login fix for the same wlr_seat_keyboard desync Pill.qml's
    // focuswindow dispatch targets (see Pill.qml's HyprlandFocusGrab /
    // preOpenWindowAddress comments) -- at login nothing has
    // requested/released a keyboard grab yet, so that per-close fix never
    // runs, and the first window opened can look focused without actually
    // receiving keystrokes until something re-drives Hyprland's focus path.
    //
    // Uses the same real fix as Pill.qml: an explicit
    // `hyprctl dispatch focuswindow address:...` targeting whatever window
    // Hyprland already considers active, once one exists -- NOT a
    // workspace bounce. A workspace round-trip at login is what used to
    // cause a visible flicker/jump the moment you logged in, on top of
    // being the wrong mechanism for the same reasons described in
    // Pill.qml.
    //
    // NOTE: the per-panel-close refocus lives ONLY in Pill.qml now (its
    // onPanelChanged fires for every path that sets panel back to "",
    // lockscreen included). This file previously ALSO dispatched its own
    // workspace kick whenever leaving the lockscreen, which raced Pill's
    // kick and was the actual cause of "focus, but still can't type until
    // switching workspace and back *again*". There must be exactly one
    // place doing this per transition; this timer only covers the
    // login-only case where there's no panel transition to hook.
    //
    // Instead of a blind fixed delay (which either fires before
    // Hyprland/QS are actually ready on a slow login, or wastes time
    // waiting on a fast one), this polls for Hyprland's IPC data actually
    // being populated (workspaces.length > 0 is a reliable "compositor is
    // up and QS's Hyprland connection is live" signal) and gives up after
    // a few seconds so it always fires exactly once either way.
    property int _loginPollAttempts: 0
    Timer {
        id: loginReadyPoll
        interval: 100; running: true; repeat: true
        onTriggered: {
            root._loginPollAttempts += 1
            let ready = false
            try { ready = Hyprland.workspaces.values.length > 0 } catch (e) { ready = false }
            if (ready || root._loginPollAttempts >= 50) {
                loginReadyPoll.stop()
                loginRefocus.start()
            }
        }
    }
    // Small extra delay after "workspaces populated" before reading
    // activeWindow: workspace data lands slightly before the client's own
    // window/activeWindow data does, on a fresh connection.
    Timer {
        id: loginRefocus
        interval: 150
        onTriggered: {
            const addr = Hyprland.activeWindow?.address ?? ""
            if (addr !== "") Hyprland.dispatch("focuswindow address:" + addr)
        }
    }

    function toggle(name: string): void {
        root.panel = (root.panel === name) ? "" : name
        if (root.panel !== "") {
            root.osdVisible = false
            clipboardPanel.open = false
            emojiPanel.open = false
        }
    }

    // Bottom sheet, separate from the pill (ClipboardPanel.qml).
    ClipboardPanel {
        id: clipboardPanel
        targetScreen: root.focusedScreen
    }
    EmojiPanel {
        id: emojiPanel
        targetScreen: root.focusedScreen
    }

    IpcHandler {
        target: "island"

        function expand():        void { root.toggle("expanded")      }
        function launcher():      void { root.toggle("launcher")      }
        function controlcenter(): void { root.toggle("controlcenter") }
        function mixer():         void { root.toggle("controlcenter") }
        function sysinfo():       void { root.toggle("sysinfo")       }
        function power():         void { root.toggle("power")         }
        function wallpaper():     void { root.toggle("wallpaper")     }
        function media():         void { root.toggle("media")         }
        function powerprofile():  void { root.toggle("powerprofile")  }
        function visualizer():    void { root.toggle("visualizer")    }
        function clipboard():     void {
            root.panel = ""
            emojiPanel.open = false
            clipboardPanel.open = !clipboardPanel.open
        }

        function emoji(): void {
            root.panel = ""
            clipboardPanel.open = false
            emojiPanel.open = !emojiPanel.open
        }

        function close(): void {
            root.panel = ""
            clipboardPanel.open = false
            emojiPanel.open = false
        }

        function volumeOsd(): void {
            // PipeWire updates Audio reactively.
            root.showOsd("volume")
        }

        function brightnessOsd(): void {
            // Show immediately, then read the completed hardware value.
            root.showOsd("brightness")
            brightnessRefreshTimer.restart()
        }
    }

    // Share notification state and polling across the output delegates.
    property int  notifCount: 0
    property bool notifDnd: false
    Process {
        id: notifWatch
        running: true
        command: ["swaync-client", "-s"]
        stdout: SplitParser {
            onRead: line => {
                try {
                    const s = JSON.parse(line)
                    root.notifCount = s.count ?? 0
                    root.notifDnd = s.dnd ?? false
                } catch (e) {}
            }
        }
        onExited: notifRetry.start()
    }
    Timer { id: notifRetry; interval: 3000; onTriggered: notifWatch.running = true }

    Binding { target: SysStats; property: "live"; value: root.panel === "sysinfo" }
    Binding { target: Network;  property: "live"; value: root.panel === "controlcenter" }

    Variants {
        model: Quickshell.screens
        delegate: Pill {
            id: bar
            required property ShellScreen modelData

            targetScreen: modelData
            selected:    targetScreen === root.focusedScreen
            panel:       selected ? root.panel : ""
            osdVisible:  selected && root.osdVisible && root.panel === ""
            osdType:     root.osdType
            notifCount:  root.notifCount
            notifDnd:    root.notifDnd
            onDismiss:   if (bar.selected) root.panel = ""
            onRequest:   name => { if (bar.selected) root.toggle(name) }
        }
    }
}
