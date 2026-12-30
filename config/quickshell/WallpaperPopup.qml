import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: popup

    property bool open: false
    signal requestClose()

    property real animProgress: open ? 1.0 : 0.0
    Behavior on animProgress {
        NumberAnimation {
            duration: popup.open ? 250 : 150
            easing.type: popup.open ? Easing.OutQuint : Easing.InCubic
        }
    }

    property var allWallpapers: []
    property var outputs: ["ALL"]
    property var displayWallpapers: ({})
    property string selectedOutput: "ALL"
    property string selectedCategory: "All"
    property bool syncTheme: true

    readonly property var categories: ["All", "Live", "Anime", "Aurora", "Mountains", "Space", "Cyber"]

    function isVideo(path) {
        const l = path.toLowerCase();
        return l.endsWith(".mp4") || l.endsWith(".webm") || l.endsWith(".mkv") || l.endsWith(".gif");
    }

    function thumbFor(path) {
        if (!isVideo(path)) return "file://" + path;
        const parts = path.split("/");
        const base = parts[parts.length - 1] || path;
        return "file://" + Quickshell.env("HOME") + "/.cache/wallpaper-thumbs/" + base + ".jpg";
    }

    readonly property var filteredWallpapers: {
        const list = [];
        for (let i = 0; i < allWallpapers.length; i++) {
            const p = allWallpapers[i];
            const lower = p.toLowerCase();
            if (selectedCategory === "All") {
                list.push(p);
            } else if (selectedCategory === "Live" && (isVideo(p) || lower.indexOf("/live-") !== -1)) {
                list.push(p);
            } else if (selectedCategory === "Anime" && lower.indexOf("/anime-") !== -1) {
                list.push(p);
            } else if (selectedCategory === "Aurora" && (lower.indexOf("/aurora-") !== -1 || lower.indexOf("aurora") !== -1)) {
                list.push(p);
            } else if (selectedCategory === "Mountains" && lower.indexOf("/mountain-") !== -1) {
                list.push(p);
            } else if (selectedCategory === "Space" && lower.indexOf("/space-") !== -1) {
                list.push(p);
            } else if (selectedCategory === "Cyber" && (lower.indexOf("/cyber-") !== -1 || lower.indexOf("cyber") !== -1)) {
                list.push(p);
            }
        }
        return list;
    }

    visible: open || animProgress > 0.01
    color: "transparent"

    anchors {
        top: true
        left: true
    }

    margins {
        top: 56
        left: 16
    }

    exclusiveZone: -1
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-wallpaper"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    implicitWidth: 556
    implicitHeight: Math.min(contentCol.implicitHeight + 36, 640)

    onOpenChanged: {
        if (open) {
            listProc.running = true;
            outputsProc.running = true;
        }
    }

    Process {
        id: listProc
        property var items: []
        command: ["sh", "-c", "find \"$HOME/Pictures/Wallpapers\" -maxdepth 2 -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.mp4' -o -iname '*.webm' -o -iname '*.mkv' -o -iname '*.gif' \\) | sort"]
        onRunningChanged: { if (running) items = []; }
        stdout: SplitParser {
            onRead: (line) => {
                const p = line.trim();
                if (p.length > 0) listProc.items.push(p);
            }
        }
        onExited: popup.allWallpapers = items
    }

    Process {
        id: outputsProc
        property var found: ["ALL"]
        property var map: ({})
        command: ["sh", "-c", "for o in $( (command -v awww >/dev/null 2>&1 && awww query || swww query 2>/dev/null) | sed -n 's/^:* *\\([^:]*\\):.*/\\1/p' ); do f=\"$HOME/.cache/wallpapers/$o\"; if [ -f \"$f\" ]; then echo \"$o|$(cat \"$f\")\"; else echo \"$o|\"; fi; done"]
        onRunningChanged: {
            if (running) {
                found = ["ALL"];
                map = {};
            }
        }
        stdout: SplitParser {
            onRead: (line) => {
                const idx = line.indexOf("|");
                if (idx > 0) {
                    const out = line.slice(0, idx).trim();
                    const img = line.slice(idx + 1).trim();
                    if (outputsProc.found.indexOf(out) === -1) {
                        outputsProc.found.push(out);
                    }
                    if (img.length > 0) outputsProc.map[out] = img;
                }
            }
        }
        onExited: {
            popup.outputs = found;
            popup.displayWallpapers = map;
            if (found.indexOf(popup.selectedOutput) === -1) {
                popup.selectedOutput = "ALL";
            }
        }
    }

    function isWallpaperActive(path) {
        if (selectedOutput === "ALL") {
            return Theme.wallpaper === path;
        }
        return displayWallpapers[selectedOutput] === path;
    }

    function buildArgs(tailArgs) {
        const args = [Quickshell.env("HOME") + "/.local/bin/set-wallpaper", "--output", selectedOutput];
        if (!syncTheme && selectedOutput !== "ALL") {
            args.push("--no-theme");
        }
        for (let i = 0; i < tailArgs.length; i++) args.push(tailArgs[i]);
        return args;
    }

    function applyWallpaper(path) {
        Quickshell.execDetached(buildArgs([path]));
        refreshOutputsTimer.restart();
    }

    function nextWallpaper() {
        Quickshell.execDetached(buildArgs(["--next"]));
        refreshOutputsTimer.restart();
    }

    function randomWallpaper() {
        Quickshell.execDetached(buildArgs(["--random"]));
        refreshOutputsTimer.restart();
    }

    Timer {
        id: refreshOutputsTimer
        interval: 600
        onTriggered: outputsProc.running = true
    }

    function baseName(path) {
        const parts = path.split("/");
        const name = parts[parts.length - 1] || path;
        return name.replace(/\.[^.]+$/, "").replace(/^(live|anime|aurora|mountain|space|cyber)-\d+-/i, "").replace(/^[-0-9]+/, "").replace(/[-_]+/g, " ").trim();
    }

    Shortcut {
        sequence: "Escape"
        enabled: popup.open
        onActivated: popup.requestClose()
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusLg
        color: Theme.alpha(Theme.surfaceContainerLow, 0.94)
        border.color: Theme.alpha(Theme.primary, 0.35)
        border.width: 1
        clip: true

        opacity: popup.animProgress
        scale: 0.94 + 0.06 * popup.animProgress
        transformOrigin: Item.TopLeft
        transform: Translate { y: (1.0 - popup.animProgress) * -14 }

        ColumnLayout {
            id: contentCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 18
            spacing: 12

            // Header
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Rectangle {
                    width: 36
                    height: 36
                    radius: 18
                    color: Theme.primaryContainer

                    Text {
                        anchors.centerIn: parent
                        text: "󰸉"
                        color: Theme.fgPrimaryContainer
                        font.family: Theme.fontMono
                        font.pixelSize: 17
                    }
                }

                ColumnLayout {
                    spacing: 1
                    Layout.fillWidth: true

                    Text {
                        text: "Wallpapers & Theme"
                        color: Theme.fgSurface
                        font.family: Theme.fontSans
                        font.pixelSize: 15
                        font.weight: Font.Bold
                    }

                    Text {
                        text: popup.filteredWallpapers.length + " wallpapers • static & live per display"
                        color: Theme.fgMuted
                        font.family: Theme.fontSans
                        font.pixelSize: 11
                    }
                }

                Rectangle {
                    height: 28
                    width: nextLabel.implicitWidth + 20
                    radius: 14
                    color: nextMouse.containsMouse ? Theme.secondaryContainer : Theme.surfaceContainerHigh
                    scale: nextMouse.pressed ? 0.94 : 1.0
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on scale { NumberAnimation { duration: 90 } }

                    Text {
                        id: nextLabel
                        anchors.centerIn: parent
                        text: "Next"
                        color: nextMouse.containsMouse ? Theme.fgSecondaryContainer : Theme.secondary
                        font.family: Theme.fontSans
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }

                    MouseArea {
                        id: nextMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: popup.nextWallpaper()
                    }
                }

                Rectangle {
                    height: 28
                    width: randLabel.implicitWidth + 20
                    radius: 14
                    color: randMouse.containsMouse ? Theme.primaryContainer : Theme.primary
                    scale: randMouse.pressed ? 0.94 : 1.0
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on scale { NumberAnimation { duration: 90 } }

                    Text {
                        id: randLabel
                        anchors.centerIn: parent
                        text: "Shuffle"
                        color: randMouse.containsMouse ? Theme.fgPrimaryContainer : Theme.fgPrimary
                        font.family: Theme.fontSans
                        font.pixelSize: 11
                        font.weight: Font.Bold
                    }

                    MouseArea {
                        id: randMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: popup.randomWallpaper()
                    }
                }
            }

            // Target Display Selector Row
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Repeater {
                    model: popup.outputs

                    delegate: Rectangle {
                        required property string modelData
                        readonly property bool isSel: popup.selectedOutput === modelData

                        height: 28
                        width: outTxt.implicitWidth + 20
                        radius: 14
                        color: isSel
                            ? Theme.primary
                            : (outMouse.containsMouse ? Theme.surfaceContainerHighest : Theme.surfaceContainer)
                        border.color: isSel ? Theme.primary : Theme.alpha(Theme.outlineVariant, 0.45)
                        border.width: 1
                        Behavior on color { ColorAnimation { duration: 150 } }

                        Text {
                            id: outTxt
                            anchors.centerIn: parent
                            text: modelData === "ALL" ? "󰍺  All Displays" : ("󰍹  " + modelData)
                            color: isSel ? Theme.fgPrimary : Theme.fgSurface
                            font.family: Theme.fontSans
                            font.pixelSize: 11
                            font.weight: isSel ? Font.Bold : Font.Medium
                        }

                        MouseArea {
                            id: outMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: popup.selectedOutput = modelData
                        }
                    }
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    visible: popup.selectedOutput !== "ALL"
                    height: 28
                    width: syncTxt.implicitWidth + 18
                    radius: 14
                    color: popup.syncTheme ? Theme.tertiaryContainer : Theme.surfaceContainer
                    border.color: popup.syncTheme ? Theme.tertiary : Theme.alpha(Theme.outlineVariant, 0.45)
                    border.width: 1
                    Behavior on color { ColorAnimation { duration: 150 } }

                    Text {
                        id: syncTxt
                        anchors.centerIn: parent
                        text: popup.syncTheme ? "󰏘 Sync Theme" : "󰏘 Wallpaper Only"
                        color: popup.syncTheme ? Theme.fgTertiaryContainer : Theme.fgMuted
                        font.family: Theme.fontSans
                        font.pixelSize: 10
                        font.weight: Font.DemiBold
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: popup.syncTheme = !popup.syncTheme
                    }
                }
            }

            // Category Filter Tabs
            RowLayout {
                Layout.fillWidth: true
                spacing: 5

                Repeater {
                    model: popup.categories

                    delegate: Rectangle {
                        required property string modelData
                        readonly property bool isCat: popup.selectedCategory === modelData

                        Layout.fillWidth: true
                        height: 26
                        radius: 13
                        color: isCat
                            ? (modelData === "Live" ? Theme.tertiaryContainer : Theme.secondaryContainer)
                            : (catMouse.containsMouse ? Theme.surfaceContainerHigh : Theme.surfaceContainer)
                        Behavior on color { ColorAnimation { duration: 150 } }

                        Text {
                            anchors.centerIn: parent
                            text: modelData === "Live" ? "󰕧 Live" : modelData
                            color: isCat
                                ? (modelData === "Live" ? Theme.fgTertiaryContainer : Theme.fgSecondaryContainer)
                                : Theme.fgMuted
                            font.family: Theme.fontSans
                            font.pixelSize: 11
                            font.weight: isCat ? Font.Bold : Font.Medium
                        }

                        MouseArea {
                            id: catMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: popup.selectedCategory = modelData
                        }
                    }
                }
            }

            // Palette Swatch Preview Strip
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: [Theme.primary, Theme.secondary, Theme.tertiary, Theme.primaryContainer, Theme.surfaceContainerHighest]

                    delegate: Rectangle {
                        required property color modelData
                        Layout.fillWidth: true
                        height: 6
                        radius: 3
                        color: modelData
                    }
                }
            }

            // Wallpaper Thumbnail Grid
            Flickable {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(grid.implicitHeight, 400)
                contentHeight: grid.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                GridLayout {
                    id: grid
                    width: parent.width
                    columns: 2
                    columnSpacing: 12
                    rowSpacing: 12

                    Repeater {
                        model: popup.filteredWallpapers

                        delegate: Rectangle {
                            required property string modelData
                            readonly property bool isCurrent: popup.isWallpaperActive(modelData)
                            readonly property bool liveItem: popup.isVideo(modelData)

                            Layout.fillWidth: true
                            implicitHeight: 124
                            radius: Theme.radiusMd
                            color: Theme.surfaceContainer
                            border.width: isCurrent ? 2 : 1
                            border.color: isCurrent
                                ? Theme.primary
                                : (tileMouse.containsMouse ? Theme.alpha(Theme.primary, 0.75) : Theme.alpha(Theme.outlineVariant, 0.45))
                            clip: true
                            scale: tileMouse.pressed ? 0.97 : 1.0

                            Behavior on border.color { ColorAnimation { duration: 180 } }
                            Behavior on scale { NumberAnimation { duration: 100 } }

                            Image {
                                anchors.fill: parent
                                anchors.margins: isCurrent ? 2 : 1
                                source: popup.thumbFor(modelData)
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                smooth: true
                                sourceSize.width: 440
                                scale: tileMouse.containsMouse ? 1.06 : 1.0
                                Behavior on scale { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
                            }

                            // Glowing LIVE badge for video wallpapers
                            Rectangle {
                                visible: liveItem
                                anchors.top: parent.top
                                anchors.right: parent.right
                                anchors.margins: 8
                                height: 20
                                width: liveLbl.implicitWidth + 14
                                radius: 10
                                color: Theme.alpha(Theme.tertiaryContainer, 0.92)
                                border.color: Theme.tertiary
                                border.width: 1

                                Text {
                                    id: liveLbl
                                    anchors.centerIn: parent
                                    text: "󰕧 LIVE"
                                    color: Theme.fgTertiaryContainer
                                    font.family: Theme.fontSans
                                    font.pixelSize: 9
                                    font.weight: Font.Bold
                                }
                            }

                            Rectangle {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                height: 28
                                color: Theme.alpha(Theme.surfaceContainerLowest, 0.82)

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 10
                                    anchors.rightMargin: 10

                                    Text {
                                        text: popup.baseName(modelData)
                                        color: isCurrent ? Theme.primary : Theme.fgSurface
                                        font.family: Theme.fontSans
                                        font.pixelSize: 11
                                        font.weight: Font.DemiBold
                                        font.capitalization: Font.Capitalize
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }

                                    Text {
                                        visible: isCurrent
                                        text: popup.selectedOutput === "ALL" ? "Active" : popup.selectedOutput
                                        color: Theme.primary
                                        font.family: Theme.fontSans
                                        font.pixelSize: 10
                                        font.weight: Font.Bold
                                    }
                                }
                            }

                            MouseArea {
                                id: tileMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: popup.applyWallpaper(modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
