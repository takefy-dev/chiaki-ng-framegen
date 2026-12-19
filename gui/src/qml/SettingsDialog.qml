import QtCore
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Dialogs

import org.streetpea.chiaking

import "controls" as C

DialogView {
    enum Console {
        PS4,
        PS5
    }
    property int selectedConsole: SettingsDialog.Console.PS5
    property bool quitControllerMapping: true
    id: dialog
    title: qsTr("Settings")
    buttonVisible: false
    function flickContainsItem(flick, item) {
        let current = item;
        while (current) {
            if (current === flick || current === flick.contentItem)
                return true;
            current = current.parent;
        }
        return false;
    }
    function flickVisibilityTarget(flick, item) {
        // Keep the whole setting row (title, description and control) in view, the whole list
        // when the item is a list inside a card, or the row of a list delegate. Otherwise the
        // item itself: sections can be taller than the page, so they are never the target.
        let current = item;
        while (current && current !== flick && current !== flick.contentItem) {
            if (current !== flick && current.contentY !== undefined && current.contentHeight !== undefined)
                return current;
            if (current.defaultText !== undefined && current.resettable !== undefined)
                return current;
            if (current.parent === flick.contentItem)
                return flick.model !== undefined ? current : item;
            current = current.parent;
        }
        return item;
    }
    function ensureItemVisibleInFlick(flick, item) {
        if (!flick || !item || !flickContainsItem(flick, item))
            return;
        const target = flickVisibilityTarget(flick, item);
        const top = target.mapToItem(flick.contentItem, 0, 0).y;
        const bottom = top + target.height;
        if (top < flick.contentY)
            flick.contentY = top;
        else if (bottom > flick.contentY + flick.height)
            flick.contentY = bottom - flick.height;
    }
    function itemIsInsideNestedScrollable(flick, item) {
        let current = item ? item.parent : null;
        while (current && current !== flick && current !== flick.contentItem) {
            if (current.contentY !== undefined && current.contentHeight !== undefined && current !== flick)
                return true;
            current = current.parent;
        }
        return false;
    }
    function nestedScrollableTarget(flick, item) {
        let current = item;
        while (current && current !== flick && current !== flick.contentItem) {
            if (current.contentY !== undefined && current.contentHeight !== undefined && current !== flick)
                return current;
            current = current.parent;
        }
        return item;
    }
    function ensureActiveFocusVisible() {
        const flick = activeSettingsFlick();
        const window = dialog.Window.window;
        if (!flick || !window || !window.activeFocusItem)
            return;
        const target = itemIsInsideNestedScrollable(flick, window.activeFocusItem)
            ? nestedScrollableTarget(flick, window.activeFocusItem)
            : window.activeFocusItem;
        ensureItemVisibleInFlick(flick, target);
    }
    function scrollFlickKeepingItemVisible(flick, item, delta) {
        if (!flick || !item)
            return;
        const maxContentY = Math.max(0, flick.contentHeight - flick.height);
        if (maxContentY <= 0)
            return;
        flick.contentY = Math.max(0, Math.min(maxContentY, flick.contentY + delta));
    }
    function focusCurrentTabFirstItem() {
        let item = null;
        switch (bar.currentIndex) {
        case 0: item = disconnectAction; break;
        case 1: item = hwDecoderCombo; break;
        case 2: item = consoleSelection; break;
        case 3: item = audioOutDevice; break;
        case 4: item = registerNewButton; break;
        case 5: item = resetAllKeys; break;
        case 6: item = controllerMappingChange; break;
        case 7: item = firstRemoteFocusableItem(); break;
        case 8: item = profile; break;
        }
        if (item)
            item.forceActiveFocus(Qt.TabFocusReason);
    }
    function activeSettingsFlick() {
        switch (bar.currentIndex) {
        case 0: return generalFlick;
        case 1: return videoFlick;
        case 2: return streamFlick;
        case 3: return audiowifiFlick;
        case 4: return consolesFlick;
        case 5: return keysFlick;
        case 6: return controllersFlick;
        case 7: return remoteFlick;
        case 8: return configFlick;
        default: return null;
        }
    }

    function firstRemoteFocusableItem() {
        if (openPsnLogin.visible)
            return openPsnLogin;
        if (resetPsnTokens.visible)
            return resetPsnTokens;
        if (holePunchGuessingCheckbox.visible)
            return holePunchGuessingCheckbox;
        if (portGuessCountSlider.visible)
            return portGuessCountSlider;
        if (portGuessSocketSlider.visible)
            return portGuessSocketSlider;
        return remoteFlick;
    }
    // A plain Button drawn like the C.Button family. Used for row actions that carry their own
    // key handling (C.Button's built-in Up/Down handling would run as well).
    component RowButton: Button {
        id: rowButton
        property bool destructive: false
        implicitHeight: 36
        topInset: 0
        bottomInset: 0
        leftPadding: C.Theme.space3
        rightPadding: C.Theme.space3
        topPadding: 0
        bottomPadding: 0
        font.pixelSize: C.Theme.fontSmall
        font.weight: Font.Medium
        font.capitalization: Font.MixedCase
        contentItem: Label {
            text: rowButton.text
            font: rowButton.font
            color: !rowButton.enabled ? C.Theme.textTertiary : rowButton.destructive ? C.Theme.danger : C.Theme.text
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        background: Rectangle {
            implicitWidth: 64
            implicitHeight: 36
            radius: C.Theme.radius
            color: rowButton.down ? C.Theme.hover : rowButton.hovered ? C.Theme.overlay : C.Theme.raised
            border.width: rowButton.visualFocus ? 2 : 1
            border.color: rowButton.visualFocus ? C.Theme.accent : C.Theme.border
            Behavior on color { ColorAnimation { duration: C.Theme.animFast } }
        }
    }

    // Tab with secondary text; the current tab gets primary text and a 2 px accent underline.
    component SettingsTab: TabButton {
        id: settingsTab
        focusPolicy: Qt.NoFocus
        font.pixelSize: C.Theme.fontBody
        font.weight: Font.Medium
        font.capitalization: Font.MixedCase
        leftPadding: C.Theme.space3
        rightPadding: C.Theme.space3
        contentItem: Label {
            text: settingsTab.text
            font: settingsTab.font
            color: settingsTab.checked || settingsTab.hovered ? C.Theme.text : C.Theme.textSecondary
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            Behavior on color { ColorAnimation { duration: C.Theme.animFast } }
        }
        background: Item {
            implicitHeight: 56
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                width: Math.min(parent.width, settingsTab.contentItem.implicitWidth + C.Theme.space4)
                height: 2
                radius: 1
                color: C.Theme.accent
                visible: settingsTab.checked
            }
        }
    }

    Keys.onPressed: (event) => {
        if (event.modifiers)
            return;
        switch (event.key) {
        case Qt.Key_PageUp:
            bar.decrementCurrentIndex();
            event.accepted = true;
            break;
        case Qt.Key_PageDown:
            bar.incrementCurrentIndex();
            event.accepted = true;
            break;
        case Qt.Key_Up:
        {
            const flick = activeSettingsFlick();
            if (!flick || flick.contentHeight <= flick.height || flick.contentY <= 0.001)
                return;
            flick.flick(0, 500);
            event.accepted = true;
            break;
        }
        case Qt.Key_Down:
        {
            const flick = activeSettingsFlick();
            if (!flick || flick.contentHeight <= flick.height || flick.contentY >= flick.contentHeight - flick.height - 0.001)
                return;
            flick.flick(0, -500);
            event.accepted = true;
            break;
        }
        }
    }

    Item {
        TabBar {
            id: bar
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
            }
            leftPadding: C.Theme.space3
            rightPadding: C.Theme.space3
            spacing: 0
            contentHeight: 56
            background: Rectangle {
                color: C.Theme.surface
                Rectangle {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                    height: 1
                    color: C.Theme.border
                }
            }
            contentItem: ListView {
                model: bar.contentModel
                currentIndex: bar.currentIndex
                spacing: bar.spacing
                orientation: ListView.Horizontal
                boundsBehavior: Flickable.StopAtBounds
                flickableDirection: Flickable.AutoFlickIfNeeded
                snapMode: ListView.SnapToItem
                highlightMoveDuration: 0
                highlightRangeMode: ListView.ApplyRange
                preferredHighlightBegin: 48
                preferredHighlightEnd: width - 48
            }
            SettingsTab {
                id: general
                text: qsTr("General")
                Image {
                    anchors {
                        left: general.right
                        verticalCenter: parent.verticalCenter
                        leftMargin: -15
                    }
                    width: 28
                    height: 28
                    sourceSize: Qt.size(width, height)
                    source: "qrc:/icons/l1.svg"
                    visible: bar.currentIndex == 1
                }
            }

            SettingsTab {
                id: video
                text: qsTr("Video")
                Image {
                    anchors {
                        right: video.left
                        verticalCenter: parent.verticalCenter
                        rightMargin: -15
                    }
                    width: 28
                    height: 28
                    sourceSize: Qt.size(width, height)
                    source: "qrc:/icons/r1.svg"
                    visible: bar.currentIndex == 0
                }
                Image {
                    anchors {
                        left: video.right
                        verticalCenter: parent.verticalCenter
                        leftMargin: -15
                    }
                    width: 28
                    height: 28
                    sourceSize: Qt.size(width, height)
                    source: "qrc:/icons/l1.svg"
                    visible: bar.currentIndex == 2
                }
            }

            SettingsTab {
                id: stream
                text: qsTr("Stream")
                Image {
                    anchors {
                        right: stream.left
                        verticalCenter: parent.verticalCenter
                        rightMargin: -15
                    }
                    width: 28
                    height: 28
                    sourceSize: Qt.size(width, height)
                    source: "qrc:/icons/r1.svg"
                    visible: bar.currentIndex == 1
                }
                Image {
                    anchors {
                        left: stream.right
                        verticalCenter: parent.verticalCenter
                        leftMargin: -15
                    }
                    width: 28
                    height: 28
                    sourceSize: Qt.size(width, height)
                    source: "qrc:/icons/l1.svg"
                    visible: bar.currentIndex == 3
                }
            }

            SettingsTab {
                text: qsTr("Audio/Wi-Fi")
                id: audio
                Image {
                    anchors {
                        right: audio.left
                        verticalCenter: parent.verticalCenter
                        rightMargin: -15
                    }
                    width: 28
                    height: 28
                    sourceSize: Qt.size(width, height)
                    source: "qrc:/icons/r1.svg"
                    visible: bar.currentIndex == 2
                }
                Image {
                    anchors {
                        left: audio.right
                        verticalCenter: parent.verticalCenter
                        leftMargin: -15
                    }
                    width: 28
                    height: 28
                    sourceSize: Qt.size(width, height)
                    source: "qrc:/icons/l1.svg"
                    visible: bar.currentIndex == 4
                }
            }

            SettingsTab {
                text: qsTr("Consoles")
                id: consoles
                Image {
                    anchors {
                        right: consoles.left
                        verticalCenter: parent.verticalCenter
                        rightMargin: -15
                    }
                    width: 28
                    height: 28
                    sourceSize: Qt.size(width, height)
                    source: "qrc:/icons/r1.svg"
                    visible: bar.currentIndex == 3
                }
                Image {
                    anchors {
                        left: consoles.right
                        verticalCenter: parent.verticalCenter
                        leftMargin: -15
                    }
                    width: 28
                    height: 28
                    sourceSize: Qt.size(width, height)
                    source: "qrc:/icons/l1.svg"
                    visible: bar.currentIndex == 5
                }
            }

            SettingsTab {
                text: qsTr("Keys")
                id: keys
                Image {
                    anchors {
                        right: keys.left
                        verticalCenter: parent.verticalCenter
                        rightMargin: -15
                    }
                    width: 28
                    height: 28
                    sourceSize: Qt.size(width, height)
                    source: "qrc:/icons/r1.svg"
                    visible: bar.currentIndex == 4
                }
                Image {
                    anchors {
                        left: keys.right
                        verticalCenter: parent.verticalCenter
                        leftMargin: -15
                    }
                    width: 28
                    height: 28
                    sourceSize: Qt.size(width, height)
                    source: "qrc:/icons/l1.svg"
                    visible: bar.currentIndex == 6
                }
            }

            SettingsTab {
                text: qsTr("Controllers")
                id: controllers
                Image {
                    anchors {
                        right: controllers.left
                        verticalCenter: parent.verticalCenter
                        rightMargin: -15
                    }
                    width: 28
                    height: 28
                    sourceSize: Qt.size(width, height)
                    source: "qrc:/icons/r1.svg"
                    visible: bar.currentIndex == 5
                }
                Image {
                    anchors {
                        left: controllers.right
                        verticalCenter: parent.verticalCenter
                        leftMargin: -15
                    }
                    width: 28
                    height: 28
                    sourceSize: Qt.size(width, height)
                    source: "qrc:/icons/l1.svg"
                    visible: bar.currentIndex == 7
                }
            }

            SettingsTab {
                text: qsTr("Remote")
                id: remote
                Image {
                    anchors {
                        right: remote.left
                        verticalCenter: parent.verticalCenter
                        rightMargin: -15
                    }
                    width: 28
                    height: 28
                    sourceSize: Qt.size(width, height)
                    source: "qrc:/icons/r1.svg"
                    visible: bar.currentIndex == 6
                }
                Image {
                    anchors {
                        left: remote.right
                        verticalCenter: parent.verticalCenter
                        leftMargin: -15
                    }
                    width: 28
                    height: 28
                    sourceSize: Qt.size(width, height)
                    source: "qrc:/icons/l1.svg"
                    visible: bar.currentIndex == 8
                }
            }

            SettingsTab {
                text: qsTr("Config")
                id: config
                Image {
                    anchors {
                        left: config.left
                        verticalCenter: parent.verticalCenter
                        leftMargin: -15
                    }
                    width: 28
                    height: 28
                    sourceSize: Qt.size(width, height)
                    source: "qrc:/icons/r1.svg"
                    visible: bar.currentIndex == 7
                }
            }
        }

        StackLayout {
            anchors {
                top: bar.bottom
                left: parent.left
                right: parent.right
                bottom: parent.bottom
            }
            currentIndex: bar.currentIndex
            onCurrentIndexChanged: {
                dialog.focusCurrentTabFirstItem()
                Qt.callLater(dialog.ensureActiveFocusVisible)
            }

            Item {
                // General
                C.SettingsPage {
                    id: generalFlick
                    anchors.fill: parent

                    C.Section {
                        id: generalLayout
                        title: qsTr("Session")

                        C.SettingRow {
                            title: qsTr("When you disconnect")
                            description: qsTr("What the console does when you leave a stream.")
                            modified: Chiaki.settings.disconnectAction != 2
                            defaultText: qsTr("Ask")
                            onReset: Chiaki.settings.disconnectAction = 2

                            C.ComboBox {
                                id: disconnectAction
                                Layout.preferredWidth: 320
                                firstInFocusChain: true
                                model: [qsTr("Do nothing"), qsTr("Enter sleep mode"), qsTr("Ask")]
                                currentIndex: Chiaki.settings.disconnectAction
                                onActivated: index => Chiaki.settings.disconnectAction = index
                            }
                        }

                        C.SettingRow {
                            title: qsTr("When this device sleeps")
                            description: qsTr("What the console does when this device suspends.")
                            modified: Chiaki.settings.suspendAction != 0
                            defaultText: qsTr("Do nothing")
                            onReset: Chiaki.settings.suspendAction = 0

                            C.ComboBox {
                                Layout.preferredWidth: 320
                                model: [qsTr("Do nothing"), qsTr("Enter sleep mode")]
                                currentIndex: Chiaki.settings.suspendAction
                                onActivated: index => Chiaki.settings.suspendAction = index
                            }
                        }
                    }

                    C.Section {
                        title: qsTr("Steam Deck")
                        visible: (typeof Chiaki.settings.steamDeckHaptics !== "undefined") || (typeof Chiaki.settings.verticalDeck !== "undefined")

                        C.SettingRow {
                            title: qsTr("True haptics")
                            description: qsTr("Better quality, but noisier.")
                            visible: (typeof Chiaki.settings.steamDeckHaptics !== "undefined")
                            modified: (typeof Chiaki.settings.steamDeckHaptics !== "undefined") && Chiaki.settings.steamDeckHaptics
                            defaultText: qsTr("Off")
                            onReset: Chiaki.settings.steamDeckHaptics = false

                            C.CheckBox {
                                checked: {
                                    if(typeof Chiaki.settings.steamDeckHaptics !== "undefined")
                                        Chiaki.settings.steamDeckHaptics
                                    else
                                        false
                                }
                                onToggled: Chiaki.settings.steamDeckHaptics = checked
                                visible: (typeof Chiaki.settings.steamDeckHaptics !== "undefined")
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Vertical orientation")
                            description: qsTr("Hold the Steam Deck vertically for motion controls.")
                            visible: typeof Chiaki.settings.verticalDeck !== "undefined"
                            modified: (typeof Chiaki.settings.verticalDeck !== "undefined") && Chiaki.settings.verticalDeck
                            defaultText: qsTr("Off")
                            onReset: Chiaki.settings.verticalDeck = false

                            C.CheckBox {
                                checked: {
                                    if(typeof Chiaki.settings.verticalDeck !== "undefined")
                                        Chiaki.settings.verticalDeck
                                    else
                                        false
                                }
                                onToggled: Chiaki.settings.verticalDeck = checked
                                visible: typeof Chiaki.settings.verticalDeck !== "undefined"
                            }
                        }
                    }

                    C.Section {
                        title: qsTr("Stream")

                        C.SettingRow {
                            title: qsTr("Audio and video")
                            description: qsTr("Turn audio or video off for the stream.")
                            modified: Chiaki.settings.audioVideoDisabled != 0
                            defaultText: qsTr("Both enabled")
                            onReset: Chiaki.settings.audioVideoDisabled = 0

                            C.ComboBox {
                                Layout.preferredWidth: 320
                                model: [qsTr("Audio and video enabled"), qsTr("Audio disabled"), qsTr("Video disabled"), qsTr("Audio and video disabled")]
                                currentIndex: Chiaki.settings.audioVideoDisabled
                                onActivated: index => Chiaki.settings.audioVideoDisabled = index
                            }
                        }
                    }

                    C.Section {
                        title: qsTr("Logs")

                        C.SettingRow {
                            title: qsTr("Log folder")
                            description: Chiaki.settings.logDirectory

                            C.Button {
                                id: openButton
                                text: qsTr("Open")
                                onClicked: Qt.openUrlExternally("file://" + Chiaki.settings.logDirectory);
                            }
                        }
                    }

                    C.Section {
                        title: qsTr("Interface")

                        C.SettingRow {
                            title: qsTr("Streamer mode")
                            description: qsTr("Hides private information on screen.")
                            modified: Chiaki.settings.streamerMode
                            defaultText: qsTr("Off")
                            onReset: Chiaki.settings.streamerMode = false

                            C.CheckBox {
                                id: streamerMode
                                checked: Chiaki.settings.streamerMode
                                onToggled: Chiaki.settings.streamerMode = !Chiaki.settings.streamerMode
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Stream menu shortcut")
                            description: qsTr("Open the stream menu with a button combo.")
                            modified: !Chiaki.settings.streamMenuEnabled
                            defaultText: qsTr("On")
                            onReset: Chiaki.settings.streamMenuEnabled = true

                            C.CheckBox {
                                id: streamMenu
                                checked: Chiaki.settings.streamMenuEnabled
                                onToggled: Chiaki.settings.streamMenuEnabled = !Chiaki.settings.streamMenuEnabled
                                KeyNavigation.priority: KeyNavigation.BeforeItem
                                KeyNavigation.up: streamerMode
                                KeyNavigation.left: streamMenu
                                KeyNavigation.right: streamMenu
                                KeyNavigation.down: {
                                    if(streamMenuShortcut1.visible)
                                        streamMenuShortcut1
                                    else
                                        streamMenu
                                }
                            }
                        }

                        C.SettingRow {
                            visible: Chiaki.settings.streamMenuEnabled
                            stacked: true
                            title: qsTr("Shortcut combo")
                            description: qsTr("Press these buttons together during a stream.")
                            modified: Chiaki.settings.streamMenuShortcut1 != 9 || Chiaki.settings.streamMenuShortcut2 != 10 || Chiaki.settings.streamMenuShortcut3 != 11 || Chiaki.settings.streamMenuShortcut4 != 12
                            defaultText: qsTr("L1 + R1 + L3 + R3")
                            onReset: {
                                Chiaki.settings.streamMenuShortcut1 = 9
                                Chiaki.settings.streamMenuShortcut2 = 10
                                Chiaki.settings.streamMenuShortcut3 = 11
                                Chiaki.settings.streamMenuShortcut4 = 12
                            }

                            C.ComboBox {
                                id: streamMenuShortcut1
                                Layout.fillWidth: true
                                Layout.preferredWidth: 160
                                implicitContentWidthPolicy: ComboBox.WidestText
                                firstInFocusChain: false
                                model: [qsTr("Not used"), qsTr("Cross"), qsTr("Moon"), qsTr("Box"), qsTr("Pyramid"), qsTr("D-pad left"), qsTr("D-pad right"), qsTr("D-pad up"), qsTr("D-pad down"), qsTr("L1"), qsTr("R1"), qsTr("L3"), qsTr("R3"), qsTr("Options"), qsTr("Share"), qsTr("Touchpad"), qsTr("PS")]
                                currentIndex: Chiaki.settings.streamMenuShortcut1
                                onActivated: index => Chiaki.settings.streamMenuShortcut1 = index
                                KeyNavigation.priority: {
                                    if(!popup.visible)
                                        KeyNavigation.BeforeItem
                                    else
                                        KeyNavigation.AfterItem
                                }
                                KeyNavigation.up: streamMenu
                                KeyNavigation.down: streamMenuShortcut1
                                KeyNavigation.left: streamMenuShortcut1
                                KeyNavigation.right: streamMenuShortcut2
                            }

                            Label {
                                text: "+"
                                color: C.Theme.textTertiary
                                font.pixelSize: C.Theme.fontBody
                            }

                            C.ComboBox {
                                id: streamMenuShortcut2
                                Layout.fillWidth: true
                                Layout.preferredWidth: 160
                                implicitContentWidthPolicy: ComboBox.WidestText
                                firstInFocusChain: false
                                model: [qsTr("Not used"), qsTr("Cross"), qsTr("Moon"), qsTr("Box"), qsTr("Pyramid"), qsTr("D-pad left"), qsTr("D-pad right"), qsTr("D-pad up"), qsTr("D-pad down"), qsTr("L1"), qsTr("R1"), qsTr("L3"), qsTr("R3"), qsTr("Options"), qsTr("Share"), qsTr("Touchpad"), qsTr("PS")]
                                currentIndex: Chiaki.settings.streamMenuShortcut2
                                onActivated: index => Chiaki.settings.streamMenuShortcut2 = index
                                KeyNavigation.priority: {
                                    if(!popup.visible)
                                        KeyNavigation.BeforeItem
                                    else
                                        KeyNavigation.AfterItem
                                }
                                KeyNavigation.up: streamMenu
                                KeyNavigation.down: streamMenuShortcut2
                                KeyNavigation.left: streamMenuShortcut1
                                KeyNavigation.right: streamMenuShortcut3
                            }

                            Label {
                                text: "+"
                                color: C.Theme.textTertiary
                                font.pixelSize: C.Theme.fontBody
                            }

                            C.ComboBox {
                                id: streamMenuShortcut3
                                Layout.fillWidth: true
                                Layout.preferredWidth: 160
                                implicitContentWidthPolicy: ComboBox.WidestText
                                firstInFocusChain: false
                                model: [qsTr("Not used"), qsTr("Cross"), qsTr("Moon"), qsTr("Box"), qsTr("Pyramid"), qsTr("D-pad left"), qsTr("D-pad right"), qsTr("D-pad up"), qsTr("D-pad down"), qsTr("L1"), qsTr("R1"), qsTr("L3"), qsTr("R3"), qsTr("Options"), qsTr("Share"), qsTr("Touchpad"), qsTr("PS")]
                                currentIndex: Chiaki.settings.streamMenuShortcut3
                                onActivated: index => Chiaki.settings.streamMenuShortcut3 = index
                                KeyNavigation.priority: {
                                    if(!popup.visible)
                                        KeyNavigation.BeforeItem
                                    else
                                        KeyNavigation.AfterItem
                                }
                                KeyNavigation.up: streamMenu
                                KeyNavigation.down: streamMenuShortcut3
                                KeyNavigation.left: streamMenuShortcut2
                                KeyNavigation.right: streamMenuShortcut4
                            }

                            Label {
                                text: "+"
                                color: C.Theme.textTertiary
                                font.pixelSize: C.Theme.fontBody
                            }

                            C.ComboBox {
                                id: streamMenuShortcut4
                                Layout.fillWidth: true
                                Layout.preferredWidth: 160
                                implicitContentWidthPolicy: ComboBox.WidestText
                                firstInFocusChain: false
                                model: [qsTr("Not used"), qsTr("Cross"), qsTr("Moon"), qsTr("Box"), qsTr("Pyramid"), qsTr("D-pad left"), qsTr("D-pad right"), qsTr("D-pad up"), qsTr("D-pad down"), qsTr("L1"), qsTr("R1"), qsTr("L3"), qsTr("R3"), qsTr("Options"), qsTr("Share"), qsTr("Touchpad"), qsTr("PS")]
                                currentIndex: Chiaki.settings.streamMenuShortcut4
                                onActivated: index => Chiaki.settings.streamMenuShortcut4 = index
                                KeyNavigation.priority: {
                                    if(!popup.visible)
                                        KeyNavigation.BeforeItem
                                    else
                                        KeyNavigation.AfterItem
                                }
                                KeyNavigation.up: streamMenu
                                KeyNavigation.down: streamMenuShortcut4
                                KeyNavigation.left: streamMenuShortcut3
                                KeyNavigation.right: streamMenuShortcut4
                            }
                        }
                    }
                }
            }

            Item {
                // Video
                C.SettingsPage {
                    id: videoFlick
                    anchors.fill: parent

                    C.Section {
                        id: videoGrid
                        title: qsTr("Decoding")

                        C.SettingRow {
                            stacked: true
                            title: qsTr("Hardware decoder")
                            description: qsTr("Auto picks the best decoder for this device.")
                            modified: Chiaki.settings.decoder !== "auto" || !Chiaki.settings.useZeroCopy
                            defaultText: qsTr("Auto, zero-copy on")
                            onReset: {
                                Chiaki.settings.decoder = "auto"
                                Chiaki.settings.useZeroCopy = true
                            }

                            C.ComboBox {
                                id: hwDecoderCombo
                                Layout.preferredWidth: 260
                                model: Chiaki.settings.availableDecoders
                                currentIndex: Math.max(0, model.indexOf(Chiaki.settings.decoder))
                                KeyNavigation.priority: KeyNavigation.BeforeItem
                                KeyNavigation.up: hwDecoderCombo
                                KeyNavigation.right: zeroCopyCheck
                                KeyNavigation.down: Chiaki.settings.frameGenAvailable ? frameGenModeCombo : windowTypeCombo
                                onActivated: (index) => Chiaki.settings.decoder = index ? model[index] : ""
                            }

                            C.CheckBox {
                                id: zeroCopyCheck
                                Layout.leftMargin: C.Theme.space2
                                text: qsTr("Zero-copy")
                                KeyNavigation.priority: KeyNavigation.BeforeItem
                                KeyNavigation.up: zeroCopyCheck
                                KeyNavigation.left: hwDecoderCombo
                                KeyNavigation.right: zeroCopyCheck
                                KeyNavigation.down: Chiaki.settings.frameGenAvailable ? frameGenModeCombo : windowTypeCombo
                                checked: Chiaki.settings.useZeroCopy
                                onToggled: Chiaki.settings.useZeroCopy = checked
                            }

                            Item { Layout.fillWidth: true }
                        }

                        C.SettingRow {
                            visible: Chiaki.settings.frameGenAvailable
                            title: qsTr("Frame generation")
                            description: Chiaki.settings.frameGenMode === 2
                                ? qsTr("On 1080p streams, generate extra frames at 720p for lower delay. Original frames stay at 1080p.")
                                : Chiaki.settings.frameGenMode === 1
                                    ? qsTr("Smooth 30 fps games to 60 fps at the full stream resolution.")
                                    : qsTr("Show only original frames for the lowest delay.")
                            modified: Chiaki.settings.frameGenMode !== 1
                            defaultText: qsTr("Quality")
                            onReset: Chiaki.settings.frameGenMode = 1

                            C.ComboBox {
                                id: frameGenModeCombo
                                Layout.preferredWidth: 240
                                model: [qsTr("Off"), qsTr("Quality"), qsTr("Performance")]
                                currentIndex: Chiaki.settings.frameGenMode
                                onActivated: (index) => Chiaki.settings.frameGenMode = index
                                KeyNavigation.up: hwDecoderCombo
                                KeyNavigation.down: windowTypeCombo
                            }
                        }
                    }

                    C.Section {
                        title: qsTr("Window")

                        C.SettingRow {
                            title: qsTr("Window type")
                            description: windowTypeCombo.currentIndex == 4 ? qsTr("Adjust the zoom with the slider in the stream menu.") : ""
                            modified: Chiaki.settings.windowType != 3
                            defaultText: qsTr("Fullscreen")
                            onReset: Chiaki.settings.windowType = 3

                            C.ComboBox {
                                id: windowTypeCombo
                                Layout.preferredWidth: 320
                                popup.width: 500
                                model: [qsTr("Stream resolution"), qsTr("Custom resolution"), qsTr("Adjust resolution manually"), qsTr("Fullscreen"), qsTr("Zoom"), qsTr("Stretch")]
                                currentIndex: Chiaki.settings.windowType
                                onActivated: (index) => Chiaki.settings.windowType = index;
                            }
                        }

                        C.SettingRow {
                            visible: Chiaki.settings.windowType == 1
                            title: qsTr("Custom width")
                            description: qsTr("In pixels, up to 9999.")
                            modified: Chiaki.settings.customResolutionWidth != 1920
                            defaultText: qsTr("1920")
                            onReset: {
                                Chiaki.settings.customResolutionWidth = 1920
                                customResolutionWidth.text = Chiaki.settings.customResolutionWidth
                            }

                            C.TextField {
                                id: customResolutionWidth
                                Layout.preferredWidth: 160
                                horizontalAlignment: TextInput.AlignRight
                                font.features: { "tnum": 1 }
                                visible: Chiaki.settings.windowType == 1
                                text: Chiaki.settings.customResolutionWidth
                                Material.accent: text && !validate() ? Material.Red : undefined
                                onEditingFinished: {
                                    if (validate()) {
                                        Chiaki.settings.customResolutionWidth = parseInt(text);
                                    } else {
                                        Chiaki.settings.customResolutionWidth = 0;
                                        text = "";
                                    }
                                }
                                function validate() {
                                    var num = parseInt(text);
                                    return num >= 0 && num <= 9999;
                                }
                            }
                        }

                        C.SettingRow {
                            visible: Chiaki.settings.windowType == 1
                            title: qsTr("Custom height")
                            description: qsTr("In pixels, up to 9999.")
                            modified: Chiaki.settings.customResolutionHeight != 1080
                            defaultText: qsTr("1080")
                            onReset: {
                                Chiaki.settings.customResolutionHeight = 1080
                                customResolutionHeight.text = Chiaki.settings.customResolutionHeight
                            }

                            C.TextField {
                                id: customResolutionHeight
                                Layout.preferredWidth: 160
                                horizontalAlignment: TextInput.AlignRight
                                font.features: { "tnum": 1 }
                                visible: Chiaki.settings.windowType == 1
                                text: Chiaki.settings.customResolutionHeight
                                Material.accent: text && !validate() ? Material.Red : undefined
                                onEditingFinished: {
                                    if (validate()) {
                                        Chiaki.settings.customResolutionHeight = parseInt(text);
                                    } else {
                                        Chiaki.settings.customResolutionHeight = 0;
                                        text = "";
                                    }
                                }
                                function validate() {
                                    var num = parseInt(text);
                                    return num >= 0 && num <= 9999;
                                }
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Double-click for fullscreen")
                            description: qsTr("Double-click the stream to toggle fullscreen.")
                            modified: Chiaki.settings.fullscreenDoubleClick
                            defaultText: qsTr("Off")
                            onReset: Chiaki.settings.fullscreenDoubleClick = false

                            C.CheckBox {
                                checked: Chiaki.settings.fullscreenDoubleClick
                                onToggled: Chiaki.settings.fullscreenDoubleClick = checked
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Hide cursor")
                            description: qsTr("Hide the mouse pointer during a stream.")
                            modified: !Chiaki.settings.hideCursor
                            defaultText: qsTr("On")
                            onReset: Chiaki.settings.hideCursor = true

                            C.CheckBox {
                                checked: Chiaki.settings.hideCursor
                                onToggled: Chiaki.settings.hideCursor = !Chiaki.settings.hideCursor
                            }
                        }
                    }

                    C.Section {
                        title: qsTr("Rendering")

                        C.SettingRow {
                            title: qsTr("Vertical sync")
                            description: Chiaki.window.runtimeRendererBackend === 1 ? qsTr("Changing this restarts the app.") : qsTr("Prevents tearing, adds a little latency.")
                            modified: Chiaki.settings.vSyncEnabled
                            defaultText: qsTr("Off")
                            resettable: false

                            C.CheckBox {
                                checked: Chiaki.settings.vSyncEnabled
                                onClicked: {
                                    Chiaki.settings.vSyncEnabled = checked
                                    if (Chiaki.window.runtimeRendererBackend === 1 && Chiaki.settings.restartApplication())
                                        Qt.quit()
                                }
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Render preset")
                            description: qsTr("Higher quality needs a faster GPU.")
                            modified: Chiaki.settings.videoPreset != 2
                            defaultText: qsTr("High quality")
                            resettable: false

                            C.ComboBox {
                                Layout.preferredWidth: 380
                                popup.width: 460
                                model: [qsTr("Fast"), qsTr("Default"), qsTr("High quality"), qsTr("High quality + spatial upscaling"), qsTr("High quality + advanced spatial upscaling"), qsTr("Custom")]
                                currentIndex: Chiaki.settings.videoPreset
                                onActivated: (index) => {
                                    Chiaki.settings.videoPreset = index;
                                    switch (index) {
                                    case 0: Chiaki.window.videoPreset = ChiakiWindow.VideoPreset.Fast; break;
                                    case 1: Chiaki.window.videoPreset = ChiakiWindow.VideoPreset.Default; break;
                                    case 2: Chiaki.window.videoPreset = ChiakiWindow.VideoPreset.HighQuality; break;
                                    case 3: Chiaki.window.videoPreset = ChiakiWindow.VideoPreset.HighQualitySpatial; break;
                                    case 4: Chiaki.window.videoPreset = ChiakiWindow.VideoPreset.HighQualityAdvancedSpatial; break;
                                    case 5: Chiaki.window.videoPreset = ChiakiWindow.VideoPreset.Custom; break;
                                    }
                                }
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Frame delivery")
                            description: qsTr("Changing this restarts the app.")
                            modified: !Chiaki.settings.directFrameMapping
                            defaultText: qsTr("Direct mapping")
                            resettable: false

                            C.ComboBox {
                                Layout.preferredWidth: 320
                                model: [qsTr("Direct mapping"), qsTr("Frame queue")]
                                currentIndex: Chiaki.settings.directFrameMapping ? 0 : 1
                                onActivated: (index) => {
                                    const direct = index === 0;
                                    if (direct === Chiaki.settings.directFrameMapping)
                                        return;
                                    Chiaki.settings.directFrameMapping = direct;
                                    if (Chiaki.settings.restartApplication())
                                        Qt.quit();
                                }
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Frame mixer")
                            description: Chiaki.settings.directFrameMapping ? qsTr("Only used with the frame queue.") : qsTr("Blends frames when the stream and display rates differ.")
                            enabled: !Chiaki.settings.directFrameMapping
                            modified: !Chiaki.settings.directFrameMapping && Chiaki.settings.placeboFrameMixer != 0
                            defaultText: qsTr("None")
                            onReset: Chiaki.settings.placeboFrameMixer = 0

                            C.ComboBox {
                                Layout.preferredWidth: 320
                                model: [qsTr("None"), qsTr("Oversample"), qsTr("Hermite"), qsTr("Linear"), qsTr("Cubic")]
                                enabled: !Chiaki.settings.directFrameMapping
                                currentIndex: Chiaki.settings.directFrameMapping ? 0 : Chiaki.settings.placeboFrameMixer
                                onActivated: index => Chiaki.settings.placeboFrameMixer = index
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Renderer backend")
                            description: qsTr("Changing this restarts the app.")
                            modified: Chiaki.settings.rendererBackend != 0
                            defaultText: qsTr("Vulkan")
                            resettable: false

                            C.ComboBox {
                                Layout.preferredWidth: 320
                                model: [qsTr("Vulkan"), qsTr("OpenGL")]
                                currentIndex: Chiaki.settings.rendererBackend
                                onActivated: (index) => {
                                    if (index === Chiaki.settings.rendererBackend)
                                        return;
                                    Chiaki.settings.rendererBackend = index;
                                    if (Chiaki.settings.restartApplication())
                                        Qt.quit();
                                }
                            }
                        }

                        C.SettingRow {
                            visible: Chiaki.settings.rendererBackend == 0
                            title: qsTr("Vulkan deferred swap")
                            modified: Chiaki.settings.vulkanDeferredSwap
                            defaultText: qsTr("Off")
                            onReset: Chiaki.settings.vulkanDeferredSwap = false

                            C.CheckBox {
                                checked: Chiaki.settings.vulkanDeferredSwap
                                onToggled: Chiaki.settings.vulkanDeferredSwap = checked
                                visible: Chiaki.settings.rendererBackend == 0
                            }
                        }

                        C.SettingRow {
                            visible: Chiaki.window.videoPreset == ChiakiWindow.VideoPreset.Custom
                            title: qsTr("Custom renderer settings")
                            description: qsTr("Scaling, debanding and other options for the Custom preset.")

                            C.Button {
                                id: customRendererSettings
                                text: qsTr("Open")
                                onClicked: root.showPlaceboSettingsDialog()
                                visible: Chiaki.window.videoPreset == ChiakiWindow.VideoPreset.Custom
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Display settings")
                            description: qsTr("Color output and HDR brightness for this screen.")

                            C.Button {
                                id: displaySettings
                                text: qsTr("Open")
                                onClicked: root.showDisplaySettingsDialog()
                                lastInFocusChain: true
                            }
                        }
                    }
                }
            }

            Item {
                // Stream
                C.SettingsPage {
                    id: streamFlick
                    anchors.fill: parent

                    C.Section {
                        id: streamGrid
                        title: qsTr("Console")

                        C.SettingRow {
                            title: qsTr("Settings for")
                            description: qsTr("PS4 and PS5 keep separate stream quality settings.")

                            C.ComboBox {
                                id: consoleSelection
                                Layout.preferredWidth: 240
                                model: [qsTr("PS4"), qsTr("PS5")]
                                currentIndex: selectedConsole
                                onActivated: (index) => selectedConsole = index
                                firstInFocusChain: true
                                KeyNavigation.priority: {
                                    if(!popup.visible)
                                        KeyNavigation.BeforeItem
                                    else
                                        KeyNavigation.AfterItem
                                }
                                KeyNavigation.down: {
                                    if(selectedConsole == SettingsDialog.Console.PS4)
                                        resolutionLocalPS4
                                    else
                                        resolutionLocalPS5

                                }

                            }
                        }
                    }

                    C.Section {
                        title: selectedConsole == SettingsDialog.Console.PS4 ? qsTr("PS4 stream quality") : qsTr("PS5 stream quality")
                        description: qsTr("Local is your home network. Remote is streaming over the internet.")

                        Item {
                            Layout.fillWidth: true
                            implicitHeight: qualityColumns.implicitHeight + C.Theme.space4
                            RowLayout {
                                id: qualityColumns
                                anchors { right: parent.right; bottom: parent.bottom; rightMargin: C.Theme.space5 }
                                spacing: C.Theme.space3
                                Label {
                                    Layout.preferredWidth: 240
                                    leftPadding: C.Theme.space4
                                    text: qsTr("Local")
                                    font.pixelSize: C.Theme.fontCaption
                                    font.weight: Font.DemiBold
                                    font.letterSpacing: 0.4
                                    font.capitalization: Font.AllUppercase
                                    color: C.Theme.textTertiary
                                }
                                Label {
                                    Layout.preferredWidth: 240
                                    leftPadding: C.Theme.space4
                                    text: qsTr("Remote")
                                    font.pixelSize: C.Theme.fontCaption
                                    font.weight: Font.DemiBold
                                    font.letterSpacing: 0.4
                                    font.capitalization: Font.AllUppercase
                                    color: C.Theme.textTertiary
                                }
                            }
                        }

                        C.SettingRow {
                            showDivider: false
                            title: qsTr("Resolution")
                            modified: selectedConsole == SettingsDialog.Console.PS4
                                      ? (Chiaki.settings.resolutionLocalPS4 != 3 || Chiaki.settings.resolutionRemotePS4 != 3)
                                      : (Chiaki.settings.resolutionLocalPS5 != 4 || Chiaki.settings.resolutionRemotePS5 != 3)
                            defaultText: selectedConsole == SettingsDialog.Console.PS4 ? qsTr("720p local, 720p remote") : qsTr("1080p local, 720p remote")
                            onReset: {
                                if (selectedConsole == SettingsDialog.Console.PS4) {
                                    Chiaki.settings.resolutionLocalPS4 = 3
                                    Chiaki.settings.bitrateLocalPS4 = 0
                                    Chiaki.settings.resolutionRemotePS4 = 3
                                    Chiaki.settings.bitrateRemotePS4 = 0
                                } else {
                                    Chiaki.settings.resolutionLocalPS5 = 4
                                    Chiaki.settings.bitrateLocalPS5 = 0
                                    Chiaki.settings.resolutionRemotePS5 = 3
                                    Chiaki.settings.bitrateRemotePS5 = 0
                                }
                            }

                            C.ComboBox {
                                id: resolutionLocalPS4
                                Layout.preferredWidth: 240
                                model: [qsTr("360p"), qsTr("540p"), qsTr("720p"), qsTr("1080p (PS4 Pro)")]
                                currentIndex: Chiaki.settings.resolutionLocalPS4 - 1
                                onActivated: (index) => {
                                    Chiaki.settings.resolutionLocalPS4 = index + 1
                                    Chiaki.settings.bitrateLocalPS4 = 0
                                }
                                visible: selectedConsole == SettingsDialog.Console.PS4
                                KeyNavigation.right: resolutionRemotePS4
                                KeyNavigation.down: fpsLocalPS4
                                KeyNavigation.up: consoleSelection
                                KeyNavigation.priority: {
                                    if(!popup.visible)
                                        KeyNavigation.BeforeItem
                                    else
                                        KeyNavigation.AfterItem
                                }
                            }

                            C.ComboBox {
                                id: resolutionRemotePS4
                                Layout.preferredWidth: 240
                                model: [qsTr("360p"), qsTr("540p"), qsTr("720p"), qsTr("1080p (PS4 Pro)")]
                                currentIndex: Chiaki.settings.resolutionRemotePS4 - 1
                                onActivated: (index) => {
                                    Chiaki.settings.resolutionRemotePS4 = index + 1
                                    Chiaki.settings.bitrateRemotePS4 = 0
                                }
                                visible: selectedConsole == SettingsDialog.Console.PS4
                                KeyNavigation.left: resolutionLocalPS4
                                KeyNavigation.down: fpsRemotePS4
                                KeyNavigation.up: consoleSelection
                                KeyNavigation.priority: {
                                    if(!popup.visible)
                                        KeyNavigation.BeforeItem
                                    else
                                        KeyNavigation.AfterItem
                                }
                            }

                            C.ComboBox {
                                id: resolutionLocalPS5
                                Layout.preferredWidth: 240
                                model: [qsTr("360p"), qsTr("540p"), qsTr("720p"), qsTr("1080p")]
                                currentIndex: Chiaki.settings.resolutionLocalPS5 - 1
                                onActivated: (index) => {
                                    Chiaki.settings.resolutionLocalPS5 = index + 1
                                    Chiaki.settings.bitrateLocalPS5 = 0
                                }
                                visible: selectedConsole == SettingsDialog.Console.PS5
                                KeyNavigation.right: resolutionRemotePS5
                                KeyNavigation.up: consoleSelection
                                KeyNavigation.down: fpsLocalPS5
                                KeyNavigation.priority: {
                                    if(!popup.visible)
                                        KeyNavigation.BeforeItem
                                    else
                                        KeyNavigation.AfterItem
                                }
                            }

                            C.ComboBox {
                                id: resolutionRemotePS5
                                Layout.preferredWidth: 240
                                model: [qsTr("360p"), qsTr("540p"), qsTr("720p"), qsTr("1080p")]
                                currentIndex: Chiaki.settings.resolutionRemotePS5 - 1
                                onActivated: (index) => {
                                    Chiaki.settings.resolutionRemotePS5 = index + 1
                                    Chiaki.settings.bitrateRemotePS5 = 0
                                }
                                visible: selectedConsole == SettingsDialog.Console.PS5
                                KeyNavigation.left: resolutionLocalPS5
                                KeyNavigation.up: consoleSelection
                                KeyNavigation.down: fpsRemotePS5
                                KeyNavigation.priority: {
                                    if(!popup.visible)
                                        KeyNavigation.BeforeItem
                                    else
                                        KeyNavigation.AfterItem
                                }
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Frame rate")
                            modified: selectedConsole == SettingsDialog.Console.PS4
                                      ? (Chiaki.settings.fpsLocalPS4 != 60 || Chiaki.settings.fpsRemotePS4 != 60)
                                      : (Chiaki.settings.fpsLocalPS5 != 60 || Chiaki.settings.fpsRemotePS5 != 60)
                            defaultText: qsTr("60 fps")
                            onReset: {
                                if (selectedConsole == SettingsDialog.Console.PS4) {
                                    Chiaki.settings.fpsLocalPS4 = 60
                                    Chiaki.settings.fpsRemotePS4 = 60
                                } else {
                                    Chiaki.settings.fpsLocalPS5 = 60
                                    Chiaki.settings.fpsRemotePS5 = 60
                                }
                            }

                            C.ComboBox {
                                id: fpsLocalPS4
                                Layout.preferredWidth: 240
                                model: [qsTr("30 fps"), qsTr("60 fps")]
                                currentIndex: (Chiaki.settings.fpsLocalPS4 / 30) - 1
                                onActivated: (index) => Chiaki.settings.fpsLocalPS4 = (index + 1) * 30
                                visible: selectedConsole == SettingsDialog.Console.PS4
                                KeyNavigation.up: resolutionLocalPS4
                                KeyNavigation.right: fpsRemotePS4
                                KeyNavigation.down: bitrateLocalPS4
                                KeyNavigation.priority: {
                                    if(!popup.visible)
                                        KeyNavigation.BeforeItem
                                    else
                                        KeyNavigation.AfterItem
                                }
                            }

                            C.ComboBox {
                                id: fpsRemotePS4
                                Layout.preferredWidth: 240
                                model: [qsTr("30 fps"), qsTr("60 fps")]
                                currentIndex: (Chiaki.settings.fpsRemotePS4 / 30) - 1
                                onActivated: (index) => Chiaki.settings.fpsRemotePS4 = (index + 1) * 30
                                visible: selectedConsole == SettingsDialog.Console.PS4
                                KeyNavigation.up: resolutionRemotePS4
                                KeyNavigation.left: fpsLocalPS4
                                KeyNavigation.down: bitrateRemotePS4
                                KeyNavigation.priority: {
                                    if(!popup.visible)
                                        KeyNavigation.BeforeItem
                                    else
                                        KeyNavigation.AfterItem
                                }
                            }

                            C.ComboBox {
                                id: fpsLocalPS5
                                Layout.preferredWidth: 240
                                model: [qsTr("30 fps"), qsTr("60 fps")]
                                currentIndex: (Chiaki.settings.fpsLocalPS5 / 30) - 1
                                onActivated: (index) => Chiaki.settings.fpsLocalPS5 = (index + 1) * 30
                                visible: selectedConsole == SettingsDialog.Console.PS5
                                KeyNavigation.up: resolutionLocalPS5
                                KeyNavigation.right: fpsRemotePS5
                                KeyNavigation.down: bitrateLocalPS5
                                KeyNavigation.priority: {
                                    if(!popup.visible)
                                        KeyNavigation.BeforeItem
                                    else
                                        KeyNavigation.AfterItem
                                }
                            }

                            C.ComboBox {
                                id: fpsRemotePS5
                                Layout.preferredWidth: 240
                                model: [qsTr("30 fps"), qsTr("60 fps")]
                                currentIndex: (Chiaki.settings.fpsRemotePS5 / 30) - 1
                                onActivated: (index) => Chiaki.settings.fpsRemotePS5 = (index + 1) * 30
                                visible: selectedConsole == SettingsDialog.Console.PS5
                                KeyNavigation.up: resolutionRemotePS5
                                KeyNavigation.left: fpsLocalPS5
                                KeyNavigation.down: bitrateRemotePS5
                                KeyNavigation.priority: {
                                    if(!popup.visible)
                                        KeyNavigation.BeforeItem
                                    else
                                        KeyNavigation.AfterItem
                                }
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Bitrate")
                            description: qsTr("Higher looks sharper but needs a faster network.")
                            modified: selectedConsole == SettingsDialog.Console.PS4
                                      ? (Chiaki.settings.bitrateLocalPS4 != 0 || Chiaki.settings.bitrateRemotePS4 != 0)
                                      : (Chiaki.settings.bitrateLocalPS5 != 0 || Chiaki.settings.bitrateRemotePS5 != 0)
                            defaultText: selectedConsole == SettingsDialog.Console.PS4
                                         ? qsTr("Auto, %1 and %2 Mbps").arg(bitrateLocalPS4.bitrate).arg(bitrateRemotePS4.bitrate)
                                         : qsTr("Auto, %1 and %2 Mbps").arg(bitrateLocalPS5.bitrate).arg(bitrateRemotePS5.bitrate)
                            onReset: {
                                if (selectedConsole == SettingsDialog.Console.PS4) {
                                    Chiaki.settings.bitrateLocalPS4 = 0
                                    Chiaki.settings.bitrateRemotePS4 = 0
                                } else {
                                    Chiaki.settings.bitrateLocalPS5 = 0
                                    Chiaki.settings.bitrateRemotePS5 = 0
                                }
                            }

                            RowLayout {
                                Layout.preferredWidth: 240
                                spacing: C.Theme.space2
                                visible: selectedConsole == SettingsDialog.Console.PS4

                                C.Slider {
                                    id: bitrateLocalPS4
                                    Layout.fillWidth: true
                                    visible: selectedConsole == SettingsDialog.Console.PS4
                                    property var bitrate: {
                                        var rate = 0;
                                        switch (Chiaki.settings.resolutionLocalPS4) {
                                        case 1: rate = 2; break; // 360p
                                        case 2: rate = 6; break; // 540p
                                        case 3: rate = 10; break; // 720p
                                        case 4: rate = 15; break; // 1080p
                                        }
                                        return rate;
                                    }
                                    from: 2
                                    to: 100
                                    stepSize: 1
                                    value: Chiaki.settings.bitrateLocalPS4 / 1000 ? (Chiaki.settings.bitrateLocalPS4 / 1000) : bitrate
                                    onMoved: Chiaki.settings.bitrateLocalPS4 = value * 1000;
                                    KeyNavigation.up: fpsLocalPS4
                                    KeyNavigation.down: bitrateLocalPS4
                                    KeyNavigation.priority: KeyNavigation.BeforeItem
                                }

                                Label {
                                    Layout.preferredWidth: 76
                                    horizontalAlignment: Text.AlignRight
                                    text: qsTr("%1 Mbps").arg(bitrateLocalPS4.value)
                                    font.features: { "tnum": 1 }
                                    color: C.Theme.textSecondary
                                }
                            }

                            RowLayout {
                                Layout.preferredWidth: 240
                                spacing: C.Theme.space2
                                visible: selectedConsole == SettingsDialog.Console.PS4

                                C.Slider {
                                    id: bitrateRemotePS4
                                    Layout.fillWidth: true
                                    visible: selectedConsole == SettingsDialog.Console.PS4
                                    property var bitrate: {
                                        var rate = 0;
                                        switch (Chiaki.settings.resolutionRemotePS4) {
                                        case 1: rate = 2; break; // 360p
                                        case 2: rate = 6; break; // 540p
                                        case 3: rate = 10; break; // 720p
                                        case 4: rate = 15; break; // 1080p
                                        }
                                        return rate;
                                    }
                                    from: 2
                                    to: 100
                                    stepSize: 1
                                    value: Chiaki.settings.bitrateRemotePS4 / 1000 ? (Chiaki.settings.bitrateRemotePS4 / 1000) : bitrate
                                    onMoved: Chiaki.settings.bitrateRemotePS4 = value * 1000;
                                    KeyNavigation.up: fpsRemotePS4
                                    KeyNavigation.down: bitrateRemotePS4
                                    KeyNavigation.priority: KeyNavigation.BeforeItem
                                    lastInFocusChain: true
                                }

                                Label {
                                    Layout.preferredWidth: 76
                                    horizontalAlignment: Text.AlignRight
                                    text: qsTr("%1 Mbps").arg(bitrateRemotePS4.value)
                                    font.features: { "tnum": 1 }
                                    color: C.Theme.textSecondary
                                }
                            }

                            RowLayout {
                                Layout.preferredWidth: 240
                                spacing: C.Theme.space2
                                visible: selectedConsole == SettingsDialog.Console.PS5

                                C.Slider {
                                    id: bitrateLocalPS5
                                    Layout.fillWidth: true
                                    visible: selectedConsole == SettingsDialog.Console.PS5
                                    property var bitrate: {
                                        var rate = 0;
                                        switch (Chiaki.settings.resolutionLocalPS5) {
                                        case 1: rate = 2; break; // 360p
                                        case 2: rate = 6; break; // 540p
                                        case 3: rate = 10; break; // 720p
                                        case 4: rate = 15; break; // 1080p
                                        }
                                        return rate;
                                    }
                                    from: 2
                                    to: 100
                                    stepSize: 1
                                    value: Chiaki.settings.bitrateLocalPS5 / 1000 ? (Chiaki.settings.bitrateLocalPS5 / 1000) : bitrate
                                    onMoved: Chiaki.settings.bitrateLocalPS5 = value * 1000;
                                    KeyNavigation.up: fpsLocalPS5
                                    KeyNavigation.down: codecLocalPS5
                                    KeyNavigation.priority: KeyNavigation.BeforeItem
                                }

                                Label {
                                    Layout.preferredWidth: 76
                                    horizontalAlignment: Text.AlignRight
                                    text: qsTr("%1 Mbps").arg(bitrateLocalPS5.value)
                                    font.features: { "tnum": 1 }
                                    color: C.Theme.textSecondary
                                }
                            }

                            RowLayout {
                                Layout.preferredWidth: 240
                                spacing: C.Theme.space2
                                visible: selectedConsole == SettingsDialog.Console.PS5

                                C.Slider {
                                    id: bitrateRemotePS5
                                    Layout.fillWidth: true
                                    visible: selectedConsole == SettingsDialog.Console.PS5
                                    property var bitrate: {
                                        var rate = 0;
                                        switch (Chiaki.settings.resolutionRemotePS5) {
                                        case 1: rate = 2; break; // 360p
                                        case 2: rate = 6; break; // 540p
                                        case 3: rate = 10; break; // 720p
                                        case 4: rate = 15; break; // 1080p
                                        }
                                        return rate;
                                    }
                                    from: 2
                                    to: 100
                                    stepSize: 1
                                    value: Chiaki.settings.bitrateRemotePS5 / 1000 ? (Chiaki.settings.bitrateRemotePS5 / 1000) : bitrate
                                    onMoved: Chiaki.settings.bitrateRemotePS5 = value * 1000;
                                    KeyNavigation.up: fpsRemotePS5
                                    KeyNavigation.down: codecRemotePS5
                                    KeyNavigation.priority: KeyNavigation.BeforeItem
                                    lastInFocusChain: true
                                }

                                Label {
                                    Layout.preferredWidth: 76
                                    horizontalAlignment: Text.AlignRight
                                    text: qsTr("%1 Mbps").arg(bitrateRemotePS5.value)
                                    font.features: { "tnum": 1 }
                                    color: C.Theme.textSecondary
                                }
                            }
                        }

                        C.SettingRow {
                            visible: selectedConsole == SettingsDialog.Console.PS5
                            title: qsTr("Codec")
                            description: qsTr("HDR needs the Vulkan renderer.")
                            modified: Chiaki.settings.codecLocalPS5 != 1 || Chiaki.settings.codecRemotePS5 != 1
                            defaultText: qsTr("H265")
                            onReset: {
                                Chiaki.settings.codecLocalPS5 = 1
                                Chiaki.settings.codecRemotePS5 = 1
                            }

                            C.ComboBox {
                                id: codecLocalPS5
                                Layout.preferredWidth: 240
                                property bool openGlBackend: Chiaki.settings.rendererBackend === 1
                                model: openGlBackend ? [qsTr("H264"), qsTr("H265")] : [qsTr("H264"), qsTr("H265"), qsTr("H265 HDR")]
                                currentIndex: Chiaki.settings.codecLocalPS5
                                onActivated: (index) => Chiaki.settings.codecLocalPS5 = index
                                visible: selectedConsole == SettingsDialog.Console.PS5
                                Keys.onReturnPressed: {
                                    if (popup.visible) {
                                        activated(highlightedIndex);
                                        popup.close();
                                    } else
                                        popup.open();
                                }
                                KeyNavigation.up: bitrateLocalPS5
                                KeyNavigation.right: codecRemotePS5
                                KeyNavigation.down: codecLocalPS5
                                KeyNavigation.priority: {
                                    if(!popup.visible)
                                        KeyNavigation.BeforeItem
                                    else
                                        KeyNavigation.AfterItem
                                }
                            }

                            C.ComboBox {
                                id: codecRemotePS5
                                Layout.preferredWidth: 240
                                property bool openGlBackend: Chiaki.settings.rendererBackend === 1
                                model: openGlBackend ? [qsTr("H264"), qsTr("H265")] : [qsTr("H264"), qsTr("H265"), qsTr("H265 HDR")]
                                currentIndex: Chiaki.settings.codecRemotePS5
                                onActivated: (index) => Chiaki.settings.codecRemotePS5 = index
                                visible: selectedConsole == SettingsDialog.Console.PS5
                                lastInFocusChain: true
                                Keys.onReturnPressed: {
                                    if (popup.visible) {
                                        activated(highlightedIndex);
                                        popup.close();
                                    } else
                                        popup.open();
                                }
                                KeyNavigation.up: bitrateRemotePS5
                                KeyNavigation.left: codecLocalPS5
                                KeyNavigation.priority: {
                                    if(!popup.visible)
                                        KeyNavigation.BeforeItem
                                    else
                                        KeyNavigation.AfterItem
                                }
                            }
                        }
                    }
                }
            }

            Item {
                // Audio and Wifi
                C.SettingsPage {
                    id: audiowifiFlick
                    anchors.fill: parent

                    C.Section {
                        id: audiowifigrid
                        title: qsTr("Devices")
                        onVisibleChanged: if (visible) Chiaki.settings.refreshAudioDevices()

                        C.SettingRow {
                            title: qsTr("Output device")
                            modified: Chiaki.settings.audioOutDevice !== ""
                            defaultText: qsTr("Auto")
                            onReset: Chiaki.settings.audioOutDevice = ""

                            C.ComboBox {
                                id: audioOutDevice
                                Layout.preferredWidth: 360
                                popup.x: (width - popup.width) / 2
                                popup.width: 700
                                popup.font.pixelSize: 16
                                firstInFocusChain: true
                                model: [qsTr("Auto")].concat(Chiaki.settings.availableAudioOutDevices)
                                currentIndex: Math.max(0, model.indexOf(Chiaki.settings.audioOutDevice))
                                onActivated: (index) => Chiaki.settings.audioOutDevice = index ? model[index] : ""
                                KeyNavigation.down: audioInDevice
                                KeyNavigation.priority: popup.visible ? KeyNavigation.AfterItem : KeyNavigation.BeforeItem
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Input device")
                            description: qsTr("The microphone used for voice chat.")
                            modified: Chiaki.settings.audioInDevice !== ""
                            defaultText: qsTr("Auto")
                            onReset: Chiaki.settings.audioInDevice = ""

                            C.ComboBox {
                                id: audioInDevice
                                Layout.preferredWidth: 360
                                popup.x: (width - popup.width) / 2
                                popup.width: 700
                                popup.font.pixelSize: 16
                                model: [qsTr("Auto")].concat(Chiaki.settings.availableAudioInDevices)
                                currentIndex: Math.max(0, model.indexOf(Chiaki.settings.audioInDevice))
                                onActivated: (index) => Chiaki.settings.audioInDevice = index ? model[index] : ""
                                KeyNavigation.up: audioOutDevice
                                KeyNavigation.down: audioBufferSizeSlider
                                KeyNavigation.priority: popup.visible ? KeyNavigation.AfterItem : KeyNavigation.BeforeItem
                            }
                        }
                    }

                    C.Section {
                        title: qsTr("Audio")

                        C.SettingRow {
                            title: qsTr("Buffer size")
                            description: qsTr("Larger buffers stutter less but add latency.")
                            modified: Chiaki.settings.audioBufferSize != 0 && Chiaki.settings.audioBufferSize != 9600
                            defaultText: qsTr("50 ms")
                            onReset: Chiaki.settings.audioBufferSize = 9600

                            C.Slider {
                                id: audioBufferSizeSlider
                                Layout.preferredWidth: 240
                                from: 1
                                to: 10
                                stepSize: 1
                                value: Chiaki.settings.audioBufferSize / 1920 ? (Chiaki.settings.audioBufferSize / 1920) : 5
                                onMoved: Chiaki.settings.audioBufferSize = value * 1920;
                                KeyNavigation.up: audioInDevice
                            }
                            Label {
                                Layout.preferredWidth: 88
                                horizontalAlignment: Text.AlignRight
                                text: qsTr("%1 ms").arg((audioBufferSizeSlider.value * 10).toFixed(0))
                                font.features: { "tnum": 1 }
                                color: C.Theme.textSecondary
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Volume")
                            modified: Chiaki.settings.audioVolume != 128
                            defaultText: qsTr("100%")
                            onReset: Chiaki.settings.audioVolume = 128

                            C.Slider {
                                id: audioVolumeSlider
                                Layout.preferredWidth: 240
                                from: 0
                                to: 128
                                stepSize: 1
                                value: Chiaki.settings.audioVolume
                                onMoved: Chiaki.settings.audioVolume = value
                            }
                            Label {
                                Layout.preferredWidth: 88
                                horizontalAlignment: Text.AlignRight
                                text: qsTr("%1%").arg(((audioVolumeSlider.value / 128.0) * 100).toFixed(0))
                                font.features: { "tnum": 1 }
                                color: C.Theme.textSecondary
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Start with mic on")
                            description: qsTr("Unmute the microphone when a stream starts.")
                            modified: Chiaki.settings.startMicUnmuted
                            defaultText: qsTr("Off")
                            onReset: Chiaki.settings.startMicUnmuted = false

                            C.CheckBox {
                                checked: Chiaki.settings.startMicUnmuted
                                onToggled: Chiaki.settings.startMicUnmuted = checked
                            }
                        }

                        C.SettingRow {
                            visible: typeof Chiaki.settings.speechProcessing !== "undefined"
                            title: qsTr("Speech processing")
                            description: qsTr("Noise suppression and echo cancellation for the mic.")
                            modified: (typeof Chiaki.settings.speechProcessing !== "undefined") && Chiaki.settings.speechProcessing
                            defaultText: qsTr("Off")
                            onReset: Chiaki.settings.speechProcessing = false

                            C.CheckBox {
                                checked: Chiaki.settings.speechProcessing
                                onToggled: Chiaki.settings.speechProcessing = !Chiaki.settings.speechProcessing
                                visible: typeof Chiaki.settings.speechProcessing !== "undefined"
                            }
                        }

                        C.SettingRow {
                            visible: if (typeof Chiaki.settings.speechProcessing !== "undefined") {Chiaki.settings.speechProcessing} else {false}
                            title: qsTr("Noise suppression")
                            modified: Chiaki.settings.noiseSuppressLevel != 6
                            defaultText: qsTr("6 dB")
                            onReset: Chiaki.settings.noiseSuppressLevel = 6

                            C.Slider {
                                id: noiseSuppressSlider
                                Layout.preferredWidth: 240
                                from: 0
                                to: 60
                                stepSize: 1
                                visible: if (typeof Chiaki.settings.speechProcessing !== "undefined") {Chiaki.settings.speechProcessing} else {false}
                                value: Chiaki.settings.noiseSuppressLevel
                                onMoved: Chiaki.settings.noiseSuppressLevel = value
                            }
                            Label {
                                Layout.preferredWidth: 88
                                horizontalAlignment: Text.AlignRight
                                text: qsTr("%1 dB").arg(noiseSuppressSlider.value)
                                font.features: { "tnum": 1 }
                                color: C.Theme.textSecondary
                            }
                        }

                        C.SettingRow {
                            visible: if (typeof Chiaki.settings.speechProcessing !== "undefined") {Chiaki.settings.speechProcessing} else {false}
                            title: qsTr("Echo suppression")
                            modified: Chiaki.settings.echoSuppressLevel != 30
                            defaultText: qsTr("30 dB")
                            onReset: Chiaki.settings.echoSuppressLevel = 30

                            C.Slider {
                                id: echoSuppressSlider
                                Layout.preferredWidth: 240
                                from: 0
                                to: 60
                                stepSize: 1
                                value: Chiaki.settings.echoSuppressLevel
                                visible: if (typeof Chiaki.settings.speechProcessing !== "undefined") {Chiaki.settings.speechProcessing} else {false}
                                onMoved: Chiaki.settings.echoSuppressLevel = value
                            }
                            Label {
                                Layout.preferredWidth: 88
                                horizontalAlignment: Text.AlignRight
                                text: qsTr("%1 dB").arg(echoSuppressSlider.value)
                                font.features: { "tnum": 1 }
                                color: C.Theme.textSecondary
                            }
                        }
                    }

                    C.Section {
                        title: qsTr("Network")

                        C.SettingRow {
                            visible: Qt.platform.os === "osx" && typeof Chiaki.settings.disableAirdropWhileStreaming !== "undefined"
                            title: qsTr("Turn off AirDrop while streaming")
                            description: qsTr("AirDrop's radio makes Wi-Fi pause every few seconds, which freezes the stream. It comes back on when the stream ends.")
                            modified: !Chiaki.settings.disableAirdropWhileStreaming
                            defaultText: qsTr("On")
                            onReset: Chiaki.settings.disableAirdropWhileStreaming = true

                            C.CheckBox {
                                checked: Chiaki.settings.disableAirdropWhileStreaming
                                onToggled: Chiaki.settings.disableAirdropWhileStreaming = checked
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Weak Wi-Fi warning")
                            description: qsTr("Warn when at least this share of packets is dropped.")
                            modified: Chiaki.settings.wifiDroppedNotif != 3
                            defaultText: qsTr("3%")
                            onReset: Chiaki.settings.wifiDroppedNotif = 3

                            C.Slider {
                                id: wifiDroppedSlider
                                Layout.preferredWidth: 240
                                from: 0
                                to: 100
                                stepSize: 1
                                value: Chiaki.settings.wifiDroppedNotif
                                onMoved: Chiaki.settings.wifiDroppedNotif = value
                            }
                            Label {
                                Layout.preferredWidth: 88
                                horizontalAlignment: Text.AlignRight
                                text: qsTr("%1%").arg(wifiDroppedSlider.value)
                                font.features: { "tnum": 1 }
                                color: C.Theme.textSecondary
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Packet loss reported max")
                            description: qsTr("Caps the packet loss reported to the console.")
                            modified: Chiaki.settings.packetLossReportedMax != 5
                            defaultText: qsTr("5%")
                            onReset: Chiaki.settings.packetLossReportedMax = 5

                            C.Slider {
                                id: packetLossSlider
                                Layout.preferredWidth: 240
                                from: 0
                                to: 100
                                stepSize: 1
                                value: Chiaki.settings.packetLossReportedMax
                                onMoved: Chiaki.settings.packetLossReportedMax = value
                            }
                            Label {
                                Layout.preferredWidth: 88
                                horizontalAlignment: Text.AlignRight
                                text: qsTr("%1%").arg(packetLossSlider.value)
                                font.features: { "tnum": 1 }
                                color: C.Theme.textSecondary
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Request a new frame on errors")
                            description: qsTr("Ask for a full frame (IDR) when error correction fails.")
                            modified: Chiaki.settings.iDROnFECFailureEnabled
                            defaultText: qsTr("Off")
                            onReset: Chiaki.settings.iDROnFECFailureEnabled = false

                            C.CheckBox {
                                checked: Chiaki.settings.iDROnFECFailureEnabled
                                onToggled: Chiaki.settings.iDROnFECFailureEnabled = !Chiaki.settings.iDROnFECFailureEnabled
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Show stream stats")
                            description: qsTr("Show stream statistics on screen while playing.")
                            modified: Chiaki.settings.showStreamStats
                            defaultText: qsTr("Off")
                            onReset: Chiaki.settings.showStreamStats = false

                            C.CheckBox {
                                lastInFocusChain: true
                                checked: Chiaki.settings.showStreamStats
                                onToggled: Chiaki.settings.showStreamStats = !Chiaki.settings.showStreamStats
                            }
                        }
                    }
                }
            }

            Item {
                // Consoles
                C.SettingsPage {
                    id: consolesFlick
                    anchors.fill: parent

                    C.Section {
                        id: consolesLayout
                        title: qsTr("Registration")

                        C.SettingRow {
                            title: qsTr("Register a console")
                            description: qsTr("Pair a PS4 or PS5 with this device to stream from it.")

                            C.Button {
                                id: registerNewButton
                                highlighted: true
                                firstInFocusChain: true
                                text: qsTr("Register new")
                                onClicked: root.showRegistDialog("255.255.255.255", true)
                            }
                        }
                    }

                    C.Section {
                        title: qsTr("Registered consoles")
                        description: qsTr("Turn on Auto-connect for a console to connect to it automatically.")

                        ListView {
                            id: consolesView
                            Layout.fillWidth: true
                            Layout.preferredHeight: Math.min(count, 5) * 76
                            onCountChanged: {
                                consolesView.contentHeight = consolesView.count * 76 + consolesView.anchors.topMargin;
                            }
                            keyNavigationEnabled: false
                            ScrollBar.vertical: ScrollBar {
                                id: consolesScrollbar
                                policy: consolesView.contentHeight > consolesView.height ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff
                            }
                            clip: true
                            model: Chiaki.settings.registeredHosts
                            delegate: ItemDelegate {
                                id: consoleRow
                                text: "%1 (%2, %3)".arg(Chiaki.settings.streamerMode ? "hidden" : modelData.mac).arg(modelData.ps5 ? "PS5" : "PS4").arg(modelData.name)
                                height: 76
                                width: parent ? parent.width : 0
                                leftPadding: C.Theme.space5
                                rightPadding: C.Theme.space5 + autoConnectButton.width + deleteConsoleButton.width + C.Theme.space5
                                contentItem: Item {
                                    ColumnLayout {
                                        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                                        spacing: 2
                                        Label {
                                            Layout.fillWidth: true
                                            text: modelData.name
                                            elide: Text.ElideRight
                                            font.pixelSize: C.Theme.fontBody
                                            font.weight: Font.Medium
                                            color: C.Theme.text
                                        }
                                        Label {
                                            Layout.fillWidth: true
                                            text: "%1 · %2".arg(modelData.ps5 ? "PS5" : "PS4").arg(Chiaki.settings.streamerMode ? qsTr("Address hidden") : modelData.mac)
                                            elide: Text.ElideRight
                                            font.pixelSize: C.Theme.fontSmall
                                            font.features: { "tnum": 1 }
                                            color: C.Theme.textSecondary
                                        }
                                    }
                                }
                                background: Item {
                                    Rectangle {
                                        anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: C.Theme.space5; rightMargin: C.Theme.space5 }
                                        height: 1
                                        color: C.Theme.border
                                        visible: index > 0
                                    }
                                }

                                CheckBox {
                                    property bool firstInFocusChain: false
                                    property bool lastInFocusChain: false
                                    property bool lastDownInFocusChain: index > consolesView.count + hiddenConsolesView.count - 2

                                    id: autoConnectButton
                                    anchors {
                                        right: deleteConsoleButton.left
                                        verticalCenter: parent.verticalCenter
                                        rightMargin: C.Theme.space3
                                    }
                                    text: qsTr("Auto-connect")
                                    font.pixelSize: C.Theme.fontSmall
                                    checked: Chiaki.settings.autoConnectMac == modelData.mac
                                    onToggled: Chiaki.settings.autoConnectMac = checked ? modelData.mac : "";

                                    Keys.onPressed: (event) => {
                                        switch (event.key) {
                                        case Qt.Key_Right:
                                            if (!lastInFocusChain) {
                                                let item = nextItemInFocusChain();
                                                if (item)
                                                    item.forceActiveFocus(Qt.TabFocusReason);
                                                event.accepted = true;
                                            }
                                            break;
                                        case Qt.Key_Up:
                                            if (!firstInFocusChain) {
                                                let item = nextItemInFocusChain(false);
                                                if (item) {
                                                    item.forceActiveFocus(Qt.TabFocusReason);
                                                    dialog.ensureItemVisibleInFlick(consolesView, item);
                                                }
                                                let count = index > 0 ? 2: 0;
                                                for(var i = 0; i < count; i++)
                                                {
                                                    let item2 = item.nextItemInFocusChain(false);
                                                    if (item)
                                                    {
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                        dialog.ensureItemVisibleInFlick(consolesView, item);
                                                        item = item2;
                                                    }
                                                }
                                                event.accepted = true;
                                            }
                                            break;
                                        case Qt.Key_Down:
                                            if (!lastDownInFocusChain) {
                                                let item = nextItemInFocusChain();
                                                if (item) {
                                                    item.forceActiveFocus(Qt.TabFocusReason);
                                                    dialog.ensureItemVisibleInFlick(consolesView, item);
                                                }
                                                let count = 2;
                                                for(var i = 0; i < count; i++)
                                                {
                                                    let item2 = item.nextItemInFocusChain();
                                                    if (item)
                                                    {
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                        dialog.ensureItemVisibleInFlick(consolesView, item);
                                                        item = item2;
                                                    }
                                                }
                                                event.accepted = true;
                                            }
                                            break;
                                        case Qt.Key_Return:
                                            if (visualFocus) {
                                                toggle();
                                                toggled();
                                            }
                                            event.accepted = true;
                                            break;
                                        }
                                    }
                                }

                                RowButton {
                                    id: deleteConsoleButton
                                    property bool firstInFocusChain: false
                                    property bool lastInFocusChain: index > consolesView.count + hiddenConsolesView.count - 2
                                    destructive: true

                                    Component.onDestruction: {
                                        if (visualFocus) {
                                            let item = nextItemInFocusChain();
                                            if (item)
                                                item.forceActiveFocus(Qt.TabFocusReason);
                                        }
                                    }
                                    Keys.onPressed: (event) => {
                                        switch (event.key) {
                                            case Qt.Key_Left:
                                                if (!firstInFocusChain) {
                                                    let item = nextItemInFocusChain(false);
                                                    if (item)
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                    event.accepted = true;
                                                }
                                                break;
                                            case Qt.Key_Up:
                                                if (!firstInFocusChain)
                                                {
                                                    let item = nextItemInFocusChain(false);
                                                    if (item) {
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                        dialog.ensureItemVisibleInFlick(consolesView, item);
                                                    }
                                                    let count = 2;
                                                    for(var i = 0; i < count; i++)
                                                    {
                                                        let item2 = item.nextItemInFocusChain(false);
                                                        if (item)
                                                        {
                                                            item.forceActiveFocus(Qt.TabFocusReason);
                                                            dialog.ensureItemVisibleInFlick(consolesView, item);
                                                            item = item2;
                                                        }
                                                    }
                                                    event.accepted = true;
                                                }
                                                break;
                                            case Qt.Key_Down:
                                                if (!lastInFocusChain) {
                                                    let item = nextItemInFocusChain();
                                                    if (item) {
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                        dialog.ensureItemVisibleInFlick(consolesView, item);
                                                    }
                                                    let count = index < consolesView.count - 1 ? 2: 0;
                                                    for(var i = 0; i < count; i++)
                                                    {
                                                        let item2 = item.nextItemInFocusChain();
                                                        if (item)
                                                        {
                                                            item.forceActiveFocus(Qt.TabFocusReason);
                                                            dialog.ensureItemVisibleInFlick(consolesView, item);
                                                            item = item2;
                                                        }
                                                    }
                                                    event.accepted = true;
                                                }
                                                break;
                                            case Qt.Key_Return:
                                                if (visualFocus) {
                                                    clicked();
                                                }
                                                event.accepted = true;
                                                break;
                                        }
                                    }
                                    anchors {
                                        right: parent.right
                                        verticalCenter: parent.verticalCenter
                                        rightMargin: C.Theme.space5
                                    }
                                    text: qsTr("Delete")
                                    onClicked: root.showConfirmDialog(qsTr("Delete Console"), qsTr("Are you sure you want to delete this console?"), () => Chiaki.settings.deleteRegisteredHost(index));
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.margins: C.Theme.space6
                            spacing: C.Theme.space3
                            visible: consolesView.count == 0
                            C.Icon {
                                Layout.alignment: Qt.AlignHCenter
                                name: "monitor"
                                size: 32
                                color: C.Theme.textTertiary
                            }
                            Label {
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                                wrapMode: Text.Wrap
                                text: qsTr("No consoles yet. Register one to start streaming.")
                                font.pixelSize: C.Theme.fontSmall
                                color: C.Theme.textSecondary
                            }
                        }
                    }

                    C.Section {
                        title: qsTr("Hidden consoles")
                        description: qsTr("Consoles you hid from the main screen.")

                        ListView {
                            id: hiddenConsolesView
                            Layout.fillWidth: true
                            Layout.preferredHeight: Math.min(count, 5) * 76
                            keyNavigationEnabled: false
                            onCountChanged: {
                                hiddenConsolesView.contentHeight = hiddenConsolesView.count * 76 + hiddenConsolesView.anchors.topMargin;
                            }
                            clip: true
                            ScrollBar.vertical: ScrollBar {
                                id: hiddenConsolesScrollbar
                                policy: hiddenConsolesView.contentHeight > hiddenConsolesView.height ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff
                            }
                            model: Chiaki.hiddenHosts
                            delegate: ItemDelegate {
                                text: "%1 (%2)".arg(Chiaki.settings.streamerMode ? "hidden" : modelData.mac).arg(modelData.name)
                                height: 76
                                width: parent ? parent.width : 0
                                leftPadding: C.Theme.space5
                                rightPadding: C.Theme.space5 + unhideConsoleButton.width + C.Theme.space5
                                contentItem: Item {
                                    ColumnLayout {
                                        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                                        spacing: 2
                                        Label {
                                            Layout.fillWidth: true
                                            text: modelData.name
                                            elide: Text.ElideRight
                                            font.pixelSize: C.Theme.fontBody
                                            font.weight: Font.Medium
                                            color: C.Theme.text
                                        }
                                        Label {
                                            Layout.fillWidth: true
                                            text: Chiaki.settings.streamerMode ? qsTr("Address hidden") : modelData.mac
                                            elide: Text.ElideRight
                                            font.pixelSize: C.Theme.fontSmall
                                            font.features: { "tnum": 1 }
                                            color: C.Theme.textSecondary
                                        }
                                    }
                                }
                                background: Item {
                                    Rectangle {
                                        anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: C.Theme.space5; rightMargin: C.Theme.space5 }
                                        height: 1
                                        color: C.Theme.border
                                        visible: index > 0
                                    }
                                }

                                RowButton {
                                    id: unhideConsoleButton
                                    property bool firstInFocusChain: false
                                    property bool lastInFocusChain: index > hiddenConsolesView.count - 2

                                    Component.onDestruction: {
                                        if (visualFocus) {
                                            let item = nextItemInFocusChain();
                                            if (item)
                                                item.forceActiveFocus(Qt.TabFocusReason);
                                        }
                                    }
                                    Keys.onPressed: (event) => {
                                        switch (event.key) {
                                            case Qt.Key_Up:
                                                if (!firstInFocusChain)
                                                {
                                                    let item = nextItemInFocusChain(false);
                                                    if (item) {
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                        dialog.ensureItemVisibleInFlick(hiddenConsolesView, item);
                                                    }
                                                    event.accepted = true;
                                                }
                                                break;
                                            case Qt.Key_Down:
                                                if (!lastInFocusChain) {
                                                    let item = nextItemInFocusChain();
                                                    if (item) {
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                        dialog.ensureItemVisibleInFlick(hiddenConsolesView, item);
                                                    }
                                                    event.accepted = true;
                                                }
                                                break;
                                            case Qt.Key_Return:
                                                if (visualFocus) {
                                                    clicked();
                                                }
                                                event.accepted = true;
                                                break;
                                        }
                                    }
                                    anchors {
                                        right: parent.right
                                        verticalCenter: parent.verticalCenter
                                        rightMargin: C.Theme.space5
                                    }
                                    text: qsTr("Unhide")
                                    onClicked: root.showConfirmDialog(qsTr("Unhide Console"), qsTr("Are you sure you want to unhide this console?"), () => Chiaki.unhideHost(modelData.mac));
                                }
                            }
                        }

                        Label {
                            Layout.fillWidth: true
                            Layout.margins: C.Theme.space5
                            visible: hiddenConsolesView.count == 0
                            horizontalAlignment: Text.AlignHCenter
                            text: qsTr("No hidden consoles.")
                            font.pixelSize: C.Theme.fontSmall
                            color: C.Theme.textTertiary
                        }
                    }
                }
            }

            Item {
                // Keys
                id: controllerMapping
                C.SettingsPage {
                    id: keysFlick
                    anchors.fill: parent
                    function ensureItemVisible(item) {
                        if (!item)
                            return;
                        const top = item.mapToItem(keysFlick.contentItem, 0, 0).y;
                        const bottom = top + item.height;
                        if (top < contentY)
                            contentY = top;
                        else if (bottom > contentY + height)
                            contentY = bottom - height;
                    }

                    C.Section {
                        title: qsTr("Keyboard and mouse")

                        GridLayout {
                            Layout.fillWidth: true
                            Layout.margins: C.Theme.space5
                            Layout.topMargin: C.Theme.space4
                            Layout.bottomMargin: C.Theme.space4
                            columns: 3
                            columnSpacing: C.Theme.space6
                            rowSpacing: 0

                            Item {
                                Layout.fillWidth: true
                                Layout.preferredWidth: 1
                                implicitHeight: resetAllKeys.implicitHeight

                                RowButton {
                                    id: resetAllKeys
                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: qsTr("Reset all keys")
                                    destructive: true
                                    property bool firstInFocusChain: true
                                    property bool lastInFocusChain: false
                                    onClicked: Chiaki.settings.clearKeyMapping()
                                    onActiveFocusChanged: if (activeFocus) keysFlick.ensureItemVisible(this)

                                        Component.onDestruction: {
                                            if (visualFocus) {
                                                let item = nextItemInFocusChain();
                                                if (item)
                                                    item.forceActiveFocus(Qt.TabFocusReason);
                                            }
                                        }
                                        Keys.onPressed: (event) => {
                                            switch (event.key) {
                                            case Qt.Key_Down:
                                                if (!lastInFocusChain) {
                                                    let item = nextItemInFocusChain();
                                                    if (item) {
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                        keysFlick.ensureItemVisible(item);
                                                    }
                                                    for(var i = 0; i < 3; i++)
                                                    {
                                                        let item2 = item.nextItemInFocusChain();
                                                        if (item)
                                                        {
                                                            item.forceActiveFocus(Qt.TabFocusReason);
                                                            keysFlick.ensureItemVisible(item);
                                                            item = item2;
                                                        }
                                                    }
                                                    event.accepted = true;
                                                }
                                                break;
                                            case Qt.Key_Right:
                                                if (!lastInFocusChain) {
                                                    let item = nextItemInFocusChain();
                                                    if (item) {
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                        keysFlick.ensureItemVisible(item);
                                                    }
                                                    event.accepted = true;
                                                }
                                                break;
                                            case Qt.Key_Return:
                                                if (visualFocus) {
                                                    clicked();
                                                }
                                                event.accepted = true;
                                                break;
                                            }
                                        }
                                }
                            }

                            CheckBox {
                                text: qsTr("Keyboard as controller")
                                font.pixelSize: C.Theme.fontSmall
                                checked: {
                                    Chiaki.settings.keyboardEnabled
                                }
                                onToggled: Chiaki.settings.keyboardEnabled = checked
                                Layout.fillWidth: true
                                Layout.preferredWidth: 1
                                property bool firstInFocusChain: false
                                property bool lastInFocusChain: false
                                onActiveFocusChanged: if (activeFocus) keysFlick.ensureItemVisible(this)

                                    Component.onDestruction: {
                                        if (visualFocus) {
                                            let item = nextItemInFocusChain();
                                            if (item)
                                                item.forceActiveFocus(Qt.TabFocusReason);
                                        }
                                    }
                                    Keys.onPressed: (event) => {
                                        switch (event.key) {
                                            case Qt.Key_Left:
                                                if (!firstInFocusChain) {
                                                    let item = nextItemInFocusChain(false);
                                                    if (item) {
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                        keysFlick.ensureItemVisible(item);
                                                    }
                                                    event.accepted = true;
                                                }
                                                break;
                                            case Qt.Key_Right:
                                                if  (!lastInFocusChain) {
                                                    let item = nextItemInFocusChain();
                                                    if (item) {
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                        keysFlick.ensureItemVisible(item);
                                                    }
                                                    event.accepted = true;
                                                }
                                                break;
                                            case Qt.Key_Down:
                                                if (!lastInFocusChain) {
                                                    let item = nextItemInFocusChain();
                                                    if (item) {
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                        keysFlick.ensureItemVisible(item);
                                                    }
                                                    for(var i = 0; i < 3; i++)
                                                    {
                                                        let item2 = item.nextItemInFocusChain();
                                                        if (item)
                                                        {
                                                            item.forceActiveFocus(Qt.TabFocusReason);
                                                            keysFlick.ensureItemVisible(item);
                                                            item = item2;
                                                        }
                                                    }
                                                    event.accepted = true;
                                                }
                                                break;
                                            case Qt.Key_Return:
                                                if (visualFocus) {
                                                    toggle();
                                                    toggled();
                                                }
                                                event.accepted = true;
                                                break;
                                        }
                                    }
                            }
                            CheckBox {
                                text: qsTr("Mouse as touchpad")
                                font.pixelSize: C.Theme.fontSmall
                                checked: {
                                    Chiaki.settings.mouseTouchEnabled
                                }
                                onToggled: Chiaki.settings.mouseTouchEnabled = checked
                                Layout.fillWidth: true
                                Layout.preferredWidth: 1
                                property bool firstInFocusChain: false
                                property bool lastInFocusChain: false
                                onActiveFocusChanged: if (activeFocus) keysFlick.ensureItemVisible(this)

                                    Component.onDestruction: {
                                        if (visualFocus) {
                                            let item = nextItemInFocusChain();
                                            if (item)
                                                item.forceActiveFocus(Qt.TabFocusReason);
                                        }
                                    }
                                    Keys.onPressed: (event) => {
                                        switch (event.key) {
                                            case Qt.Key_Left:
                                                if (!firstInFocusChain) {
                                                    let item = nextItemInFocusChain(false);
                                                    if (item) {
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                        keysFlick.ensureItemVisible(item);
                                                    }
                                                    event.accepted = true;
                                                }
                                                break;
                                            case Qt.Key_Down:
                                                if (!lastInFocusChain) {
                                                    let item = nextItemInFocusChain();
                                                    if (item) {
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                        keysFlick.ensureItemVisible(item);
                                                    }
                                                    for(var i = 0; i < 3; i++)
                                                    {
                                                        let item2 = item.nextItemInFocusChain();
                                                        if (item)
                                                        {
                                                            item.forceActiveFocus(Qt.TabFocusReason);
                                                            keysFlick.ensureItemVisible(item);
                                                            item = item2;
                                                        }
                                                    }
                                                    event.accepted = true;
                                                }
                                                break;
                                            case Qt.Key_Return:
                                                if (visualFocus) {
                                                    toggle();
                                                    toggled();
                                                }
                                                event.accepted = true;
                                                break;
                                        }
                                    }
                            }
                        }
                    }

                    C.Section {
                        title: qsTr("Key mappings")
                        description: qsTr("Select a button, then press the key you want for it.")

                        Item {
                            Layout.fillWidth: true
                            implicitHeight: keysGrid.implicitHeight

                            Repeater {
                                model: Math.max(0, Math.ceil(chiakiKeys.count / 3) - 1)
                                Rectangle {
                                    x: C.Theme.space5
                                    width: parent.width - 2 * C.Theme.space5
                                    y: (index + 1) * 56
                                    height: 1
                                    color: C.Theme.border
                                }
                            }

                            GridLayout {
                                id: keysGrid
                                anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: C.Theme.space5; rightMargin: C.Theme.space5 }
                                columns: 3
                                rowSpacing: 0
                                columnSpacing: C.Theme.space6

                                Repeater {
                                    id: chiakiKeys
                                    model: Chiaki.settings.controllerMapping

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Layout.preferredWidth: 1
                                        Layout.preferredHeight: 56
                                        spacing: C.Theme.space3

                                        Label {
                                            Layout.fillWidth: true
                                            text: modelData.buttonName
                                            elide: Text.ElideRight
                                            font.pixelSize: C.Theme.fontSmall
                                            color: C.Theme.textSecondary
                                        }

                                        RowButton {
                                            property bool firstInFocusChain: false
                                            property bool lastInFocusChain: index == (chiakiKeys.count - 1)
                                            Layout.preferredWidth: 116
                                            text: modelData.keyName
                                            onActiveFocusChanged: if (activeFocus) keysFlick.ensureItemVisible(this)
                                        Component.onDestruction: {
                                            if (visualFocus) {
                                                let item = nextItemInFocusChain();
                                                if (item)
                                                    item.forceActiveFocus(Qt.TabFocusReason);
                                            }
                                        }
                                            onClicked: {
                                                keyDialog.show({
                                                    value: modelData.buttonValue,
                                                    mappingIndex: index,
                                                    callback: (name) => text = name,
                                                });
                                            }
                                        Keys.onPressed: (event) => {
                                            switch (event.key) {
                                                case Qt.Key_Left:
                                                    if (!firstInFocusChain && ((index % 3) != 0)) {
                                                        let item = nextItemInFocusChain(false);
                                                        if (item) {
                                                            item.forceActiveFocus(Qt.TabFocusReason);
                                                            keysFlick.ensureItemVisible(item);
                                                        }
                                                        event.accepted = true;
                                                    }
                                                    break;
                                                case Qt.Key_Right:
                                                    if  (!lastInFocusChain && (index % 3) != 2) {
                                                        let item = nextItemInFocusChain();
                                                        if (item) {
                                                            item.forceActiveFocus(Qt.TabFocusReason);
                                                            keysFlick.ensureItemVisible(item);
                                                        }
                                                        event.accepted = true;
                                                    }
                                                    break;
                                                case Qt.Key_Up:
                                                    if (!firstInFocusChain)
                                                    {
                                                        let item = nextItemInFocusChain(false);
                                                        if (item) {
                                                            item.forceActiveFocus(Qt.TabFocusReason);
                                                            keysFlick.ensureItemVisible(item);
                                                        }
                                                        for(var i = 0; i < 3; i++)
                                                        {
                                                            let item2 = item.nextItemInFocusChain(false);
                                                            if (item)
                                                            {
                                                                item.forceActiveFocus(Qt.TabFocusReason);
                                                                keysFlick.ensureItemVisible(item);
                                                                item = item2;
                                                            }
                                                        }
                                                        event.accepted = true;
                                                    }
                                                    break;
                                                case Qt.Key_Down:
                                                    if (!lastInFocusChain && index < (chiakiKeys.count - 3)) {
                                                        let item = nextItemInFocusChain();
                                                        if (item) {
                                                            item.forceActiveFocus(Qt.TabFocusReason);
                                                            keysFlick.ensureItemVisible(item);
                                                        }
                                                        for(var i = 0; i < 3; i++)
                                                        {
                                                            let item2 = item.nextItemInFocusChain();
                                                            if (item)
                                                            {
                                                                item.forceActiveFocus(Qt.TabFocusReason);
                                                                keysFlick.ensureItemVisible(item);
                                                                item = item2;
                                                            }
                                                        }
                                                        event.accepted = true;
                                                    }
                                                    break;
                                                case Qt.Key_Return:
                                                    if (visualFocus) {
                                                        clicked();
                                                    }
                                                    break;
                                            }
                                        }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Item {
                // Controllers
                C.SettingsPage {
                    id: controllersFlick
                    anchors.fill: parent

                    C.Section {
                        id: controllersLayout
                        title: qsTr("Controller mapping")

                        C.SettingRow {
                            title: qsTr("Change mapping")
                            description: qsTr("Remap the buttons of a connected controller.")

                            C.Button {
                                id: controllerMappingChange
                                firstInFocusChain: true
                                text: qsTr("Change")
                                onClicked: controllerMappingDialog.show({
                                    reset: false
                                });
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Reset mapping")
                            description: qsTr("Restore the default layout of a controller.")

                            C.Button {
                                id: controllerMappingReset
                                destructive: true
                                text: qsTr("Reset")
                                onClicked: controllerMappingDialog.show({
                                    reset: true
                                });
                            }
                        }
                    }

                    C.Section {
                        title: qsTr("Input")

                        C.SettingRow {
                            title: qsTr("Background input")
                            description: qsTr("Process controller input while the app is in the background.")
                            modified: !Chiaki.settings.allowJoystickBackgroundEvents
                            defaultText: qsTr("On")
                            onReset: Chiaki.settings.allowJoystickBackgroundEvents = true

                            C.CheckBox {
                                id: backgroundController
                                checked: {
                                    Chiaki.settings.allowJoystickBackgroundEvents
                                }
                                onToggled: Chiaki.settings.allowJoystickBackgroundEvents = checked
                            }
                        }
                    }

                    C.Section {
                        title: qsTr("D-pad as touchpad")

                        C.SettingRow {
                            title: qsTr("D-pad touchpad emulation")
                            description: qsTr("Use the D-pad to swipe on the touchpad.")
                            modified: !Chiaki.settings.dpadTouchEnabled
                            defaultText: qsTr("On")
                            onReset: Chiaki.settings.dpadTouchEnabled = true

                            C.CheckBox {
                                id: dpadTouch
                                checked: Chiaki.settings.dpadTouchEnabled
                                onToggled: Chiaki.settings.dpadTouchEnabled = !Chiaki.settings.dpadTouchEnabled
                                KeyNavigation.priority: KeyNavigation.BeforeItem
                                KeyNavigation.up: backgroundController
                                KeyNavigation.left: dpadTouch
                                KeyNavigation.right: dpadTouch
                                KeyNavigation.down: {
                                    if(touchIncrement.visible)
                                        touchIncrement
                                    else
                                        posButtons
                                }
                            }
                        }

                        C.SettingRow {
                            id: touchIncrementLayout
                            visible: Chiaki.settings.dpadTouchEnabled
                            title: qsTr("Touch step")
                            description: qsTr("How far each D-pad press moves on the touchpad.")
                            modified: Chiaki.settings.dpadTouchIncrement != 30
                            defaultText: qsTr("0.3 mm")
                            onReset: Chiaki.settings.dpadTouchIncrement = 30

                            C.Slider {
                                id: touchIncrement
                                Layout.preferredWidth: 240
                                from: 1
                                to: 1079
                                stepSize: 1
                                value: Chiaki.settings.dpadTouchIncrement
                                onMoved: Chiaki.settings.dpadTouchIncrement = value
                                KeyNavigation.priority: KeyNavigation.BeforeItem
                                KeyNavigation.up: dpadTouch
                                KeyNavigation.down: {
                                    if(dpadShortcut1.visible)
                                        dpadShortcut1
                                    else
                                        posButtons;
                                }
                            }

                            Label {
                                Layout.preferredWidth: 88
                                horizontalAlignment: Text.AlignRight
                                text: qsTr("%1 mm").arg(touchIncrement.value / 100)
                                font.features: { "tnum": 1 }
                                color: C.Theme.textSecondary
                            }
                        }

                        C.SettingRow {
                            visible: Chiaki.settings.dpadTouchEnabled
                            stacked: true
                            title: qsTr("Switch combo")
                            description: qsTr("Press these buttons together to switch between D-pad and touchpad.")
                            modified: Chiaki.settings.dpadTouchShortcut1 != 9 || Chiaki.settings.dpadTouchShortcut2 != 10 || Chiaki.settings.dpadTouchShortcut3 != 7 || Chiaki.settings.dpadTouchShortcut4 != 0
                            defaultText: qsTr("L1 + R1 + D-pad up")
                            onReset: {
                                Chiaki.settings.dpadTouchShortcut1 = 9
                                Chiaki.settings.dpadTouchShortcut2 = 10
                                Chiaki.settings.dpadTouchShortcut3 = 7
                                Chiaki.settings.dpadTouchShortcut4 = 0
                            }

                            C.ComboBox {
                                id: dpadShortcut1
                                Layout.fillWidth: true
                                Layout.preferredWidth: 160
                                implicitContentWidthPolicy: ComboBox.WidestText
                                firstInFocusChain: false
                                model: [qsTr("Not used"), qsTr("Cross"), qsTr("Moon"), qsTr("Box"), qsTr("Pyramid"), qsTr("D-pad left"), qsTr("D-pad right"), qsTr("D-pad up"), qsTr("D-pad down"), qsTr("L1"), qsTr("R1"), qsTr("L3"), qsTr("R3"), qsTr("Options"), qsTr("Share"), qsTr("Touchpad"), qsTr("PS")]
                                currentIndex: Chiaki.settings.dpadTouchShortcut1
                                onActivated: index => Chiaki.settings.dpadTouchShortcut1 = index
                                KeyNavigation.priority: {
                                    if(!popup.visible)
                                        KeyNavigation.BeforeItem
                                    else
                                        KeyNavigation.AfterItem
                                }
                                KeyNavigation.up: touchIncrement
                                KeyNavigation.down: posButtons
                                KeyNavigation.left: dpadShortcut1
                                KeyNavigation.right: dpadShortcut2
                            }

                            Label {
                                text: "+"
                                color: C.Theme.textTertiary
                                font.pixelSize: C.Theme.fontBody
                            }

                            C.ComboBox {
                                id: dpadShortcut2
                                Layout.fillWidth: true
                                Layout.preferredWidth: 160
                                implicitContentWidthPolicy: ComboBox.WidestText
                                firstInFocusChain: false
                                model: [qsTr("Not used"), qsTr("Cross"), qsTr("Moon"), qsTr("Box"), qsTr("Pyramid"), qsTr("D-pad left"), qsTr("D-pad right"), qsTr("D-pad up"), qsTr("D-pad down"), qsTr("L1"), qsTr("R1"), qsTr("L3"), qsTr("R3"), qsTr("Options"), qsTr("Share"), qsTr("Touchpad"), qsTr("PS")]
                                currentIndex: Chiaki.settings.dpadTouchShortcut2
                                onActivated: index => Chiaki.settings.dpadTouchShortcut2 = index
                                KeyNavigation.priority: {
                                    if(!popup.visible)
                                        KeyNavigation.BeforeItem
                                    else
                                        KeyNavigation.AfterItem
                                }
                                KeyNavigation.up: touchIncrement
                                KeyNavigation.down: posButtons
                                KeyNavigation.left: dpadShortcut1
                                KeyNavigation.right: dpadShortcut3
                            }

                            Label {
                                text: "+"
                                color: C.Theme.textTertiary
                                font.pixelSize: C.Theme.fontBody
                            }

                            C.ComboBox {
                                id: dpadShortcut3
                                Layout.fillWidth: true
                                Layout.preferredWidth: 160
                                implicitContentWidthPolicy: ComboBox.WidestText
                                firstInFocusChain: false
                                model: [qsTr("Not used"), qsTr("Cross"), qsTr("Moon"), qsTr("Box"), qsTr("Pyramid"), qsTr("D-pad left"), qsTr("D-pad right"), qsTr("D-pad up"), qsTr("D-pad down"), qsTr("L1"), qsTr("R1"), qsTr("L3"), qsTr("R3"), qsTr("Options"), qsTr("Share"), qsTr("Touchpad"), qsTr("PS")]
                                currentIndex: Chiaki.settings.dpadTouchShortcut3
                                onActivated: index => Chiaki.settings.dpadTouchShortcut3 = index
                                KeyNavigation.priority: {
                                    if(!popup.visible)
                                        KeyNavigation.BeforeItem
                                    else
                                        KeyNavigation.AfterItem
                                }
                                KeyNavigation.up: touchIncrement
                                KeyNavigation.down: posButtons
                                KeyNavigation.left: dpadShortcut2
                                KeyNavigation.right: dpadShortcut4
                            }

                            Label {
                                text: "+"
                                color: C.Theme.textTertiary
                                font.pixelSize: C.Theme.fontBody
                            }

                            C.ComboBox {
                                id: dpadShortcut4
                                Layout.fillWidth: true
                                Layout.preferredWidth: 160
                                implicitContentWidthPolicy: ComboBox.WidestText
                                firstInFocusChain: false
                                model: [qsTr("Not used"), qsTr("Cross"), qsTr("Moon"), qsTr("Box"), qsTr("Pyramid"), qsTr("D-pad left"), qsTr("D-pad right"), qsTr("D-pad up"), qsTr("D-pad down"), qsTr("L1"), qsTr("R1"), qsTr("L3"), qsTr("R3"), qsTr("Options"), qsTr("Share"), qsTr("Touchpad"), qsTr("PS")]
                                currentIndex: Chiaki.settings.dpadTouchShortcut4
                                onActivated: index => Chiaki.settings.dpadTouchShortcut4 = index
                                KeyNavigation.priority: {
                                    if(!popup.visible)
                                        KeyNavigation.BeforeItem
                                    else
                                        KeyNavigation.AfterItem
                                }
                                KeyNavigation.up: touchIncrement
                                KeyNavigation.down: posButtons
                                KeyNavigation.left: dpadShortcut3
                                KeyNavigation.right: dpadShortcut4
                            }
                        }
                    }

                    C.Section {
                        title: qsTr("Buttons and feedback")

                        C.SettingRow {
                            title: qsTr("Buttons by position")
                            description: qsTr("Map buttons by where they sit, not by their label.")
                            modified: Chiaki.settings.buttonsByPosition
                            defaultText: qsTr("Off")
                            onReset: Chiaki.settings.buttonsByPosition = false

                            C.CheckBox {
                                id: posButtons
                                checked: Chiaki.settings.buttonsByPosition
                                onToggled: Chiaki.settings.buttonsByPosition = checked
                                KeyNavigation.priority: KeyNavigation.BeforeItem
                                KeyNavigation.up: {
                                    if(dpadShortcut1.visible)
                                        dpadShortcut1
                                    else
                                        dpadTouch;
                                }
                                KeyNavigation.down: rumbleHaptics
                                KeyNavigation.left: posButtons
                                KeyNavigation.right: posButtons
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Rumble haptics")
                            description: qsTr("How strongly controllers rumble.")
                            modified: Chiaki.settings.rumbleHapticsIntensity != 3
                            defaultText: qsTr("Normal")
                            onReset: Chiaki.settings.rumbleHapticsIntensity = 3

                            C.ComboBox {
                                id: rumbleHaptics
                                Layout.preferredWidth: 240
                                model: [qsTr("Off"), qsTr("Very weak"), qsTr("Weak"), qsTr("Normal"), qsTr("Strong"), qsTr("Very strong")]
                                currentIndex: Chiaki.settings.rumbleHapticsIntensity
                                onActivated: (index) => Chiaki.settings.rumbleHapticsIntensity = index;
                            }
                        }

                        C.SettingRow {
                            title: qsTr("True haptics intensity")
                            description: qsTr("Scales the strength set on the console.")
                            modified: Math.abs(Chiaki.settings.hapticOverride - 1.0) > 0.01
                            defaultText: qsTr("Console setting")
                            onReset: Chiaki.settings.hapticOverride = 1.0

                            C.Slider {
                                id: hapticOverride
                                Layout.preferredWidth: 240
                                from: 0
                                to: 2
                                stepSize: 0.1
                                value: Chiaki.settings.hapticOverride
                                onMoved: Chiaki.settings.hapticOverride = value;
                                lastInFocusChain: true
                            }

                            Label {
                                Layout.preferredWidth: 88
                                horizontalAlignment: Text.AlignRight
                                text: {
                                    if(hapticOverride.value > 0.99 && hapticOverride.value < 1.01)
                                        qsTr("Console")
                                    else
                                        qsTr("%1%").arg((hapticOverride.value * 100).toFixed(0))
                                }
                                font.features: { "tnum": 1 }
                                color: C.Theme.textSecondary
                            }
                        }
                    }
                }
            }

            Item {
                // Remote (PSN and Hole Punching)
                C.SettingsPage {
                    id: remoteFlick
                    anchors.fill: parent

                    C.Section {
                        id: remoteGrid
                        title: qsTr("PlayStation Network")

                        C.SettingRow {
                            title: qsTr("PSN account")
                            description: openPsnLogin.visible
                                         ? qsTr("Sign in to stream from your consoles over the internet.")
                                         : qsTr("Signed in. Clear the token to sign out.")

                            C.Button {
                                id: openPsnLogin
                                firstInFocusChain: visible
                                highlighted: true
                                text: qsTr("Sign in to PSN")
                                onClicked: {
                                    root.showPSNTokenDialog(false)
                                }
                                visible: !Chiaki.settings.psnRefreshToken || !Chiaki.settings.psnAuthToken || !Chiaki.settings.psnAuthTokenExpiry || !Chiaki.settings.psnAccountId
                            }

                            C.Button {
                                id: resetPsnTokens
                                destructive: true
                                text: qsTr("Clear PSN token")
                                firstInFocusChain: !openPsnLogin.visible
                                onClicked: {
                                    Chiaki.settings.psnRefreshToken = ""
                                    Chiaki.settings.psnAuthToken = ""
                                    Chiaki.settings.psnAuthTokenExpiry = ""
                                    Chiaki.settings.psnAccountId = ""
                                    openPsnLogin.forceActiveFocus(Qt.TabFocusReason);
                                }
                                visible: Chiaki.settings.psnRefreshToken && Chiaki.settings.psnAuthToken && Chiaki.settings.psnAuthTokenExpiry && Chiaki.settings.psnAccountId
                            }
                        }
                    }

                    C.Section {
                        title: qsTr("Hole punching")
                        description: qsTr("How the app finds a path to your console over the internet.")

                        C.SettingRow {
                            title: qsTr("Port guessing")
                            description: qsTr("Always use STUN port guessing.")
                            modified: Chiaki.settings.portGuessingEnabled
                            defaultText: qsTr("Off")
                            onReset: Chiaki.settings.portGuessingEnabled = false

                            C.CheckBox {
                                id: holePunchGuessingCheckbox
                                checked: Chiaki.settings.portGuessingEnabled
                                onToggled: Chiaki.settings.portGuessingEnabled = checked
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Port guesses")
                            modified: Chiaki.settings.portGuessCount != 75
                            defaultText: qsTr("75")
                            onReset: Chiaki.settings.portGuessCount = 75

                            C.Slider {
                                id: portGuessCountSlider
                                Layout.preferredWidth: 240
                                from: 0
                                to: 75
                                stepSize: 1
                                value: Chiaki.settings.portGuessCount
                                onMoved: Chiaki.settings.portGuessCount = value
                            }

                            Label {
                                Layout.preferredWidth: 88
                                horizontalAlignment: Text.AlignRight
                                text: portGuessCountSlider.value
                                font.features: { "tnum": 1 }
                                color: C.Theme.textSecondary
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Guessing sockets")
                            modified: Chiaki.settings.portGuessSocketCount != 250
                            defaultText: qsTr("250")
                            onReset: Chiaki.settings.portGuessSocketCount = 250

                            C.Slider {
                                id: portGuessSocketSlider
                                Layout.preferredWidth: 240
                                from: 0
                                to: 500
                                stepSize: 1
                                value: Chiaki.settings.portGuessSocketCount
                                onMoved: Chiaki.settings.portGuessSocketCount = value
                                lastInFocusChain: true
                            }

                            Label {
                                Layout.preferredWidth: 88
                                horizontalAlignment: Text.AlignRight
                                text: portGuessSocketSlider.value
                                font.features: { "tnum": 1 }
                                color: C.Theme.textSecondary
                            }
                        }
                    }
                }
            }

            Item {
                // Config (Options such as Import/Export and Logging)
                C.SettingsPage {
                    id: configFlick
                    anchors.fill: parent

                    C.Section {
                        id: configGrid
                        title: qsTr("Profile")

                        C.SettingRow {
                            title: qsTr("Current profile")
                            description: Chiaki.settings.currentProfile ? Chiaki.settings.currentProfile : qsTr("default")

                            C.Button {
                                id: profile
                                firstInFocusChain: true
                                text: qsTr("Manage profiles")
                                onClicked: {
                                    root.showProfileDialog()
                                }
                            }
                        }
                    }

                    C.Section {
                        title: qsTr("Settings file")

                        C.SettingRow {
                            title: qsTr("Export settings")
                            description: qsTr("Save all settings to a file.")

                            C.Button {
                                id: exportButton
                                text: qsTr("Export")
                                onClicked: {
                                    Chiaki.settings.exportSettings();
                                }
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Import settings")
                            description: qsTr("Load settings from a file.")

                            C.Button {
                                id: importButton
                                text: qsTr("Import")
                                onClicked: {
                                    Chiaki.settings.importSettings();
                                }
                            }
                        }
                    }

                    C.Section {
                        title: qsTr("About")

                        C.SettingRow {
                            title: qsTr("About %1-ng").arg(Qt.application.name)
                            description: qsTr("Version %1").arg(Qt.application.version)

                            C.Button {
                                id: aboutButton
                                text: qsTr("Show")
                                onClicked: aboutDialog.open()
                            }
                        }
                    }

                    C.Section {
                        title: qsTr("Logs")

                        C.SettingRow {
                            title: qsTr("Sanitize logs")
                            description: qsTr("Remove personal details from log files.")
                            modified: !Chiaki.settings.logSanitize
                            defaultText: qsTr("On")
                            onReset: Chiaki.settings.logSanitize = true

                            C.CheckBox {
                                checked: Chiaki.settings.logSanitize
                                onToggled: Chiaki.settings.logSanitize = checked
                            }
                        }

                        C.SettingRow {
                            title: qsTr("Verbose logging")
                            description: qsTr("Write more detail to the logs, for troubleshooting.")
                            modified: Chiaki.settings.logVerbose
                            defaultText: qsTr("Off")
                            onReset: Chiaki.settings.logVerbose = false

                            C.CheckBox {
                                checked: Chiaki.settings.logVerbose
                                lastInFocusChain: true
                                onToggled: Chiaki.settings.logVerbose = checked
                            }
                        }
                    }
                }
            }
        }

        Connections {
            target: dialog.Window.window
            function onActiveFocusItemChanged() {
                dialog.ensureActiveFocusVisible()
            }
        }

        Item {
            Timer {
                id: openTimer
                interval: 100
                running: false
                onTriggered: {
                    if(controllerMappingDialog.resetMapping)
                    {
                        if(!Chiaki.controllerMappingDefaultMapping)
                        {
                            quitControllerMapping = false;
                            Chiaki.controllerMappingReset();
                        }
                        controllerMappingDialog.close();
                    }
                    else
                    {
                        controllerMappingChange.forceActiveFocus(Qt.TabFocusReason);
                        root.showControllerMappingDialog();
                        quitControllerMapping = false;
                        controllerMappingDialog.resetFocus = false;
                        controllerMappingDialog.close();
                    }
                }
            }
        }

        Dialog {
            id: aboutDialog
            parent: Overlay.overlay
            x: Math.round((root.width - width) / 2)
            y: Math.round((root.height - height) / 2)
            title: qsTr("About %1-ng").arg(Qt.application.name)
            modal: true
            standardButtons: Dialog.Ok
            Material.roundedScale: Material.MediumScale
            Material.background: C.Theme.raised
            onAboutToHide: aboutButton.forceActiveFocus(Qt.TabFocusReason)

            RowLayout {
                spacing: 50
                onVisibleChanged: if (visible) forceActiveFocus(Qt.TabFocusReason)
                Keys.onReturnPressed: aboutDialog.close()
                Keys.onEscapePressed: aboutDialog.close()

                Image {
                    Layout.preferredWidth: 200
                    fillMode: Image.PreserveAspectFit
                    verticalAlignment: Image.AlignTop
                    source: "qrc:icons/chiaking-logo.svg"
                }

                Label {
                    Layout.preferredWidth: 400
                    verticalAlignment: Text.AlignTop
                    wrapMode: Text.Wrap
                    text: "<h1>chiaki-ng</h1> by Street Pea, version %1
                        <h2>Fork of Chiaki</h2> by Florian Markl at version 2.1.1

                        <p>This program is free software: you can redistribute it and/or modify
                        it under the terms of the GNU Affero General Public License version 3
                        as published by the Free Software Foundation.</p>

                        <p>This program is distributed in the hope that it will be useful,
                        but WITHOUT ANY WARRANTY; without even the implied warranty of
                        MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
                        GNU General Public License for more details.</p>".arg(Qt.application.version)
                }
            }
        }

        Dialog {
            id: keyDialog
            focus: false
            property int buttonValue
            property var buttonCallback
            property var keysIndex
            parent: Overlay.overlay
            x: Math.round((root.width - width) / 2)
            y: Math.round((root.height - height) / 2)
            title: qsTr("Key Capture")
            modal: true
            standardButtons: Dialog.Close
            closePolicy: Popup.CloseOnPressOutside
            onOpened: keyLabel.forceActiveFocus(Qt.TabFocusReason)
            onClosed: {
                let item = chiakiKeys.itemAt(keysIndex)
                if(item)
                {
                    let item2 = item.children[1];
                    if(item2)
                        item2.forceActiveFocus(Qt.TabFocusReason);
                }
                keyLabel.focus = false;
                focus = false;
            }
            Material.roundedScale: Material.MediumScale
            Material.background: C.Theme.raised

            function show(opts) {
                buttonValue = opts.value;
                buttonCallback = opts.callback;
                keysIndex = opts.mappingIndex;
                open();
            }

            Label {
                id: keyLabel
                focus: true
                text: qsTr("Press any key to configure button or click close")
                Keys.onReleased: (event) => {
                    var name = Chiaki.settings.changeControllerKey(keyDialog.buttonValue, event.key);
                    keyDialog.buttonCallback(name);
                    keyDialog.close();
                }
            }
        }

        Dialog {
            id: controllerMappingDialog
            property bool resetFocus: true
            property bool resetMapping: false
            parent: Overlay.overlay
            x: Math.round((root.width - width) / 2)
            y: Math.round((root.height - height) / 2)
            title: qsTr("Controller Capture")
            modal: true
            standardButtons: Dialog.Close
            closePolicy: Popup.CloseOnPressOutside
            onOpened: {
                controllerLabel.forceActiveFocus(Qt.TabFocusReason);
                Chiaki.beginControllerMapping(resetMapping);
            }
            onClosed: {
                if(resetFocus)
                {
                    if(resetMapping)
                        controllerMappingReset.forceActiveFocus(Qt.TabFocusReason);
                    else
                        controllerMappingChange.forceActiveFocus(Qt.TabFocusReason);
                    focus = false;
                }
                else
                {
                    resetFocus = true;
                    focus = false;
                }
                if(quitControllerMapping)
                    Chiaki.controllerMappingQuit();
                else
                    quitControllerMapping = true;
            }
            Material.roundedScale: Material.MediumScale
            Material.background: C.Theme.raised

            function show(opts) {
                resetMapping = opts.reset;
                open();
            }
            Label {
                id: controllerLabel
                text: qsTr("Choose the controller by pressing any button on the controller")
            }
        }

        Dialog {
            id: steamControllerMappingDialog
            property bool resetMapping: false
            parent: Overlay.overlay
            x: Math.round((root.width - width) / 2)
            y: Math.round((root.height - height) / 2)
            title: qsTr("Controller Managed by Steam")
            modal: true
            standardButtons: Dialog.Close
            closePolicy: Popup.NoAutoClose
            onOpened: {
                steamLabel.forceActiveFocus(Qt.TabFocusReason);
            }
            onClosed: {
                if(resetMapping)
                    controllerMappingReset.forceActiveFocus(Qt.TabFocusReason);
                else
                    controllerMappingChange.forceActiveFocus(Qt.TabFocusReason);
                focus = false;
            }
            Material.roundedScale: Material.MediumScale
            Material.background: C.Theme.raised

            Label {
                id: steamLabel
                wrapMode: TextEdit.Wrap
                text: qsTr("This controller is managed by Steam.\nPlease use Steam to map controller or disable Steam Input for the controller before mapping here.")
                Keys.onReturnPressed: steamControllerMappingDialog.close();
                Keys.onEscapePressed: steamControllerMappingDialog.close();
            }
        }

        Connections {
            target: Chiaki

            function onControllerMappingInProgressChanged()
            {
                if(Chiaki.controllerMappingInProgress)
                    openTimer.start();
            }

            function onControllerMappingSteamControllerSelected()
            {
                controllerMappingDialog.resetFocus = false;
                quitControllerMapping = false;
                steamControllerMappingDialog.resetMapping = controllerMappingDialog.resetMapping;
                controllerMappingDialog.close();
                steamControllerMappingDialog.open();
            }
        }
    }
}
