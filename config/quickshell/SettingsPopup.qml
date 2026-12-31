import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: popup

    property bool open: false
    signal requestClose()
    signal openSubPopup(string name)

    property real animProgress: open ? 1.0 : 0.0
    Behavior on animProgress {
        NumberAnimation {
            duration: popup.open ? 240 : 150
            easing.type: popup.open ? Easing.OutQuint : Easing.InCubic
        }
    }

    property string currentTab: "appearance"
    property string statusToast: ""

    // Live state loaded from ~/.local/bin/driftwm-settings
    property int cornerRadius: 14
    property int borderWidth: 2
    property real winOpacity: 0.96
    property bool blurEnabled: true
    property bool shadowEnabled: true
    property int blurRadius: 6
    property real blurStrength: 1.8
    property real animSpeed: 0.30
    property real snapGap: 12.0

    property int repeatRate: 30
    property int repeatDelay: 220
    property bool numLock: true
    property bool focusFollowsMouse: false
    property bool flatAccel: true
    property real mouseSpeed: 1.0
    property real driftFactor: 0.62
    property real cameraSpeed: 0.26

    property bool dndEnabled: false
    property bool wifiEnabled: true
    property bool btEnabled: true
    property bool spicetifyReady: false
    property bool spotifyInstalled: false

    property string osName: "Linux"
    property string kernelVer: "--"
    property string uptimeStr: "--"
    property string cpuModel: "--"
    property string memUsage: "--"
    property string diskFree: "--"
    property string gpuInfo: "--"

    property var displays: []
    property var btDevices: []

    readonly property var navItems: [
        { id: "appearance",    icon: "󰏘", label: "Appearance" },
        { id: "displays",      icon: "󰍹", label: "Displays" },
        { id: "audio",         icon: "󰕾", label: "Audio & Mic" },
        { id: "network",       icon: "󰤨", label: "Network & BT" },
        { id: "input",         icon: "󰌌", label: "Input & Keys" },
        { id: "notifications", icon: "󰂚", label: "Alerts & Lock" },
        { id: "media",         icon: "󰓓", label: "Gaming & Media" },
        { id: "system",        icon: "󰒓", label: "System & Power" }
    ]

    readonly property var keybindsList: [
        { keys: "Super + ,",         desc: "Open this Settings Center" },
        { keys: "Super + D",         desc: "Rofi App Launcher" },
        { keys: "Super + Return",    desc: "Kitty Terminal (Fish + Fastfetch)" },
        { keys: "Super + Shift + W", desc: "Wallpaper & Material You Picker" },
        { keys: "Super + Shift + N", desc: "Next Wallpaper" },
        { keys: "Super + Shift + S", desc: "Region Screenshot (own folder)" },
        { keys: "Print",             desc: "Full Screen Screenshot" },
        { keys: "Super + E / B",     desc: "Thunar Files / Firefox Browser" },
        { keys: "Super + Grave (`)", desc: "Quick Dashboard" },
        { keys: "Super + N",         desc: "Notification Center (SwayNC)" },
        { keys: "Super + V",         desc: "Clipboard History" },
        { keys: "Super + L",         desc: "Lock Screen (Hyprlock)" },
        { keys: "Super + Tab",       desc: "Cycle Windows (Alt freed for games)" },
        { keys: "Super + Alt + R",   desc: "Toggle Screen Recording" },
        { keys: "Super + Ctrl + LMB",desc: "Pan Infinite Canvas" },
        { keys: "Super + Shift + R", desc: "Reload DriftWM Config" }
    ]

    visible: open || animProgress > 0.01
    color: "transparent"

    // Centered on active display (no edge anchors)
    exclusiveZone: -1
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-settings"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    implicitWidth: 880
    implicitHeight: 590

    // PipeWire audio bindings
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource]
    }
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property real sinkVol: (sink && sink.audio) ? sink.audio.volume : 0
    readonly property bool sinkMuted: (sink && sink.audio) ? sink.audio.muted : false
    readonly property real sourceVol: (source && source.audio) ? source.audio.volume : 0
    readonly property bool sourceMuted: (source && source.audio) ? source.audio.muted : false

    readonly property var outputSinks: {
        const list = [];
        const nodes = Pipewire.nodes ? Pipewire.nodes.values : [];
        for (let i = 0; i < nodes.length; i++) {
            const n = nodes[i];
            if (n && n.isSink && !n.isStream && n.audio) list.push(n);
        }
        return list;
    }

    readonly property var appStreams: {
        const list = [];
        const nodes = Pipewire.nodes ? Pipewire.nodes.values : [];
        for (let i = 0; i < nodes.length; i++) {
            const n = nodes[i];
            if (n && n.isStream && n.audio && !n.isSink) list.push(n);
        }
        return list;
    }

    function showToast(msg) {
        statusToast = msg;
        toastTimer.restart();
    }

    Timer {
        id: toastTimer
        interval: 2200
        onTriggered: popup.statusToast = ""
    }

    function refreshAll() {
        getProc.running = true;
        dispProc.running = true;
        btListProc.running = true;
    }

    onOpenChanged: {
        if (open) refreshAll();
    }

    function setSetting(key, value) {
        Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/driftwm-settings", "set", key, String(value)]);
    }

    function wallpaperBaseName(path) {
        if (!path) return "None";
        const parts = path.split("/");
        const name = parts[parts.length - 1] || path;
        return name.replace(/\.(mp4|webm|mkv|gif)\.jpg$/i, ".$1");
    }

    Process {
        id: getProc
        property string buf: ""
        command: [Quickshell.env("HOME") + "/.local/bin/driftwm-settings", "get"]
        onRunningChanged: { if (running) buf = ""; }
        stdout: SplitParser {
            onRead: (line) => { getProc.buf += line + "\n"; }
        }
        onExited: {
            try {
                const d = JSON.parse(buf);
                popup.cornerRadius = d.corner_radius;
                popup.borderWidth = d.border_width;
                popup.winOpacity = d.opacity;
                popup.blurEnabled = d.blur;
                popup.shadowEnabled = d.shadow;
                popup.blurRadius = d.blur_radius;
                popup.blurStrength = d.blur_strength;
                popup.animSpeed = d.animation_speed;
                popup.snapGap = d.gap;
                popup.repeatRate = d.repeat_rate;
                popup.repeatDelay = d.repeat_delay;
                popup.numLock = d.num_lock;
                popup.focusFollowsMouse = d.focus_follows_mouse;
                popup.flatAccel = (d.accel_profile === "flat");
                popup.mouseSpeed = d.mouse_speed;
                popup.driftFactor = d.drift;
                popup.cameraSpeed = d.camera_speed;
                popup.dndEnabled = d.dnd;
                popup.wifiEnabled = d.wifi;
                popup.btEnabled = d.bt;
                popup.spicetifyReady = d.spicetify_ready;
                popup.spotifyInstalled = d.spotify_installed;
                popup.osName = d.os_name || "Linux";
                popup.kernelVer = d.kernel || "--";
                popup.uptimeStr = d.uptime || "--";
                popup.cpuModel = d.cpu || "--";
                popup.memUsage = d.mem || "--";
                popup.diskFree = d.disk || "--";
                popup.gpuInfo = d.gpu || "--";
            } catch (e) {
                console.warn("SettingsPopup get parse error:", e);
            }
        }
    }

    Process {
        id: dispProc
        property string buf: ""
        command: [Quickshell.env("HOME") + "/.local/bin/driftwm-settings", "displays"]
        onRunningChanged: { if (running) buf = ""; }
        stdout: SplitParser {
            onRead: (line) => { dispProc.buf += line + "\n"; }
        }
        onExited: {
            try { popup.displays = JSON.parse(buf); } catch (e) { popup.displays = []; }
        }
    }

    Process {
        id: btListProc
        property string buf: ""
        command: [Quickshell.env("HOME") + "/.local/bin/driftwm-settings", "bt-list"]
        onRunningChanged: { if (running) buf = ""; }
        stdout: SplitParser {
            onRead: (line) => { btListProc.buf += line + "\n"; }
        }
        onExited: {
            try { popup.btDevices = JSON.parse(buf); } catch (e) { popup.btDevices = []; }
        }
    }

    Process {
        id: actionProc
        onExited: popup.refreshAll()
    }

    function runAndRefresh(cmd, toast) {
        actionProc.command = cmd;
        actionProc.running = true;
        if (toast) showToast(toast);
    }

    Shortcut {
        sequence: "Escape"
        enabled: popup.open
        onActivated: popup.requestClose()
    }

    // ------------------------------------------------------------------------
    // Reusable Material You Settings Components
    // ------------------------------------------------------------------------
    component SectionTitle: Text {
        color: Theme.primary
        font.family: Theme.fontSans
        font.pixelSize: 11
        font.weight: Font.Bold
        font.letterSpacing: 0.8
        font.capitalization: Font.AllUppercase
        Layout.topMargin: 6
    }

    component ToggleCard: Rectangle {
        id: tCard
        property string title: ""
        property string subtitle: ""
        property bool checked: false
        signal toggled(bool nextVal)

        Layout.fillWidth: true
        implicitHeight: 54
        radius: Theme.radiusMd
        color: Theme.surfaceContainer
        border.color: Theme.alpha(Theme.outlineVariant, 0.35)
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            spacing: 12

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1

                Text {
                    text: tCard.title
                    color: Theme.fgSurface
                    font.family: Theme.fontSans
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                Text {
                    visible: tCard.subtitle.length > 0
                    text: tCard.subtitle
                    color: Theme.fgMuted
                    font.family: Theme.fontSans
                    font.pixelSize: 11
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }

            Rectangle {
                width: 46
                height: 26
                radius: 13
                color: tCard.checked ? Theme.primary : Theme.surfaceContainerHighest
                Behavior on color { ColorAnimation { duration: 160 } }

                Rectangle {
                    width: 20
                    height: 20
                    radius: 10
                    anchors.verticalCenter: parent.verticalCenter
                    x: tCard.checked ? parent.width - width - 3 : 3
                    color: tCard.checked ? Theme.fgPrimary : Theme.fgMuted
                    Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutQuint } }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: tCard.toggled(!tCard.checked)
                }
            }
        }
    }

    component SliderCard: Rectangle {
        id: sCard
        property string title: ""
        property string subtitle: ""
        property real value: 0
        property real minVal: 0
        property real maxVal: 100
        property real step: 1
        property string suffix: ""
        property int decimals: 0
        signal moved(real newVal)
        signal committed(real newVal)

        readonly property real frac: Math.max(0, Math.min(1, (value - minVal) / Math.max(0.0001, maxVal - minVal)))

        Layout.fillWidth: true
        implicitHeight: 68
        radius: Theme.radiusMd
        color: Theme.surfaceContainer
        border.color: Theme.alpha(Theme.outlineVariant, 0.35)
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            anchors.topMargin: 10
            anchors.bottomMargin: 10
            spacing: 8

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: sCard.title
                    color: Theme.fgSurface
                    font.family: Theme.fontSans
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                Text {
                    visible: sCard.subtitle.length > 0
                    text: " • " + sCard.subtitle
                    color: Theme.fgMuted
                    font.family: Theme.fontSans
                    font.pixelSize: 11
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Item { visible: sCard.subtitle.length === 0; Layout.fillWidth: true }

                Rectangle {
                    height: 22
                    width: valTxt.implicitWidth + 14
                    radius: 11
                    color: Theme.primaryContainer

                    Text {
                        id: valTxt
                        anchors.centerIn: parent
                        text: (sCard.decimals > 0 ? sCard.value.toFixed(sCard.decimals) : Math.round(sCard.value)) + sCard.suffix
                        color: Theme.fgPrimaryContainer
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        font.weight: Font.Bold
                    }
                }
            }

            Item {
                id: trackArea
                Layout.fillWidth: true
                height: 20

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 6
                    radius: 3
                    color: Theme.surfaceContainerHighest

                    Rectangle {
                        width: Math.max(6, parent.width * sCard.frac)
                        height: parent.height
                        radius: 3
                        color: Theme.primary
                    }
                }

                Rectangle {
                    width: 16
                    height: 16
                    radius: 8
                    anchors.verticalCenter: parent.verticalCenter
                    x: Math.max(0, Math.min(parent.width - width, parent.width * sCard.frac - width / 2))
                    color: Theme.primary
                    border.color: Theme.fgPrimary
                    border.width: 2
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                    function updateFromX(mx) {
                        const r = Math.max(0, Math.min(1, mx / Math.max(1, width)));
                        let raw = sCard.minVal + r * (sCard.maxVal - sCard.minVal);
                        if (sCard.step > 0) raw = Math.round(raw / sCard.step) * sCard.step;
                        raw = Math.max(sCard.minVal, Math.min(sCard.maxVal, raw));
                        if (sCard.decimals > 0) raw = Number(raw.toFixed(sCard.decimals));
                        sCard.value = raw;
                        sCard.moved(raw);
                    }

                    onPressed: (mouse) => updateFromX(mouse.x)
                    onPositionChanged: (mouse) => { if (pressed) updateFromX(mouse.x); }
                    onReleased: sCard.committed(sCard.value)
                }
            }
        }
    }

    component PillButton: Rectangle {
        id: pBtn
        property string icon: ""
        property string label: ""
        property bool accent: false
        property bool danger: false
        signal clicked()

        height: 36
        Layout.fillWidth: true
        radius: Theme.radiusSm
        color: danger
            ? (pMouse.containsMouse ? Theme.error : Theme.errorContainer)
            : (accent
                ? (pMouse.containsMouse ? Theme.primaryContainer : Theme.primary)
                : (pMouse.containsMouse ? Theme.surfaceContainerHighest : Theme.surfaceContainerHigh))
        border.color: danger
            ? Theme.alpha(Theme.error, 0.55)
            : (accent ? Theme.primary : Theme.alpha(Theme.outlineVariant, 0.45))
        border.width: 1
        scale: pMouse.pressed ? 0.96 : 1.0
        Behavior on color { ColorAnimation { duration: 140 } }
        Behavior on scale { NumberAnimation { duration: 90 } }

        RowLayout {
            anchors.centerIn: parent
            spacing: 7

            Text {
                visible: pBtn.icon.length > 0
                text: pBtn.icon
                color: pBtn.danger
                    ? (pMouse.containsMouse ? Theme.fgError : Theme.error)
                    : (pBtn.accent ? (pMouse.containsMouse ? Theme.fgPrimaryContainer : Theme.fgPrimary) : Theme.primary)
                font.family: Theme.fontMono
                font.pixelSize: 14
            }

            Text {
                text: pBtn.label
                color: pBtn.danger
                    ? (pMouse.containsMouse ? Theme.fgError : Theme.error)
                    : (pBtn.accent ? (pMouse.containsMouse ? Theme.fgPrimaryContainer : Theme.fgPrimary) : Theme.fgSurface)
                font.family: Theme.fontSans
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }
        }

        MouseArea {
            id: pMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: pBtn.clicked()
        }
    }

    component InfoCardRow: Rectangle {
        id: iRow
        property string icon: ""
        property string label: ""
        property string val: ""

        Layout.fillWidth: true
        implicitHeight: 42
        radius: Theme.radiusSm
        color: Theme.surfaceContainer
        border.color: Theme.alpha(Theme.outlineVariant, 0.3)
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 10

            Text {
                text: iRow.icon
                color: Theme.primary
                font.family: Theme.fontMono
                font.pixelSize: 15
            }

            Text {
                text: iRow.label
                color: Theme.fgMuted
                font.family: Theme.fontSans
                font.pixelSize: 12
                font.weight: Font.Medium
            }

            Item { Layout.fillWidth: true }

            Text {
                text: iRow.val
                color: Theme.fgSurface
                font.family: Theme.fontMono
                font.pixelSize: 11
                font.weight: Font.DemiBold
                elide: Text.ElideRight
                Layout.maximumWidth: 420
            }
        }
    }

    // ------------------------------------------------------------------------
    // Main Settings Window Frame
    // ------------------------------------------------------------------------
    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusLg
        color: Theme.alpha(Theme.surfaceContainerLow, 0.96)
        border.color: Theme.alpha(Theme.primary, 0.42)
        border.width: 1
        clip: true

        opacity: popup.animProgress
        scale: 0.95 + 0.05 * popup.animProgress
        transformOrigin: Item.Center

        RowLayout {
            anchors.fill: parent
            spacing: 0

            // ================= LEFT SIDEBAR RAIL =================
            Rectangle {
                Layout.preferredWidth: 206
                Layout.fillHeight: true
                Layout.topMargin: 1
                Layout.bottomMargin: 1
                Layout.leftMargin: 1
                topLeftRadius: Theme.radiusLg - 1
                bottomLeftRadius: Theme.radiusLg - 1
                color: Theme.alpha(Theme.surfaceContainerLowest, 0.72)

                // Right divider line
                Rectangle {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: 1
                    color: Theme.alpha(Theme.outlineVariant, 0.35)
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 10

                    // Brand Header
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        Layout.bottomMargin: 4

                        Rectangle {
                            width: 36
                            height: 36
                            radius: 12
                            color: Theme.primaryContainer

                            Text {
                                anchors.centerIn: parent
                                text: "󰒓"
                                color: Theme.fgPrimaryContainer
                                font.family: Theme.fontMono
                                font.pixelSize: 18
                            }
                        }

                        ColumnLayout {
                            spacing: 1
                            Layout.fillWidth: true

                            Text {
                                text: "Settings"
                                color: Theme.fgSurface
                                font.family: Theme.fontSans
                                font.pixelSize: 15
                                font.weight: Font.Bold
                            }

                            Text {
                                text: "DriftWM • Super + ,"
                                color: Theme.fgMuted
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                            }
                        }
                    }

                    // Navigation Tabs
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        Repeater {
                            model: popup.navItems

                            delegate: Rectangle {
                                id: navTile
                                required property var modelData
                                readonly property bool active: popup.currentTab === navTile.modelData.id

                                Layout.fillWidth: true
                                height: 38
                                radius: Theme.radiusSm
                                color: navTile.active
                                    ? Theme.primaryContainer
                                    : (navMouse.containsMouse ? Theme.surfaceContainerHigh : "transparent")
                                border.color: navTile.active ? Theme.alpha(Theme.primary, 0.6) : "transparent"
                                border.width: 1
                                Behavior on color { ColorAnimation { duration: 140 } }

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 10
                                    spacing: 10

                                    Text {
                                        text: navTile.modelData.icon
                                        color: navTile.active ? Theme.fgPrimaryContainer : Theme.primary
                                        font.family: Theme.fontMono
                                        font.pixelSize: 15
                                    }

                                    Text {
                                        text: navTile.modelData.label
                                        color: navTile.active ? Theme.fgPrimaryContainer : Theme.fgSurface
                                        font.family: Theme.fontSans
                                        font.pixelSize: 12
                                        font.weight: navTile.active ? Font.Bold : Font.Medium
                                        Layout.fillWidth: true
                                    }
                                }

                                MouseArea {
                                    id: navMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        popup.currentTab = navTile.modelData.id;
                                        contentFlick.contentY = 0;
                                    }
                                }
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }

                    // Material You Active Palette Bar + OS Tag
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 5

                            Repeater {
                                model: [Theme.primary, Theme.secondary, Theme.tertiary, Theme.primaryContainer]
                                delegate: Rectangle {
                                    id: sw
                                    required property color modelData
                                    Layout.fillWidth: true
                                    height: 6
                                    radius: 3
                                    color: sw.modelData
                                }
                            }
                        }

                        Text {
                            text: popup.osName
                            color: Theme.fgMuted
                            font.family: Theme.fontSans
                            font.pixelSize: 10
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }
                }
            }

            // ================= RIGHT CONTENT AREA =================
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 0

                // Top Header Bar
                Rectangle {
                    Layout.fillWidth: true
                    height: 58
                    color: "transparent"

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: 1
                        color: Theme.alpha(Theme.outlineVariant, 0.3)
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 20
                        anchors.rightMargin: 16
                        spacing: 10

                        Text {
                            text: {
                                for (let i = 0; i < popup.navItems.length; i++) {
                                    if (popup.navItems[i].id === popup.currentTab) return popup.navItems[i].label;
                                }
                                return "Settings";
                            }
                            color: Theme.fgSurface
                            font.family: Theme.fontSans
                            font.pixelSize: 17
                            font.weight: Font.Bold
                        }

                        // Live Toast Pill
                        Rectangle {
                            visible: popup.statusToast.length > 0
                            height: 24
                            width: toastLbl.implicitWidth + 16
                            radius: 12
                            color: Theme.tertiaryContainer

                            Text {
                                id: toastLbl
                                anchors.centerIn: parent
                                text: popup.statusToast
                                color: Theme.fgTertiaryContainer
                                font.family: Theme.fontSans
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                            }
                        }

                        Item { Layout.fillWidth: true }

                        // Refresh Button
                        Rectangle {
                            width: 30
                            height: 30
                            radius: 15
                            color: refM.containsMouse ? Theme.surfaceContainerHighest : Theme.surfaceContainerHigh
                            Text {
                                anchors.centerIn: parent
                                text: "󰑐"
                                color: Theme.primary
                                font.family: Theme.fontMono
                                font.pixelSize: 14
                            }
                            MouseArea {
                                id: refM
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    popup.refreshAll();
                                    popup.showToast("Refreshed");
                                }
                            }
                        }

                        // Close Button
                        Rectangle {
                            width: 30
                            height: 30
                            radius: 15
                            color: clsM.containsMouse ? Theme.errorContainer : Theme.surfaceContainerHigh
                            Text {
                                anchors.centerIn: parent
                                text: "󰅖"
                                color: clsM.containsMouse ? Theme.error : Theme.fgSurface
                                font.family: Theme.fontMono
                                font.pixelSize: 14
                            }
                            MouseArea {
                                id: clsM
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: popup.requestClose()
                            }
                        }
                    }
                }

                // Scrollable Section Content
                Flickable {
                    id: contentFlick
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    contentHeight: sectionCol.implicitHeight + 28
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    ColumnLayout {
                        id: sectionCol
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 18
                        spacing: 10

                        // ====================================================
                        // TAB 1: APPEARANCE & RICE
                        // ====================================================
                        ColumnLayout {
                            visible: popup.currentTab === "appearance"
                            Layout.fillWidth: true
                            spacing: 10

                            SectionTitle { text: "Wallpaper & Dynamic Material You" }

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 62
                                radius: Theme.radiusMd
                                color: Theme.primaryContainer
                                border.color: Theme.alpha(Theme.primary, 0.5)
                                border.width: 1

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 14
                                    anchors.rightMargin: 14
                                    spacing: 12

                                    Text {
                                        text: "󰸉"
                                        color: Theme.fgPrimaryContainer
                                        font.family: Theme.fontMono
                                        font.pixelSize: 22
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 1
                                        Text {
                                            text: "Active Wallpaper"
                                            color: Theme.alpha(Theme.fgPrimaryContainer, 0.8)
                                            font.family: Theme.fontSans
                                            font.pixelSize: 10
                                            font.weight: Font.Bold
                                        }
                                        Text {
                                            text: popup.wallpaperBaseName(Theme.wallpaper)
                                            color: Theme.fgPrimaryContainer
                                            font.family: Theme.fontMono
                                            font.pixelSize: 12
                                            font.weight: Font.Bold
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                    }

                                    Rectangle {
                                        height: 30
                                        width: pickLbl.implicitWidth + 20
                                        radius: 15
                                        color: Theme.primary
                                        Text {
                                            id: pickLbl
                                            anchors.centerIn: parent
                                            text: "Open Picker"
                                            color: Theme.fgPrimary
                                            font.family: Theme.fontSans
                                            font.pixelSize: 11
                                            font.weight: Font.Bold
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: popup.openSubPopup("wallpaper")
                                        }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                PillButton {
                                    icon: "󰒭"
                                    label: "Next Wallpaper"
                                    onClicked: {
                                        Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/set-wallpaper", "--next"]);
                                        popup.showToast("Switched wallpaper");
                                    }
                                }
                                PillButton {
                                    icon: "󰒟"
                                    label: "Shuffle"
                                    onClicked: {
                                        Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/set-wallpaper", "--random"]);
                                        popup.showToast("Shuffled wallpaper");
                                    }
                                }
                                PillButton {
                                    icon: "󰏘"
                                    label: "Re-sync Theme"
                                    onClicked: {
                                        Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/set-wallpaper", "--init-only"]);
                                        popup.showToast("Synced Matugen palette");
                                    }
                                }
                            }

                            SectionTitle { text: "DriftWM Window Look (Live Reload)" }

                            SliderCard {
                                title: "Corner Radius"
                                subtitle: "Rounded window edges"
                                value: popup.cornerRadius
                                minVal: 0; maxVal: 24; step: 1; suffix: "px"
                                onCommitted: (v) => { popup.cornerRadius = Math.round(v); popup.setSetting("corner_radius", Math.round(v)); popup.showToast("Corner radius " + Math.round(v) + "px"); }
                            }

                            SliderCard {
                                title: "Border Width"
                                subtitle: "Dynamic Material You focus border"
                                value: popup.borderWidth
                                minVal: 0; maxVal: 6; step: 1; suffix: "px"
                                onCommitted: (v) => { popup.borderWidth = Math.round(v); popup.setSetting("border_width", Math.round(v)); popup.showToast("Border " + Math.round(v) + "px"); }
                            }

                            SliderCard {
                                title: "Unfocused Opacity"
                                subtitle: "Translucent glass effect"
                                value: popup.winOpacity
                                minVal: 0.70; maxVal: 1.00; step: 0.02; decimals: 2
                                onCommitted: (v) => { popup.winOpacity = v; popup.setSetting("opacity", v.toFixed(2)); popup.showToast("Opacity " + v.toFixed(2)); }
                            }

                            SliderCard {
                                title: "Snap Gap"
                                subtitle: "Spacing between snapped windows"
                                value: popup.snapGap
                                minVal: 0; maxVal: 28; step: 2; suffix: "px"
                                onCommitted: (v) => { popup.snapGap = v; popup.setSetting("gap", v.toFixed(1)); popup.showToast("Gap " + Math.round(v) + "px"); }
                            }

                            ToggleCard {
                                title: "Background Blur"
                                subtitle: "Frosted glass blur behind transparent windows"
                                checked: popup.blurEnabled
                                onToggled: (v) => { popup.blurEnabled = v; popup.setSetting("blur", v ? "true" : "false"); popup.showToast(v ? "Blur ON" : "Blur OFF"); }
                            }

                            SliderCard {
                                visible: popup.blurEnabled
                                title: "Blur Radius"
                                subtitle: "Gaussian spread"
                                value: popup.blurRadius
                                minVal: 1; maxVal: 16; step: 1; suffix: "px"
                                onCommitted: (v) => { popup.blurRadius = Math.round(v); popup.setSetting("blur_radius", Math.round(v)); }
                            }

                            SliderCard {
                                visible: popup.blurEnabled
                                title: "Blur Strength"
                                subtitle: "Frosted intensity"
                                value: popup.blurStrength
                                minVal: 0.5; maxVal: 3.5; step: 0.1; decimals: 1
                                onCommitted: (v) => { popup.blurStrength = v; popup.setSetting("blur_strength", v.toFixed(1)); }
                            }

                            ToggleCard {
                                title: "Window Drop Shadows"
                                subtitle: "Soft elevation shadow under windows"
                                checked: popup.shadowEnabled
                                onToggled: (v) => { popup.shadowEnabled = v; popup.setSetting("shadow", v ? "true" : "false"); }
                            }

                            SliderCard {
                                title: "Animation Speed"
                                subtitle: "Window open/close & zoom transitions"
                                value: popup.animSpeed
                                minVal: 0.10; maxVal: 0.60; step: 0.02; decimals: 2; suffix: "s"
                                onCommitted: (v) => { popup.animSpeed = v; popup.setSetting("animation_speed", v.toFixed(2)); }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                PillButton {
                                    icon: "󰔎"
                                    label: "GTK Look (nwg-look)"
                                    onClicked: { Quickshell.execDetached(["nwg-look"]); popup.requestClose(); }
                                }
                                PillButton {
                                    icon: "󰜉"
                                    label: "Reset Rice Defaults"
                                    onClicked: popup.runAndRefresh([Quickshell.env("HOME") + "/.local/bin/driftwm-settings", "reset"], "Defaults restored")
                                }
                            }
                        }

                        // ====================================================
                        // TAB 2: DISPLAYS & CANVAS
                        // ====================================================
                        ColumnLayout {
                            visible: popup.currentTab === "displays"
                            Layout.fillWidth: true
                            spacing: 10

                            SectionTitle { text: "Connected Monitors" }

                            Repeater {
                                model: popup.displays

                                delegate: Rectangle {
                                    id: dCard
                                    required property var modelData
                                    Layout.fillWidth: true
                                    implicitHeight: 62
                                    radius: Theme.radiusMd
                                    color: Theme.surfaceContainer
                                    border.color: Theme.alpha(Theme.primary, 0.35)
                                    border.width: 1

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 14
                                        anchors.rightMargin: 14
                                        spacing: 12

                                        Rectangle {
                                            width: 38
                                            height: 38
                                            radius: 12
                                            color: Theme.secondaryContainer
                                            Text {
                                                anchors.centerIn: parent
                                                text: "󰍹"
                                                color: Theme.fgSecondaryContainer
                                                font.family: Theme.fontMono
                                                font.pixelSize: 18
                                            }
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 2
                                            Text {
                                                text: dCard.modelData.name + "  •  " + dCard.modelData.mode
                                                color: Theme.fgSurface
                                                font.family: Theme.fontSans
                                                font.pixelSize: 13
                                                font.weight: Font.Bold
                                            }
                                            Text {
                                                text: "Wallpaper: " + (dCard.modelData.wall || "Synced")
                                                color: Theme.fgMuted
                                                font.family: Theme.fontMono
                                                font.pixelSize: 11
                                                elide: Text.ElideRight
                                                Layout.fillWidth: true
                                            }
                                        }

                                        Rectangle {
                                            height: 28
                                            width: wpBtnTxt.implicitWidth + 18
                                            radius: 14
                                            color: Theme.surfaceContainerHigh
                                            Text {
                                                id: wpBtnTxt
                                                anchors.centerIn: parent
                                                text: "Pick Wallpaper"
                                                color: Theme.primary
                                                font.family: Theme.fontSans
                                                font.pixelSize: 11
                                                font.weight: Font.DemiBold
                                            }
                                            MouseArea {
                                                anchors.fill: parent
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: popup.openSubPopup("wallpaper")
                                            }
                                        }
                                    }
                                }
                            }

                            SectionTitle { text: "Infinite Canvas Navigation" }

                            SliderCard {
                                title: "Camera Speed"
                                subtitle: "Viewport glide responsiveness"
                                value: popup.cameraSpeed
                                minVal: 0.10; maxVal: 0.60; step: 0.02; decimals: 2
                                onCommitted: (v) => { popup.cameraSpeed = v; popup.setSetting("camera_speed", v.toFixed(2)); }
                            }

                            SliderCard {
                                title: "Momentum Drift"
                                subtitle: "Canvas inertia when panning"
                                value: popup.driftFactor
                                minVal: 0.10; maxVal: 0.95; step: 0.02; decimals: 2
                                onCommitted: (v) => { popup.driftFactor = v; popup.setSetting("drift", v.toFixed(2)); }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                PillButton {
                                    icon: "󰍉"
                                    label: "Reset Zoom (100%)"
                                    onClicked: { Quickshell.execDetached(["driftwm", "msg", "zoom", "1.0"]); popup.showToast("Zoom 100%"); }
                                }
                                PillButton {
                                    icon: "󰊓"
                                    label: "Zoom to Fit All"
                                    onClicked: { Quickshell.execDetached(["driftwm", "msg", "action", "zoom-to-fit"]); popup.showToast("Zoomed to fit"); }
                                }
                                PillButton {
                                    icon: "󰋜"
                                    label: "Return Home"
                                    onClicked: { Quickshell.execDetached(["driftwm", "msg", "camera", "0", "0"]); popup.showToast("Returned home"); }
                                }
                            }
                        }

                        // ====================================================
                        // TAB 3: AUDIO & MICROPHONE (PIPEWIRE LIVE)
                        // ====================================================
                        ColumnLayout {
                            visible: popup.currentTab === "audio"
                            Layout.fillWidth: true
                            spacing: 10

                            SectionTitle { text: "Master Output & Microphone" }

                            SliderCard {
                                title: popup.sinkMuted ? "Output Volume (Muted)" : "Output Volume"
                                subtitle: (popup.sink && popup.sink.description) ? popup.sink.description : "Default Audio Output"
                                value: Math.round(popup.sinkVol * 100)
                                minVal: 0; maxVal: 150; step: 2; suffix: "%"
                                onMoved: (v) => { if (popup.sink && popup.sink.audio) popup.sink.audio.volume = v / 100.0; }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                PillButton {
                                    icon: popup.sinkMuted ? "󰝟" : "󰕾"
                                    label: popup.sinkMuted ? "Unmute Output" : "Mute Output"
                                    accent: popup.sinkMuted
                                    onClicked: { if (popup.sink && popup.sink.audio) popup.sink.audio.muted = !popup.sink.audio.muted; }
                                }
                                PillButton {
                                    icon: popup.sourceMuted ? "󰍭" : "󰍬"
                                    label: popup.sourceMuted ? "Unmute Mic" : "Mute Mic"
                                    danger: popup.sourceMuted
                                    onClicked: { if (popup.source && popup.source.audio) popup.source.audio.muted = !popup.source.audio.muted; }
                                }
                                PillButton {
                                    icon: "󰓃"
                                    label: "Full Mixer"
                                    onClicked: { Quickshell.execDetached(["pavucontrol"]); popup.requestClose(); }
                                }
                            }

                            SliderCard {
                                title: popup.sourceMuted ? "Microphone Input (Muted)" : "Microphone Input"
                                subtitle: (popup.source && popup.source.description) ? popup.source.description : "Default Input"
                                value: Math.round(popup.sourceVol * 100)
                                minVal: 0; maxVal: 150; step: 2; suffix: "%"
                                onMoved: (v) => { if (popup.source && popup.source.audio) popup.source.audio.volume = v / 100.0; }
                            }

                            SectionTitle { text: "Output Devices" }

                            Repeater {
                                model: popup.outputSinks

                                delegate: Rectangle {
                                    id: sinkRow
                                    required property var modelData
                                    readonly property bool isDef: popup.sink && sinkRow.modelData.id === popup.sink.id

                                    Layout.fillWidth: true
                                    implicitHeight: 44
                                    radius: Theme.radiusSm
                                    color: sinkRow.isDef
                                        ? Theme.primaryContainer
                                        : (skM.containsMouse ? Theme.surfaceContainerHigh : Theme.surfaceContainer)
                                    border.color: sinkRow.isDef ? Theme.alpha(Theme.primary, 0.65) : Theme.alpha(Theme.outlineVariant, 0.3)
                                    border.width: 1

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 12
                                        anchors.rightMargin: 12
                                        spacing: 10

                                        Text {
                                            text: sinkRow.isDef ? "󰄬" : "󰓃"
                                            color: sinkRow.isDef ? Theme.fgPrimaryContainer : Theme.primary
                                            font.family: Theme.fontMono
                                            font.pixelSize: 15
                                        }

                                        Text {
                                            text: sinkRow.modelData.description || sinkRow.modelData.name
                                            color: sinkRow.isDef ? Theme.fgPrimaryContainer : Theme.fgSurface
                                            font.family: Theme.fontSans
                                            font.pixelSize: 12
                                            font.weight: sinkRow.isDef ? Font.Bold : Font.Medium
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                    }

                                    MouseArea {
                                        id: skM
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            Quickshell.execDetached(["wpctl", "set-default", String(sinkRow.modelData.id)]);
                                            popup.showToast("Switched audio output");
                                        }
                                    }
                                }
                            }

                            SectionTitle { visible: popup.appStreams.length > 0; text: "Active App Volumes" }

                            Repeater {
                                model: popup.appStreams

                                delegate: SliderCard {
                                    id: appRow
                                    required property var modelData
                                    title: appRow.modelData.properties["application.name"] || appRow.modelData.name || "App"
                                    value: appRow.modelData.audio ? Math.round(appRow.modelData.audio.volume * 100) : 100
                                    minVal: 0; maxVal: 150; step: 2; suffix: "%"
                                    onMoved: (v) => { if (appRow.modelData.audio) appRow.modelData.audio.volume = v / 100.0; }
                                }
                            }
                        }

                        // ====================================================
                        // TAB 4: NETWORK & BLUETOOTH (PRIVACY SAFE)
                        // ====================================================
                        ColumnLayout {
                            visible: popup.currentTab === "network"
                            Layout.fillWidth: true
                            spacing: 10

                            SectionTitle { text: "Wireless Radios" }

                            ToggleCard {
                                title: "Wi-Fi"
                                subtitle: popup.wifiEnabled ? "Enabled • SSID hidden here for stream privacy" : "Wi-Fi radio turned off"
                                checked: popup.wifiEnabled
                                onToggled: (v) => {
                                    popup.wifiEnabled = v;
                                    popup.runAndRefresh(["nmcli", "radio", "wifi", v ? "on" : "off"], v ? "Wi-Fi ON" : "Wi-Fi OFF");
                                }
                            }

                            ToggleCard {
                                title: "Bluetooth"
                                subtitle: popup.btEnabled ? "Bluetooth controller powered on" : "Bluetooth controller off"
                                checked: popup.btEnabled
                                onToggled: (v) => {
                                    popup.btEnabled = v;
                                    popup.runAndRefresh(["bluetoothctl", "power", v ? "on" : "off"], v ? "Bluetooth ON" : "Bluetooth OFF");
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                PillButton {
                                    icon: "󰤨"
                                    label: "Wi-Fi Networks Popup"
                                    accent: true
                                    onClicked: popup.openSubPopup("network")
                                }
                                PillButton {
                                    icon: "󰂯"
                                    label: "Blueman Manager"
                                    onClicked: { Quickshell.execDetached(["blueman-manager"]); popup.requestClose(); }
                                }
                                PillButton {
                                    icon: "󰒓"
                                    label: "NM Connections"
                                    onClicked: { Quickshell.execDetached(["nm-connection-editor"]); popup.requestClose(); }
                                }
                            }

                            SectionTitle { text: "Paired Bluetooth Devices" }

                            Repeater {
                                model: popup.btDevices

                                delegate: Rectangle {
                                    id: btCard
                                    required property var modelData
                                    Layout.fillWidth: true
                                    implicitHeight: 48
                                    radius: Theme.radiusSm
                                    color: btCard.modelData.connected ? Theme.primaryContainer : Theme.surfaceContainer
                                    border.color: btCard.modelData.connected ? Theme.alpha(Theme.primary, 0.6) : Theme.alpha(Theme.outlineVariant, 0.35)
                                    border.width: 1

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 12
                                        anchors.rightMargin: 12
                                        spacing: 10

                                        Text {
                                            text: btCard.modelData.connected ? "󰂱" : "󰂯"
                                            color: btCard.modelData.connected ? Theme.fgPrimaryContainer : Theme.primary
                                            font.family: Theme.fontMono
                                            font.pixelSize: 16
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 1
                                            Text {
                                                text: btCard.modelData.name
                                                color: btCard.modelData.connected ? Theme.fgPrimaryContainer : Theme.fgSurface
                                                font.family: Theme.fontSans
                                                font.pixelSize: 12
                                                font.weight: Font.DemiBold
                                            }
                                            Text {
                                                text: btCard.modelData.connected ? "Connected" : "Paired"
                                                color: btCard.modelData.connected ? Theme.alpha(Theme.fgPrimaryContainer, 0.8) : Theme.fgMuted
                                                font.family: Theme.fontSans
                                                font.pixelSize: 10
                                            }
                                        }

                                        Rectangle {
                                            height: 26
                                            width: btAct.implicitWidth + 16
                                            radius: 13
                                            color: btCard.modelData.connected ? Theme.alpha(Theme.surfaceContainerLow, 0.5) : Theme.primary
                                            Text {
                                                id: btAct
                                                anchors.centerIn: parent
                                                text: btCard.modelData.connected ? "Disconnect" : "Connect"
                                                color: btCard.modelData.connected ? Theme.fgPrimaryContainer : Theme.fgPrimary
                                                font.family: Theme.fontSans
                                                font.pixelSize: 11
                                                font.weight: Font.Bold
                                            }
                                            MouseArea {
                                                anchors.fill: parent
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    const verb = btCard.modelData.connected ? "disconnect" : "connect";
                                                    popup.runAndRefresh(["bluetoothctl", verb, btCard.modelData.mac], verb + "ing...");
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            Text {
                                visible: popup.btDevices.length === 0
                                text: "No paired Bluetooth devices yet — click Blueman Manager above to pair."
                                color: Theme.fgMuted
                                font.family: Theme.fontSans
                                font.pixelSize: 12
                                Layout.topMargin: 4
                            }
                        }

                        // ====================================================
                        // TAB 5: INPUT & KEYBINDS
                        // ====================================================
                        ColumnLayout {
                            visible: popup.currentTab === "input"
                            Layout.fillWidth: true
                            spacing: 10

                            SectionTitle { text: "Keyboard & Mouse (Live Reload)" }

                            SliderCard {
                                title: "Key Repeat Rate"
                                subtitle: "Characters per second when held"
                                value: popup.repeatRate
                                minVal: 15; maxVal: 60; step: 1; suffix: "/s"
                                onCommitted: (v) => { popup.repeatRate = Math.round(v); popup.setSetting("repeat_rate", Math.round(v)); }
                            }

                            SliderCard {
                                title: "Key Repeat Delay"
                                subtitle: "Delay before key starts repeating"
                                value: popup.repeatDelay
                                minVal: 120; maxVal: 500; step: 10; suffix: "ms"
                                onCommitted: (v) => { popup.repeatDelay = Math.round(v); popup.setSetting("repeat_delay", Math.round(v)); }
                            }

                            SliderCard {
                                title: "Pointer Pan Speed"
                                subtitle: "DriftWM canvas speed multiplier"
                                value: popup.mouseSpeed
                                minVal: 0.4; maxVal: 2.0; step: 0.1; decimals: 1; suffix: "x"
                                onCommitted: (v) => { popup.mouseSpeed = v; popup.setSetting("mouse_speed", v.toFixed(1)); }
                            }

                            ToggleCard {
                                title: "Raw / Flat Mouse Acceleration"
                                subtitle: "Disable pointer acceleration for accurate gaming aim"
                                checked: popup.flatAccel
                                onToggled: (v) => { popup.flatAccel = v; popup.setSetting("accel_profile", v ? "flat" : "adaptive"); }
                            }

                            ToggleCard {
                                title: "Focus Follows Mouse"
                                subtitle: "Automatically focus window under cursor"
                                checked: popup.focusFollowsMouse
                                onToggled: (v) => { popup.focusFollowsMouse = v; popup.setSetting("focus_follows_mouse", v ? "true" : "false"); }
                            }

                            ToggleCard {
                                title: "Num Lock on Startup"
                                subtitle: "Enable numpad automatically on login"
                                checked: popup.numLock
                                onToggled: (v) => { popup.numLock = v; popup.setSetting("num_lock", v ? "true" : "false"); }
                            }

                            SectionTitle { text: "DriftWM Keybindings Cheatsheet" }

                            Repeater {
                                model: popup.keybindsList

                                delegate: Rectangle {
                                    id: kbRow
                                    required property var modelData
                                    Layout.fillWidth: true
                                    implicitHeight: 36
                                    radius: 8
                                    color: Theme.surfaceContainer

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 12
                                        anchors.rightMargin: 12
                                        spacing: 12

                                        Rectangle {
                                            height: 22
                                            width: kbKey.implicitWidth + 14
                                            radius: 6
                                            color: Theme.surfaceContainerHighest
                                            border.color: Theme.alpha(Theme.primary, 0.4)
                                            border.width: 1
                                            Text {
                                                id: kbKey
                                                anchors.centerIn: parent
                                                text: kbRow.modelData.keys
                                                color: Theme.primary
                                                font.family: Theme.fontMono
                                                font.pixelSize: 11
                                                font.weight: Font.Bold
                                            }
                                        }

                                        Text {
                                            text: kbRow.modelData.desc
                                            color: Theme.fgSurface
                                            font.family: Theme.fontSans
                                            font.pixelSize: 12
                                            Layout.fillWidth: true
                                        }
                                    }
                                }
                            }
                        }

                        // ====================================================
                        // TAB 6: NOTIFICATIONS & LOCK SCREEN
                        // ====================================================
                        ColumnLayout {
                            visible: popup.currentTab === "notifications"
                            Layout.fillWidth: true
                            spacing: 10

                            SectionTitle { text: "SwayNC Notifications" }

                            ToggleCard {
                                title: "Do Not Disturb"
                                subtitle: "Silence notification popups while gaming or recording"
                                checked: popup.dndEnabled
                                onToggled: (v) => {
                                    popup.dndEnabled = v;
                                    Quickshell.execDetached(["swaync-client", v ? "-dn" : "-df"]);
                                    popup.showToast(v ? "Do Not Disturb ON" : "Do Not Disturb OFF");
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                PillButton {
                                    icon: "󰂚"
                                    label: "Open Notification Center"
                                    onClicked: { Quickshell.execDetached(["swaync-client", "-t", "-sw"]); popup.requestClose(); }
                                }
                                PillButton {
                                    icon: "󰎟"
                                    label: "Clear All"
                                    onClicked: { Quickshell.execDetached(["swaync-client", "-C"]); popup.showToast("Cleared notifications"); }
                                }
                                PillButton {
                                    icon: "󰂞"
                                    label: "Send Test Alert"
                                    onClicked: Quickshell.execDetached(["notify-send", "-a", "Settings", "DriftWM Settings", "Notifications are working cleanly!"])
                                }
                            }

                            SectionTitle { text: "Lock Screen (Hyprlock)" }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                PillButton {
                                    icon: "󰌾"
                                    label: "Lock Screen Now"
                                    accent: true
                                    onClicked: {
                                        popup.requestClose();
                                        Quickshell.execDetached(["sh", "-c", "command -v hyprlock >/dev/null 2>&1 && exec hyprlock || exec swaylock -f"]);
                                    }
                                }
                                PillButton {
                                    icon: "󰑐"
                                    label: "Reload SwayNC CSS"
                                    onClicked: { Quickshell.execDetached(["swaync-client", "-rs"]); popup.showToast("Reloaded SwayNC"); }
                                }
                            }
                        }

                        // ====================================================
                        // TAB 7: GAMING & MEDIA
                        // ====================================================
                        ColumnLayout {
                            visible: popup.currentTab === "media"
                            Layout.fillWidth: true
                            spacing: 10

                            SectionTitle { text: "Spotify & Spicetify (DriftWM Dynamic Theme)" }

                            InfoCardRow {
                                icon: "󰓇"
                                label: "Spicetify Theme & Adblockify"
                                val: popup.spicetifyReady ? "DriftWM + Adblockify Ready" : "Not configured yet"
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                PillButton {
                                    icon: "󰓇"
                                    label: "Launch Spotify"
                                    accent: true
                                    onClicked: { Quickshell.execDetached(["spotify"]); popup.requestClose(); }
                                }
                                PillButton {
                                    icon: "󰏘"
                                    label: "Refresh Live Colors"
                                    onClicked: { Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/spicetify-refresh"]); popup.showToast("Refreshed Spotify colors"); }
                                }
                                PillButton {
                                    icon: "󰚰"
                                    label: "Patch / Setup Spicetify"
                                    onClicked: {
                                        Quickshell.execDetached(["kitty", "-e", "sh", "-c", "$HOME/.local/bin/spicetify-setup; echo ''; read -n 1 -p 'Press any key to close...'"]);
                                        popup.requestClose();
                                    }
                                }
                            }

                            SectionTitle { text: "Media & Gaming Apps" }

                            InfoCardRow {
                                icon: "󰢮"
                                label: "GPU Status"
                                val: popup.gpuInfo
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                PillButton {
                                    icon: "󰕼"
                                    label: "VLC"
                                    onClicked: { Quickshell.execDetached(["vlc"]); popup.requestClose(); }
                                }
                                PillButton {
                                    icon: "󰑋"
                                    label: "OBS Studio"
                                    onClicked: { Quickshell.execDetached(["obs"]); popup.requestClose(); }
                                }
                                PillButton {
                                    icon: "󰓓"
                                    label: "Steam"
                                    onClicked: { Quickshell.execDetached(["steam"]); popup.requestClose(); }
                                }
                                PillButton {
                                    icon: "󰙯"
                                    label: "Discord"
                                    onClicked: { Quickshell.execDetached(["discord"]); popup.requestClose(); }
                                }
                                PillButton {
                                    icon: "󰍳"
                                    label: "Prism"
                                    onClicked: { Quickshell.execDetached(["prismlauncher"]); popup.requestClose(); }
                                }
                            }
                        }

                        // ====================================================
                        // TAB 8: SYSTEM & POWER
                        // ====================================================
                        ColumnLayout {
                            visible: popup.currentTab === "system"
                            Layout.fillWidth: true
                            spacing: 10

                            SectionTitle { text: "System Overview" }

                            InfoCardRow { icon: ""; label: "OS";      val: popup.osName }
                            InfoCardRow { icon: "󰌽"; label: "Kernel";  val: popup.kernelVer }
                            InfoCardRow { icon: "󰥔"; label: "Uptime";  val: popup.uptimeStr }
                            InfoCardRow { icon: "󰻠"; label: "CPU";     val: popup.cpuModel }
                            InfoCardRow { icon: "󰍛"; label: "Memory";  val: popup.memUsage }
                            InfoCardRow { icon: "󰢮"; label: "GPU";     val: popup.gpuInfo }
                            InfoCardRow { icon: "󰋊"; label: "Storage"; val: popup.diskFree }

                            SectionTitle { text: "Desktop & NixOS Maintenance" }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                PillButton {
                                    icon: ""
                                    label: "Rebuild NixOS (nrs)"
                                    accent: true
                                    onClicked: {
                                        Quickshell.execDetached(["kitty", "-e", "sh", "-c", "$HOME/nixos-config/apply.sh; echo ''; read -n 1 -p 'Press any key to close...'"]);
                                        popup.requestClose();
                                    }
                                }
                                PillButton {
                                    icon: "󰑐"
                                    label: "Reload DriftWM"
                                    onClicked: { Quickshell.execDetached(["driftwm", "msg", "action", "reload-config"]); popup.showToast("Reloaded DriftWM"); }
                                }
                                PillButton {
                                    icon: "󰉋"
                                    label: "Open ~/.config"
                                    onClicked: { Quickshell.execDetached(["thunar", Quickshell.env("HOME") + "/.config"]); popup.requestClose(); }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                PillButton {
                                    icon: "󰑐"
                                    label: "Restart Waybar"
                                    onClicked: {
                                        Quickshell.execDetached(["sh", "-c", "pkill -x waybar || pkill -x .waybar-wrapped || true; sleep 0.2; setsid waybar >/dev/null 2>&1 &"]);
                                        popup.showToast("Restarted Waybar");
                                    }
                                }
                                PillButton {
                                    icon: "󰑐"
                                    label: "Restart Quickshell"
                                    onClicked: {
                                        Quickshell.execDetached(["sh", "-c", "pkill -x quickshell || pkill -x .quickshell-wra || true; sleep 0.2; setsid quickshell >/dev/null 2>&1 &"]);
                                    }
                                }
                                PillButton {
                                    icon: "󰒓"
                                    label: "Open Dashboard"
                                    onClicked: popup.openSubPopup("dashboard")
                                }
                            }

                            SectionTitle { text: "Power" }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                PillButton {
                                    icon: "󰌾"
                                    label: "Lock"
                                    onClicked: { popup.requestClose(); Quickshell.execDetached(["sh", "-c", "command -v hyprlock >/dev/null 2>&1 && exec hyprlock || exec swaylock -f"]); }
                                }
                                PillButton {
                                    icon: "󰤄"
                                    label: "Suspend"
                                    onClicked: { popup.requestClose(); Quickshell.execDetached(["systemctl", "suspend"]); }
                                }
                                PillButton {
                                    icon: "󰍃"
                                    label: "Log Out"
                                    onClicked: { popup.requestClose(); Quickshell.execDetached(["driftwm", "msg", "action", "quit"]); }
                                }
                                PillButton {
                                    icon: "󰜉"
                                    label: "Reboot"
                                    danger: true
                                    onClicked: { popup.requestClose(); Quickshell.execDetached(["systemctl", "reboot"]); }
                                }
                                PillButton {
                                    icon: "󰐥"
                                    label: "Shut Down"
                                    danger: true
                                    onClicked: { popup.requestClose(); Quickshell.execDetached(["systemctl", "poweroff"]); }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
