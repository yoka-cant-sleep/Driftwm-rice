import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

ShellRoot {
    id: root

    property string activePopup: "" // "", "audio", "network", "wallpaper", "dashboard", "power", "settings"

    function toggle(name) {
        activePopup = (activePopup === name) ? "" : name;
    }

    function closeAll() {
        activePopup = "";
    }

    IpcHandler {
        target: "shell"

        function toggleAudio(): void { root.toggle("audio"); }
        function toggleNetwork(): void { root.toggle("network"); }
        function toggleWallpaper(): void { root.toggle("wallpaper"); }
        function toggleDashboard(): void { root.toggle("dashboard"); }
        function togglePower(): void { root.toggle("power"); }
        function toggleSettings(): void { root.toggle("settings"); }
        function showOsd(): void { osdOverlay.trigger(); }
        function closeAll(): void { root.closeAll(); }
    }

    // Transparent click-outside backdrop to dismiss active popup cleanly
    PanelWindow {
        visible: root.activePopup !== ""
        color: "transparent"

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        exclusiveZone: -1
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "quickshell-backdrop"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        MouseArea {
            anchors.fill: parent
            onClicked: root.closeAll()
        }
    }

    AudioPopup {
        open: root.activePopup === "audio"
        onRequestClose: root.closeAll()
    }

    NetworkPopup {
        open: root.activePopup === "network"
        onRequestClose: root.closeAll()
    }

    WallpaperPopup {
        open: root.activePopup === "wallpaper"
        onRequestClose: root.closeAll()
    }

    DashboardPopup {
        open: root.activePopup === "dashboard"
        onRequestClose: root.closeAll()
    }

    PowerPopup {
        open: root.activePopup === "power"
        onRequestClose: root.closeAll()
    }

    SettingsPopup {
        open: root.activePopup === "settings"
        onRequestClose: root.closeAll()
        onOpenSubPopup: (name) => root.activePopup = name
    }

    OsdOverlay {
        id: osdOverlay
    }
}
