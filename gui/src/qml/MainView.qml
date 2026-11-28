import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import org.streetpea.chiaking

import "controls" as C

Pane {
    padding: 0
    id: consolePane
    background: Rectangle { color: C.Theme.canvas }

    readonly property int visibleHostCount: {
        let n = 0;
        for (let i = 0; i < Chiaki.hosts.length; ++i) {
            if (Chiaki.hosts[i].display)
                ++n;
        }
        return n;
    }
    StackView.onActivated: {
        forceActiveFocus(Qt.TabFocusReason);
        if(!Chiaki.autoConnect && !root.initialAsk && !Chiaki.window.directStream)
        {
            root.initialAsk = true;
            if(Chiaki.settings.addSteamShortcutAsk && (typeof Chiaki.createSteamShortcut === "function"))
                root.showRemindDialog(qsTr("Official Steam artwork + controller layout"), qsTr("Would you like to either create a new non-Steam game for chiaki-ng\nor update an existing non-Steam game with the official artwork and controller layout?") + "\n\n" + qsTr("(Note: If you select no now and want to do this later, click the button or press R3 from the main menu.)"), false, () => root.showSteamShortcutDialog(true));
            else if(Chiaki.settings.remotePlayAsk)
            {
                if(!Chiaki.settings.psnRefreshToken || !Chiaki.settings.psnAuthToken || !Chiaki.settings.psnAuthTokenExpiry || !Chiaki.settings.psnAccountId)
                    root.showRemindDialog(qsTr("Remote Play via PSN"), qsTr("Would you like to connect to PSN?\nThis enables:\n- Automatic registration\n- Playing outside of your home network without port forwarding?") + "\n\n" + qsTr("(Note: If you select no now and want to do this later, go to the Config section of the settings.)"), true, () => root.showPSNTokenDialog(false));
                else
                    Chiaki.settings.remotePlayAsk = false;
            }
        }
    }
    Keys.onUpPressed: {
        if(hostsView.currentItem && hostsView.currentItem.visible)
        {
            hostsView.decrementCurrentIndex()
            while(!hostsView.currentItem.visible)
                hostsView.decrementCurrentIndex()
        }
    }
    Keys.onDownPressed: {
        if(hostsView.currentItem && hostsView.currentItem.visible)
        {
            hostsView.incrementCurrentIndex()
            while(!hostsView.currentItem.visible)
                 hostsView.incrementCurrentIndex()
        }
    }
    Keys.onMenuPressed: settingsButton.clicked()
    Keys.onReturnPressed: if (hostsView.currentItem) hostsView.currentItem.connectToHost()
    Keys.onYesPressed: if (hostsView.currentItem) hostsView.currentItem.wakeUpHost()
    Keys.onNoPressed: if (hostsView.currentItem) hostsView.currentItem.deleteHost()
    Keys.onEscapePressed: root.showConfirmDialog(qsTr("Quit"), qsTr("Are you sure you want to quit?"), () => Qt.quit())
    Keys.onPressed: (event) => {
        if (event.modifiers)
            return;
        switch (event.key) {
        case Qt.Key_PageUp:
            if (hostsView.currentItem) hostsView.currentItem.setConsolePin();
            event.accepted = true;
            break;
        case Qt.Key_PageDown:
            if (Chiaki.settings.psnAuthToken) Chiaki.refreshPsnToken();
            event.accepted = true;
            break;
        case Qt.Key_F1:
            if (typeof Chiaki.createSteamShortcut === "function") root.showSteamShortcutDialog(false);
            event.accepted = true;
            break;
        case Qt.Key_F2:
            root.showManualHostDialog();
            event.accepted = true;
            break;
        }
    }

    // Flat button with a stroke icon, a label and an optional gamepad glyph after the label.
    component ActionButton: C.Button {
        id: action
        property string iconName
        property color iconColor: action.labelColor
        property string hint
        property bool showHint: true
        property string tip
        flat: true
        focusPolicy: Qt.NoFocus
        leftPadding: C.Theme.space3
        rightPadding: C.Theme.space3
        Accessible.name: text.length ? text : tip
        ToolTip.visible: hovered && tip.length > 0
        ToolTip.delay: 600
        ToolTip.text: tip
        contentItem: RowLayout {
            spacing: C.Theme.space2
            C.Icon {
                Layout.alignment: Qt.AlignVCenter
                visible: action.iconName.length > 0
                name: action.iconName
                color: action.iconColor
                size: 20
            }
            Label {
                Layout.alignment: Qt.AlignVCenter
                visible: text.length > 0
                text: action.text
                font: action.font
                color: action.labelColor
            }
            Image {
                Layout.alignment: Qt.AlignVCenter
                Layout.preferredWidth: 24
                Layout.preferredHeight: 24
                visible: action.showHint && action.hint.length > 0 && status !== Image.Error
                sourceSize: Qt.size(24, 24)
                source: action.hint
            }
        }
    }

    // Header: app mark on the left, actions on the right.
    ToolBar {
        id: toolBar
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
        }
        height: C.Theme.toolbarHeight
        background: Rectangle {
            color: C.Theme.surface
            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 1
                color: C.Theme.border
            }
        }

        RowLayout {
            anchors {
                fill: parent
                leftMargin: C.Theme.space5
                rightMargin: C.Theme.space4
            }
            spacing: C.Theme.space2

            Image {
                id: logoImage
                Layout.alignment: Qt.AlignVCenter
                Layout.preferredHeight: 36
                Layout.preferredWidth: 60
                fillMode: Image.PreserveAspectFit
                source: "qrc:/icons/chiaking-logo-white.svg"
                sourceSize: Qt.size(120, 72)
            }

            Label {
                Layout.alignment: Qt.AlignVCenter
                text: "chiaki-ng"
                font.pixelSize: C.Theme.fontTitle
                font.weight: Font.DemiBold
                font.letterSpacing: -0.2
                color: C.Theme.text
            }

            Item { Layout.fillWidth: true }

            ActionButton {
                iconName: "gamepad"
                text: qsTr("Steam shortcut")
                hint: "qrc:/icons/l3.svg"
                tip: qsTr("Create or update the Steam shortcut (F1)")
                onClicked: root.showSteamShortcutDialog(false)
                visible: typeof Chiaki.createSteamShortcut === "function"
            }

            ActionButton {
                iconName: "refresh"
                text: qsTr("Refresh PSN")
                hint: "qrc:/icons/r1.svg"
                tip: qsTr("Refresh consoles from PSN (Page Down)")
                onClicked: Chiaki.refreshPsnToken();
                visible: Chiaki.settings.psnAuthToken
            }

            ActionButton {
                iconName: "plus"
                text: qsTr("Add console")
                hint: "qrc:/icons/r3.svg"
                tip: qsTr("Add a console by its address (F2)")
                onClicked: root.showManualHostDialog()
            }

            ActionButton {
                id: settingsButton
                iconName: "settings"
                text: qsTr("Settings")
                tip: qsTr("Settings (Menu)")
                onClicked: root.showSettingsDialog()
            }

            Rectangle {
                Layout.alignment: Qt.AlignVCenter
                Layout.leftMargin: C.Theme.space1
                Layout.rightMargin: C.Theme.space1
                implicitWidth: 1
                implicitHeight: 24
                color: C.Theme.border
            }

            ActionButton {
                iconName: "x"
                iconColor: hovered ? C.Theme.text : C.Theme.textSecondary
                tip: qsTr("Quit")
                Layout.preferredWidth: C.Theme.controlHeight
                onClicked: Qt.quit()
            }
        }
    }

    Item {
        id: content
        anchors {
            top: toolBar.bottom
            bottom: footer.top
            horizontalCenter: parent.horizontalCenter
        }
        width: Math.min(parent.width - 2 * C.Theme.space5, 1200)

        Label {
            id: listTitle
            anchors {
                top: parent.top
                left: parent.left
                topMargin: C.Theme.space5
                leftMargin: C.Theme.space1
            }
            visible: consolePane.visibleHostCount > 0
            text: qsTr("Consoles")
            font.pixelSize: C.Theme.fontSmall
            font.weight: Font.DemiBold
            font.letterSpacing: 0.4
            font.capitalization: Font.AllUppercase
            color: C.Theme.textSecondary
        }

        ListView {
            id: hostsView
            keyNavigationWraps: true
            anchors {
                top: listTitle.bottom
                left: parent.left
                right: parent.right
                bottom: parent.bottom
                topMargin: C.Theme.space3
            }
            clip: true
            model: Chiaki.hosts
            onCountChanged: {
                if(!hostsView.currentItem)
                    hostsView.incrementCurrentIndex();
                if(!hostsView.currentItem)
                    return;
                if(!hostsView.currentItem.visible)
                {
                    for(var i = 0; i < hostsView.count; i++)
                    {
                        hostsView.incrementCurrentIndex()
                        if(hostsView.currentItem.visible)
                        {
                            break;
                        }
                    }
                }
            }
            delegate: ItemDelegate {
                visible: modelData.display
                id: delegate
                width: parent ? parent.width : 0
                height: modelData.display ? 120 + C.Theme.space3 : 0
                highlighted: ListView.isCurrentItem
                onClicked: connectToHost()
                padding: 0

                function connectToHost() {
                    if(modelData.discovered)
                        Chiaki.connectToHost(index, modelData.name);
                    else
                        Chiaki.connectToHost(index);
                }

                function wakeUpHost() {
                    if(!modelData.discovered && !modelData.duid)
                        Chiaki.wakeUpHost(index);
                }

                function deleteHost() {
                    if (modelData.manual)
                        root.showConfirmDialog(qsTr("Delete Console"), qsTr("Are you sure you want to delete this console?"), () => {Chiaki.deleteHost(index)});
                            
                    else if (modelData.discovered && !modelData.registered)
                        root.showConfirmDialog(qsTr("Hide Console"), qsTr("Are you sure you want to hide this console?") + "\n\n" + qsTr("Note: You can unhide from the Consoles section of the Settings under Hidden Consoles"), () => Chiaki.hideHost(modelData.mac, modelData.name));

                }

                function setConsolePin() {
                    root.showConsolePinDialog(index);
                }

                // Semantic state: green when it can stream now, yellow in rest mode, neutral otherwise.
                readonly property bool viaPsn: !!modelData.duid && !modelData.discovered
                readonly property string stateTone: {
                    if (viaPsn)
                        return "neutral";
                    if (modelData.state == "standby")
                        return "warning";
                    if (modelData.state == "ready" && modelData.registered)
                        return "success";
                    return "neutral";
                }
                readonly property string stateText: {
                    if (viaPsn)
                        return qsTr("Via PSN");
                    if (modelData.state == "standby")
                        return qsTr("Standby");
                    if (!modelData.registered)
                        return qsTr("Not registered");
                    if (modelData.state == "ready")
                        return qsTr("Ready");
                    return qsTr("Not detected");
                }

                contentItem: Item { }

                background: Item {
                    Rectangle {
                        anchors {
                            fill: parent
                            bottomMargin: C.Theme.space3
                        }
                        radius: C.Theme.radiusLarge
                        color: delegate.down ? C.Theme.overlay : delegate.hovered ? C.Theme.raised : C.Theme.surface
                        border.width: delegate.highlighted ? 2 : 1
                        border.color: delegate.highlighted ? C.Theme.accent : C.Theme.border
                        Behavior on color { ColorAnimation { duration: C.Theme.animFast } }
                    }
                }

                RowLayout {
                    anchors {
                        fill: parent
                        leftMargin: C.Theme.space4
                        rightMargin: C.Theme.space4
                        bottomMargin: C.Theme.space3
                    }
                    spacing: C.Theme.space5

                    Rectangle {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.preferredWidth: 136
                        Layout.preferredHeight: 84
                        radius: C.Theme.radius
                        color: C.Theme.canvas

                        Image {
                            id: consoleImage
                            anchors {
                                fill: parent
                                margins: C.Theme.space3
                            }
                            fillMode: Image.PreserveAspectFit
                            source: "image://svg/console-ps" + (modelData.ps5 ? "5" : "4") + (modelData.state == "standby" ? "#light_standby" : "#light_on")
                            sourceSize: Qt.size(width, height)
                        }

                        Label {
                            anchors.centerIn: parent
                            visible: consoleImage.status !== Image.Ready
                            text: modelData.ps5 ? "PS5" : "PS4"
                            font.pixelSize: C.Theme.fontTitle
                            font.weight: Font.DemiBold
                            color: C.Theme.textTertiary
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        spacing: C.Theme.space1

                        RowLayout {
                            id: nameRow
                            Layout.fillWidth: true
                            spacing: C.Theme.space3

                            Label {
                                Layout.maximumWidth: nameRow.width - stateChip.implicitWidth - nameRow.spacing
                                text: modelData.name || ""
                                elide: Text.ElideRight
                                font.pixelSize: C.Theme.fontTitle
                                font.weight: Font.DemiBold
                                color: C.Theme.text
                            }

                            C.Chip {
                                id: stateChip
                                text: delegate.stateText
                                tone: delegate.stateTone
                            }

                            Item { Layout.fillWidth: true }
                        }

                        Label {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            font.pixelSize: C.Theme.fontSmall
                            color: C.Theme.textSecondary
                            text: {
                                let parts = [];
                                if (modelData.address)
                                    parts.push(Chiaki.settings.streamerMode ? qsTr("Address hidden") : modelData.address);
                                if (modelData.duid)
                                {
                                    if(modelData.discovered)
                                        parts.push(qsTr("Automatic registration available"));
                                    else
                                        parts.push(qsTr("Remote connection via PSN"));
                                }
                                else if(modelData.discovered)
                                    parts.push(modelData.manual ? qsTr("Discovered + manual") : qsTr("Discovered"));
                                else
                                    parts.push(qsTr("Manual"));
                                return parts.join("  ·  ");
                            }
                        }

                        Label {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            font.pixelSize: C.Theme.fontCaption
                            color: C.Theme.textTertiary
                            visible: text.length > 0
                            text: {
                                let parts = [];
                                if (modelData.mac)
                                    parts.push(qsTr("ID %1 (%2)").arg(Chiaki.settings.streamerMode ? qsTr("hidden") : modelData.mac).arg(modelData.registered ? qsTr("registered") : qsTr("unregistered")));
                                if (!modelData.duid && modelData.discovered)
                                {
                                    if (modelData.app)
                                        parts.push(qsTr("Playing %1").arg(modelData.app));
                                    if (modelData.titleId)
                                        parts.push(qsTr("Title ID %1").arg(modelData.titleId));
                                }
                                return parts.join("  ·  ");
                            }
                        }
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignVCenter
                        spacing: C.Theme.space2

                        ActionButton {
                            text: modelData.manual ? qsTr("Delete") : qsTr("Hide")
                            iconName: modelData.manual ? "trash" : "eye-off"
                            destructive: modelData.manual
                            hint: root.controllerButton("box")
                            showHint: delegate.highlighted
                            visible: modelData.manual || (modelData.discovered && !modelData.registered)
                            onClicked: delegate.deleteHost()
                        }

                        ActionButton {
                            text: qsTr("Console PIN")
                            iconName: "lock"
                            tip: qsTr("Update console PIN (Page Up)")
                            hint: "qrc:/icons/l1.svg"
                            showHint: delegate.highlighted
                            visible: modelData.registered
                            onClicked: delegate.setConsolePin()
                        }

                        ActionButton {
                            text: qsTr("Wake up")
                            iconName: "power"
                            hint: root.controllerButton("pyramid")
                            showHint: delegate.highlighted
                            visible: modelData.registered && !modelData.duid && !modelData.discovered
                            onClicked: delegate.wakeUpHost()
                        }

                        ActionButton {
                            Layout.leftMargin: C.Theme.space2
                            flat: false
                            highlighted: delegate.highlighted
                            leftPadding: C.Theme.space4
                            rightPadding: C.Theme.space4
                            text: modelData.registered ? qsTr("Connect") : qsTr("Register")
                            iconName: modelData.registered ? "play" : "link"
                            hint: root.controllerButton("cross")
                            showHint: delegate.highlighted
                            onClicked: delegate.connectToHost()
                        }
                    }
                }
            }
        }

        // Empty state: shown while no console is listed.
        ColumnLayout {
            anchors.centerIn: parent
            width: Math.min(520, parent.width)
            visible: consolePane.visibleHostCount === 0
            spacing: C.Theme.space4

            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: 64
                implicitHeight: 64
                radius: C.Theme.radiusLarge
                color: C.Theme.raised
                border.width: 1
                border.color: C.Theme.border

                C.Icon {
                    anchors.centerIn: parent
                    name: Chiaki.discoveryEnabled ? "search" : "wifi-off"
                    size: 28
                    color: C.Theme.textSecondary
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: C.Theme.space2

                Label {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: qsTr("No consoles found")
                    font.pixelSize: C.Theme.fontHeading
                    font.weight: Font.DemiBold
                    color: C.Theme.text
                }

                Label {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: Chiaki.discoveryEnabled
                          ? qsTr("Looking for PlayStation consoles on your network. Make sure yours is on or in rest mode.")
                          : qsTr("Console discovery is off. Turn it on, or add a console by its address.")
                    font.pixelSize: C.Theme.fontBody
                    color: C.Theme.textSecondary
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: C.Theme.space2
                spacing: C.Theme.space3

                ActionButton {
                    flat: false
                    highlighted: true
                    leftPadding: C.Theme.space4
                    rightPadding: C.Theme.space4
                    iconName: "plus"
                    text: qsTr("Add console")
                    hint: "qrc:/icons/r3.svg"
                    onClicked: root.showManualHostDialog()
                }

                ActionButton {
                    flat: false
                    leftPadding: C.Theme.space4
                    rightPadding: C.Theme.space4
                    iconName: "wifi"
                    text: qsTr("Turn on discovery")
                    visible: !Chiaki.discoveryEnabled
                    onClicked: Chiaki.discoveryEnabled = true
                }
            }
        }
    }

    // Footer: discovery toggle on the left, version on the right.
    Item {
        id: footer
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        height: 64

        ActionButton {
            anchors {
                left: parent.left
                verticalCenter: parent.verticalCenter
                leftMargin: C.Theme.space4
            }
            iconName: checked ? "wifi" : "wifi-off"
            iconColor: checked ? C.Theme.accent : C.Theme.textTertiary
            text: checked ? qsTr("Discovery on") : qsTr("Discovery off")
            tip: qsTr("Look for consoles on your local network")
            font.pixelSize: C.Theme.fontSmall
            checkable: true
            checked: Chiaki.discoveryEnabled
            onToggled: Chiaki.discoveryEnabled = !Chiaki.discoveryEnabled
        }

        Label {
            anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
                rightMargin: C.Theme.space5
            }
            text: Qt.application.version
            font.pixelSize: C.Theme.fontCaption
            font.features: { "tnum": 1 }
            color: C.Theme.textTertiary
        }
    }
}
