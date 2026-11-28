import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Window

import org.streetpea.chiaking

import "controls" as C

Item {
    id: view

    readonly property var hostWindow: view.Window.window
    property bool sessionError: false
    property bool sessionLoading: true
    property list<Item> restoreFocusItems
    readonly property bool useSeparateMenuWindow: Chiaki.window.runtimeRendererBackend === 1
    readonly property int streamMenuHeight: 200
    readonly property bool streamStatsVisible: Chiaki.settings.showStreamStats && Chiaki.session && !(menuController.open || menuController.closing) && !sessionLoading && !sessionError && !(Chiaki.settings.audioVideoDisabled & 0x02)
    property int separateMenuX: 0
    property int separateMenuY: 0
    property int separateMenuWidth: 0
    property int separateStatsX: 0
    property int separateStatsY: 0
    property int separateStatsWidth: 0
    property int separateStatsHeight: 0
    property int separateDialogX: 0
    property int separateDialogY: 0
    property bool sessionStopDialogActive: false
    property bool sessionPinDialogActive: false
    // Same threshold the "Unstable connection" indicator uses (Settings › packet loss notification).
    readonly property bool packetLossHigh: Chiaki.session ? Chiaki.session.averagePacketLoss > (Chiaki.settings.wifiDroppedNotif * 0.01) : false

    // Same colour at a lower opacity, so panels over the video stay translucent.
    function tint(color, alpha) {
        return Qt.rgba(color.r, color.g, color.b, alpha);
    }

    // Compact toggle/action button for the stream menu. Focus (gamepad or keyboard) draws an
    // accent ring; a checked toggle gets the soft accent fill. Key handling stays the plain
    // ToolButton's, so every Keys/KeyNavigation handler below behaves as before.
    component MenuButton: ToolButton {
        id: menuButton
        property string iconName
        readonly property color labelColor: !enabled ? C.Theme.textTertiary : checked ? C.Theme.accentHover : C.Theme.text
        implicitHeight: 40
        leftPadding: C.Theme.space2
        rightPadding: C.Theme.space2
        topPadding: 0
        bottomPadding: 0
        font.pixelSize: C.Theme.fontSmall
        font.weight: Font.Medium
        Layout.alignment: Qt.AlignVCenter

        contentItem: RowLayout {
            spacing: C.Theme.space2
            C.Icon {
                Layout.alignment: Qt.AlignVCenter
                visible: menuButton.iconName !== ""
                name: menuButton.iconName
                size: 18
                color: menuButton.labelColor
            }
            Label {
                Layout.alignment: Qt.AlignVCenter
                visible: text !== ""
                text: menuButton.text
                font: menuButton.font
                color: menuButton.labelColor
            }
        }

        background: Rectangle {
            implicitWidth: 40
            implicitHeight: 40
            radius: C.Theme.radius
            color: {
                if (menuButton.checked)
                    return C.Theme.accentSoft;
                if (menuButton.down)
                    return C.Theme.overlay;
                if (menuButton.hovered || menuButton.activeFocus)
                    return C.Theme.raised;
                return "transparent";
            }
            border.width: menuButton.activeFocus ? 2 : 0
            border.color: C.Theme.accent
            Behavior on color { ColorAnimation { duration: C.Theme.animFast } }
        }
    }

    // Hairline between groups of menu controls.
    component MenuDivider: Rectangle {
        Layout.alignment: Qt.AlignVCenter
        Layout.leftMargin: C.Theme.space1
        Layout.rightMargin: C.Theme.space1
        implicitWidth: 1
        implicitHeight: 32
        color: C.Theme.border
    }

    // Value + caption shown next to a vertical slider ("75%" over "Volume").
    component SliderReadout: ColumnLayout {
        property alias value: readoutValue.text
        property alias caption: readoutCaption.text
        Layout.alignment: Qt.AlignVCenter
        spacing: 0
        Label {
            id: readoutValue
            font.pixelSize: C.Theme.fontSmall
            font.weight: Font.Medium
            font.features: { "tnum": 1 }
            color: C.Theme.text
        }
        Label {
            id: readoutCaption
            font.pixelSize: C.Theme.fontCaption
            color: C.Theme.textTertiary
        }
    }

    // Accent ring drawn inside a slider while it has focus.
    component FocusRing: Rectangle {
        anchors.fill: parent
        radius: C.Theme.radius
        color: "transparent"
        border.width: 2
        border.color: C.Theme.accent
    }

    // Large dialog button for the couch: the focused button takes the solid accent fill, the
    // others a raised fill, so the current choice is obvious from across the room. A plain
    // Button (not C.Button) so Return/Escape/KeyNavigation handling stays exactly the same.
    component DialogButton: Button {
        id: dialogButton
        implicitHeight: 56
        leftPadding: C.Theme.space5
        rightPadding: C.Theme.space5
        font.pixelSize: C.Theme.fontBody
        font.weight: Font.Medium
        font.capitalization: Font.MixedCase
        contentItem: Label {
            text: dialogButton.text
            font: dialogButton.font
            color: dialogButton.activeFocus ? C.Theme.textOnAccent : dialogButton.enabled ? C.Theme.text : C.Theme.textTertiary
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        background: Rectangle {
            implicitWidth: 120
            implicitHeight: 56
            radius: C.Theme.radius
            color: dialogButton.activeFocus ? (dialogButton.hovered ? C.Theme.accentHover : C.Theme.accent)
                 : dialogButton.down ? C.Theme.hover
                 : dialogButton.hovered ? C.Theme.overlay
                 : C.Theme.raised
            border.width: dialogButton.activeFocus ? 0 : 1
            border.color: C.Theme.border
            Behavior on color { ColorAnimation { duration: C.Theme.animFast } }
        }
    }

    // Translucent dark card used for everything that floats over the video.
    component OverlayPanel: Rectangle {
        radius: C.Theme.radiusLarge
        color: view.tint(C.Theme.surface, 0.9)
        border.width: 1
        border.color: C.Theme.border
    }

    function grabInput(item) {
        Chiaki.window.grabInput();
        restoreFocusItems.push(hostWindow ? hostWindow.activeFocusItem : null);
        if (item)
            item.forceActiveFocus(Qt.TabFocusReason);
    }

    function releaseInput() {
        Chiaki.window.releaseInput();
        let item = restoreFocusItems.pop();
        if (item && item.visible)
            item.forceActiveFocus(Qt.TabFocusReason);
    }

    function updateSeparateMenuGeometry() {
        if (!hostWindow)
            return;
        const topLeft = view.mapToGlobal(0, 0);
        if (useSeparateMenuWindow) {
            separateMenuX = Math.round(topLeft.x);
            separateMenuY = Math.round(topLeft.y + view.height - streamMenuHeight);
            separateMenuWidth = Math.round(view.width);
            separateStatsX = Math.round(topLeft.x);
            separateStatsY = Math.round(topLeft.y);
            separateStatsWidth = Math.round(view.width);
            separateStatsHeight = Math.round(view.height);
        }
    }

    function updateSeparateDialogGeometry(width, height) {
        if (!useSeparateMenuWindow || !hostWindow)
            return;
        separateDialogX = Math.round(hostWindow.x + (hostWindow.width - width) / 2);
        separateDialogY = Math.round(hostWindow.y + (hostWindow.height - height) / 2);
    }

    function updateOverlayInteractionActive() {
        Chiaki.window.setOverlayInteractionActive(
            menuController.open ||
            menuController.closing ||
            sessionStopDialogActive ||
            separateSessionStopWindow.visible ||
            sessionPinDialogActive ||
            separateSessionPinWindow.visible
        );
    }

    StackView.onActivating: {
        Chiaki.window.keepVideo = true;
        sessionError = false;
        errorTitleLabel.text = "";
        errorTextLabel.text = "";
        sessionLoading = !(Chiaki.window.loadingTransitionComplete || (Chiaki.settings.audioVideoDisabled & 0x02));
    }
    StackView.onDeactivated: Chiaki.window.keepVideo = false

    Component.onCompleted: {
        updateSeparateMenuGeometry();
        updateOverlayInteractionActive();
        Chiaki.window.setStatsOverlayActive(streamStatsVisible);
    }
    onStreamStatsVisibleChanged: {
        if (Chiaki.window)
            Chiaki.window.setStatsOverlayActive(streamStatsVisible);
    }
    onWidthChanged: updateSeparateMenuGeometry()
    onHeightChanged: updateSeparateMenuGeometry()
    onUseSeparateMenuWindowChanged: updateSeparateMenuGeometry()

    Connections {
        target: view.hostWindow
        function onXChanged() { view.updateSeparateMenuGeometry() }
        function onYChanged() { view.updateSeparateMenuGeometry() }
        function onWidthChanged() { view.updateSeparateMenuGeometry() }
        function onHeightChanged() { view.updateSeparateMenuGeometry() }
        function onVisibilityChanged() { view.updateSeparateMenuGeometry() }
    }

    QtObject {
        id: menuController
        property bool closing: false
        property bool open: false

        property real lastToggleTime: 0
        function toggle() {
            var now = Date.now();
            if (now - lastToggleTime < 200)
                return;
            lastToggleTime = now;
            if (open)
                close();
            else {
                if (useSeparateMenuWindow) {
                    view.updateSeparateMenuGeometry();
                    view.grabInput(null);
                }
                open = true;
            }
            view.updateOverlayInteractionActive();
        }

        function close() {
            if (!open || closing)
                return;
            closing = true;
            open = false;
            view.releaseInput();
            view.updateOverlayInteractionActive();
        }
    }

    Rectangle {
        id: loadingView
        anchors.fill: parent
        color: C.Theme.canvas
        opacity: sessionError || sessionLoading || (Chiaki.settings.audioVideoDisabled & 0x02) ? 1.0 : 0.0
        visible: opacity

        Behavior on opacity { NumberAnimation { duration: 250 } }

        ColumnLayout {
            anchors.centerIn: parent
            width: Math.min(parent.width - 2 * C.Theme.space6, 720)
            spacing: C.Theme.space3

            // Connecting / starting the stream
            BusyIndicator {
                id: spinner
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 56
                Layout.preferredHeight: 56
                Layout.bottomMargin: C.Theme.space3
                visible: sessionLoading
                running: sessionLoading
            }

            Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: Chiaki.session && Chiaki.session.connected ? qsTr("Starting stream") : qsTr("Connecting")
                font.pixelSize: C.Theme.fontTitle
                font.weight: Font.Medium
                color: C.Theme.text
                visible: sessionLoading
            }

            Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                lineHeight: 1.3
                font.pixelSize: C.Theme.fontSmall
                color: C.Theme.textSecondary
                text: {
                    if(Chiaki.settings.dpadTouchEnabled)
                    {
                        if(Chiaki.settings.audioVideoDisabled == 0x01)
                            qsTr("Audio Disabled in settings\n") + qsTr("Press %1 to open stream menu").arg(Chiaki.controllers.length ? Chiaki.settings.stringForStreamMenuShortcut() : "Ctrl+O") + "\n" + qsTr("Press %1 to toggle between regular dpad and dpad touch").arg(Chiaki.settings.stringForDpadShortcut())
                        else
                            qsTr("Press %1 to open stream menu").arg(Chiaki.controllers.length ? Chiaki.settings.stringForStreamMenuShortcut() : "Ctrl+O") + "\n" + qsTr("Press %1 to toggle between regular dpad and dpad touch").arg(Chiaki.settings.stringForDpadShortcut())
                    }
                    else
                    {
                        if(Chiaki.settings.audioVideoDisabled == 0x01)
                            qsTr("Audio Disabled in settings\n") + qsTr("Press %1 to open stream menu").arg(Chiaki.controllers.length ? Chiaki.settings.stringForStreamMenuShortcut() : "Ctrl+O")
                        else
                            qsTr("Press %1 to open stream menu").arg(Chiaki.controllers.length ? Chiaki.settings.stringForStreamMenuShortcut() : "Ctrl+O")
                    }
                }
                visible: sessionLoading
            }

            // Video (or audio and video) turned off in settings
            C.Icon {
                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: C.Theme.space2
                name: "monitor"
                size: 40
                strokeWidth: 1.5
                color: C.Theme.textTertiary
                visible: audioVideoDisabledTitleLabel.visible
            }

            Label {
                id: audioVideoDisabledTitleLabel
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: (Chiaki.settings.audioVideoDisabled & 0x01) ? qsTr("Audio and video are off") : qsTr("Video is off")
                font.pixelSize: C.Theme.fontHeading
                font.weight: Font.Medium
                color: C.Theme.text
                visible: !sessionLoading && !sessionError && (Chiaki.settings.audioVideoDisabled & 0x02)
            }

            Label {
                id: audioVideoDisabledTextLabel
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                lineHeight: 1.3
                font.pixelSize: C.Theme.fontBody
                color: C.Theme.textSecondary
                text: (Chiaki.settings.audioVideoDisabled & 0x01) ? qsTr("You turned off audio and video in settings. To turn them back on, set Audio/Video to Audio and Video Enabled in Settings › General.") : qsTr("You turned off video in settings. To turn it back on, set Audio/Video to Audio and Video Enabled in Settings › General.")
                visible: !sessionLoading && !sessionError && (Chiaki.settings.audioVideoDisabled & 0x02)
            }

            // Session error
            C.Icon {
                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: C.Theme.space2
                name: "alert"
                size: 40
                strokeWidth: 1.5
                color: C.Theme.danger
                visible: errorTitleLabel.visible
            }

            Label {
                id: errorTitleLabel
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                font.pixelSize: C.Theme.fontHeading
                font.weight: Font.Medium
                color: C.Theme.text
                visible: text
                onVisibleChanged: if (visible) view.grabInput(errorTitleLabel)
                Keys.onReturnPressed: root.showMainView()
                Keys.onEscapePressed: root.showMainView()
            }

            Label {
                id: errorTextLabel
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                lineHeight: 1.3
                font.pixelSize: C.Theme.fontBody
                color: C.Theme.textSecondary
                visible: text
            }
        }
    }

    OverlayPanel {
        anchors.fill: cantDisplayMessage
        anchors.margins: -C.Theme.space6
        opacity: cantDisplayMessage.opacity
        visible: cantDisplayMessage.visible
    }

    ColumnLayout {
        id: cantDisplayMessage
        anchors.centerIn: parent
        width: Math.min(parent.width - 2 * C.Theme.space6, 560)
        opacity: Chiaki.window.hasVideo && Chiaki.session && Chiaki.session.cantDisplay ? 1.0 : 0.0
        visible: opacity
        spacing: C.Theme.space4

        Behavior on opacity { NumberAnimation { duration: 250 } }

        onVisibleChanged: {
            if (visible) {
                menuController.close();
                view.grabInput(goToHomeButton);
            } else {
                view.releaseInput();
            }
        }

        C.Icon {
            Layout.alignment: Qt.AlignHCenter
            name: "monitor"
            size: 32
            strokeWidth: 1.5
            color: C.Theme.textSecondary
        }

        Label {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            font.pixelSize: C.Theme.fontBody
            color: C.Theme.text
            text: qsTr("The screen contains content that can't be displayed using Remote Play.")
        }

        DialogButton {
            id: goToHomeButton
            Layout.alignment: Qt.AlignCenter
            Layout.topMargin: C.Theme.space2
            text: qsTr("Go to Home Screen")
            onClicked: Chiaki.sessionGoHome()
            Keys.onReturnPressed: clicked()
            Keys.onEscapePressed: clicked()
        }
    }

    RoundButton {
        anchors {
            right: parent.right
            top: parent.top
            margins: C.Theme.space6
        }
        leftPadding: C.Theme.space4
        rightPadding: C.Theme.space4
        topPadding: C.Theme.space2
        bottomPadding: C.Theme.space2
        checked: true
        opacity: networkIndicatorTimer.running ? 1.0 : 0.0
        visible: opacity

        contentItem: RowLayout {
            spacing: C.Theme.space2
            C.Icon {
                Layout.alignment: Qt.AlignVCenter
                name: "wifi-off"
                size: 20
                color: C.Theme.warning
            }
            Label {
                Layout.alignment: Qt.AlignVCenter
                text: qsTr("Unstable connection")
                font.pixelSize: C.Theme.fontSmall
                font.weight: Font.Medium
                color: C.Theme.text
            }
        }

        background: Rectangle {
            implicitHeight: 40
            radius: height / 2
            color: view.tint(C.Theme.surface, 0.9)
            border.width: 1
            border.color: C.Theme.border
        }

        Behavior on opacity { NumberAnimation { duration: 400 } }

        Timer {
            id: networkIndicatorTimer
            running: Chiaki.session?.averagePacketLoss > (Chiaki.settings.wifiDroppedNotif * 0.01)
            interval: 400
        }
    }

    Component {
        id: streamStatsContent
        Item {
            id: streamStatsContentRoot
            anchors.fill: parent

            Rectangle {
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                    rightMargin: C.Theme.space4
                }
                width: statsGrid.implicitWidth + 2 * C.Theme.space4
                height: statsGrid.implicitHeight + 2 * C.Theme.space3
                radius: C.Theme.radiusLarge
                color: view.tint(C.Theme.surface, 0.88)
                border.width: 1
                border.color: C.Theme.border
                opacity: Chiaki.session ? 1 : 0
                visible: opacity > 0

                Behavior on opacity { NumberAnimation { duration: 250 } }

                GridLayout {
                    id: statsGrid
                    anchors.centerIn: parent
                    columns: 2
                    columnSpacing: C.Theme.space5
                    rowSpacing: C.Theme.space1

                    Label {
                        text: qsTr("Bitrate")
                        font.pixelSize: C.Theme.fontCaption
                        color: C.Theme.textSecondary
                        visible: Chiaki.session ? true : false
                    }
                    Label {
                        Layout.alignment: Qt.AlignRight
                        horizontalAlignment: Text.AlignRight
                        text: visible ? qsTr("%1 Mbps").arg(Chiaki.session.measuredBitrate.toFixed(1)) : ""
                        font.pixelSize: C.Theme.fontSmall
                        font.weight: Font.Medium
                        font.features: { "tnum": 1 }
                        color: C.Theme.text
                        visible: Chiaki.session ? true : false
                    }

                    Label {
                        text: qsTr("Queue depth (avg)")
                        font.pixelSize: C.Theme.fontCaption
                        color: C.Theme.textSecondary
                        visible: Chiaki.session ? true : false
                    }
                    Label {
                        Layout.alignment: Qt.AlignRight
                        horizontalAlignment: Text.AlignRight
                        text: visible ? Chiaki.window.queueDepthAverage.toFixed(1) : ""
                        font.pixelSize: C.Theme.fontSmall
                        font.weight: Font.Medium
                        font.features: { "tnum": 1 }
                        color: C.Theme.text
                        visible: Chiaki.session ? true : false
                    }

                    Label {
                        text: qsTr("Pending frame age")
                        font.pixelSize: C.Theme.fontCaption
                        color: C.Theme.textSecondary
                        visible: Chiaki.session ? true : false
                    }
                    Label {
                        Layout.alignment: Qt.AlignRight
                        horizontalAlignment: Text.AlignRight
                        text: visible ? qsTr("%1 ms").arg((Chiaki.window.pendingFrameAge * 1000.0).toFixed(0)) : ""
                        font.pixelSize: C.Theme.fontSmall
                        font.weight: Font.Medium
                        font.features: { "tnum": 1 }
                        color: C.Theme.text
                        visible: Chiaki.session ? true : false
                    }

                    Label {
                        id: statsPacketLossLabel
                        text: qsTr("Packet loss")
                        font.pixelSize: C.Theme.fontCaption
                        color: C.Theme.textSecondary
                        visible: Chiaki.session ? true : false
                    }
                    Label {
                        Layout.alignment: Qt.AlignRight
                        horizontalAlignment: Text.AlignRight
                        text: visible ? "%1%".arg((((Chiaki.session && isFinite(Chiaki.session.averagePacketLoss)) ? Chiaki.session.averagePacketLoss : 0) * 100).toFixed(1)) : ""
                        font.pixelSize: C.Theme.fontSmall
                        font.weight: Font.Medium
                        font.features: { "tnum": 1 }
                        color: view.packetLossHigh ? C.Theme.warning : C.Theme.text
                        visible: Chiaki.session ? true : false
                    }

                    Label {
                        text: qsTr("Dropped frames")
                        font.pixelSize: C.Theme.fontCaption
                        color: C.Theme.textSecondary
                        visible: Chiaki.session ? true : false
                    }
                    Label {
                        id: statsDroppedFramesLabel
                        Layout.alignment: Qt.AlignRight
                        horizontalAlignment: Text.AlignRight
                        text: visible ? Chiaki.window.droppedFrames : ""
                        font.pixelSize: C.Theme.fontSmall
                        font.weight: Font.Medium
                        font.features: { "tnum": 1 }
                        color: C.Theme.text
                        visible: Chiaki.session ? true : false
                    }

                    Label {
                        text: qsTr("Lost frames")
                        font.pixelSize: C.Theme.fontCaption
                        color: C.Theme.textSecondary
                        visible: Chiaki.session ? true : false
                    }
                    Label {
                        Layout.alignment: Qt.AlignRight
                        horizontalAlignment: Text.AlignRight
                        text: visible ? ((Chiaki.session && isFinite(Chiaki.session.framesLost)) ? Chiaki.session.framesLost : 0) : ""
                        font.pixelSize: C.Theme.fontSmall
                        font.weight: Font.Medium
                        font.features: { "tnum": 1 }
                        color: C.Theme.text
                        visible: Chiaki.session ? true : false
                    }
                }
            }
        }
    }

    Component {
        id: menuContentComponent

        Item {
            property Item initialFocusItem: closeButton
            anchors.fill: parent

            // Soft scrim so the panel reads on bright scenes
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0.0; color: view.tint(C.Theme.canvas, 0.0) }
                    GradientStop { position: 1.0; color: view.tint(C.Theme.canvas, 0.6) }
                }
            }

            OverlayPanel {
                anchors {
                    fill: parent
                    leftMargin: C.Theme.space3
                    rightMargin: C.Theme.space3
                    bottomMargin: C.Theme.space3
                    topMargin: C.Theme.space4
                }

                ColumnLayout {
                    anchors {
                        fill: parent
                        leftMargin: C.Theme.space3
                        rightMargin: C.Theme.space4
                        topMargin: C.Theme.space3
                        bottomMargin: C.Theme.space3
                    }
                    spacing: C.Theme.space2

                    // Connection status and live numbers
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.leftMargin: C.Theme.space2
                        spacing: C.Theme.space2

                        Rectangle {
                            Layout.alignment: Qt.AlignVCenter
                            implicitWidth: 8
                            implicitHeight: 8
                            radius: 4
                            color: Chiaki.session && Chiaki.session.connected ? C.Theme.success : C.Theme.warning
                            visible: Chiaki.session ? true : false
                        }

                        Label {
                            id: consoleNameLabel
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            font.pixelSize: C.Theme.fontSmall
                            color: C.Theme.textSecondary
                            text: {
                                if (!Chiaki.session)
                                    return "";
                                if (Chiaki.session.connected)
                                    return qsTr("Connected to <b>%1</b>").arg(Chiaki.settings.streamerMode ? "hidden" : Chiaki.session.host);
                                return qsTr("Connecting to <b>%1</b>").arg(Chiaki.settings.streamerMode ? "hidden" : Chiaki.session.host);
                            }
                        }

                        RowLayout {
                            Layout.alignment: Qt.AlignVCenter
                            spacing: C.Theme.space1
                            visible: Chiaki.session ? true : false

                            Label {
                                text: visible && Chiaki.session ? Chiaki.session.measuredBitrate.toFixed(1) : ""
                                font.pixelSize: C.Theme.fontSmall
                                font.weight: Font.DemiBold
                                font.features: { "tnum": 1 }
                                color: C.Theme.text
                            }
                            Label {
                                text: "Mbps"
                                font.pixelSize: C.Theme.fontCaption
                                color: C.Theme.textTertiary
                            }
                        }

                        RowLayout {
                            Layout.alignment: Qt.AlignVCenter
                            Layout.leftMargin: C.Theme.space3
                            spacing: C.Theme.space1
                            opacity: Chiaki.session ? 1.0 : 0.0
                            visible: opacity

                            Behavior on opacity { NumberAnimation { duration: 250 } }

                            Label {
                                text: visible ? "%1%".arg((((Chiaki.session && isFinite(Chiaki.session.averagePacketLoss)) ? Chiaki.session.averagePacketLoss : 0) * 100).toFixed(1)) : ""
                                font.pixelSize: C.Theme.fontSmall
                                font.weight: Font.DemiBold
                                font.features: { "tnum": 1 }
                                        color: view.packetLossHigh ? C.Theme.warning : C.Theme.text
                            }
                            Label {
                                text: qsTr("packet loss")
                                font.pixelSize: C.Theme.fontCaption
                                color: C.Theme.textTertiary
                            }
                        }

                        RowLayout {
                            Layout.alignment: Qt.AlignVCenter
                            Layout.leftMargin: C.Theme.space3
                            spacing: C.Theme.space1
                            opacity: Chiaki.window.droppedFrames ? 1.0 : 0.0
                            visible: opacity

                            Behavior on opacity { NumberAnimation { duration: 250 } }

                            Label {
                                id: droppedFramesLabel
                                text: visible ? Chiaki.window.droppedFrames : ""
                                font.pixelSize: C.Theme.fontSmall
                                font.weight: Font.DemiBold
                                font.features: { "tnum": 1 }
                                color: C.Theme.text
                            }
                            Label {
                                text: qsTr("dropped frames")
                                font.pixelSize: C.Theme.fontCaption
                                color: C.Theme.textTertiary
                            }
                        }
                    }

                    // Controls, in the same left-to-right (focus) order as before
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: C.Theme.space1

                        MenuButton {
                            id: closeButton
                            iconName: "x"
                            Accessible.name: qsTr("Close stream")
                            down: activeFocus
                            onClicked: {
                                if (Chiaki.session)
                                    Chiaki.window.close();
                                else
                                    root.showMainView();
                            }
                            KeyNavigation.right: volumeSlider
                            Keys.onReturnPressed: clicked()
                            Keys.onEscapePressed: menuController.close()
                        }

                        MenuDivider { }

                        RowLayout {
                            Layout.alignment: Qt.AlignVCenter
                            spacing: C.Theme.space1

                            Slider {
                                id: volumeSlider
                                orientation: Qt.Vertical
                                from: 0
                                to: 128
                                Layout.preferredHeight: 96
                                padding: 10
                                stepSize: 1
                                value: Chiaki.settings.audioVolume
                                onMoved: Chiaki.settings.audioVolume = value
                                KeyNavigation.left: closeButton
                                KeyNavigation.right: muteButton
                                Keys.onEscapePressed: menuController.close()
                                FocusRing { visible: volumeSlider.activeFocus }
                            }

                            SliderReadout {
                                Layout.minimumWidth: 52
                                value: ((volumeSlider.value / 128.0) * 100).toFixed(0) + "%"
                                caption: qsTr("Volume")
                            }
                        }

                        MenuDivider { }

                        MenuButton {
                            id: muteButton
                            text: qsTr("Mic")
                            iconName: checked ? "mic" : "mic-off"
                            checkable: true
                            enabled: Chiaki.session && Chiaki.session.connected
                            checked: Chiaki.session && !Chiaki.session.muted
                            onToggled: Chiaki.session.muted = !Chiaki.session.muted
                            KeyNavigation.left: volumeSlider
                            KeyNavigation.right: zoomButton
                            Keys.onReturnPressed: toggled()
                            Keys.onEscapePressed: menuController.close()
                        }

                        MenuDivider { }

                        MenuButton {
                            id: zoomButton
                            text: qsTr("Zoom")
                            checkable: true
                            checked: Chiaki.window.videoMode == ChiakiWindow.VideoMode.Zoom
                            onToggled: Chiaki.window.videoMode = Chiaki.window.videoMode == ChiakiWindow.VideoMode.Zoom ? ChiakiWindow.VideoMode.Normal : ChiakiWindow.VideoMode.Zoom
                            KeyNavigation.left: muteButton
                            KeyNavigation.right: {
                                if(Chiaki.window.videoMode == ChiakiWindow.VideoMode.Zoom)
                                    zoomFactor
                                else
                                    stretchButton
                            }
                            Keys.onReturnPressed: toggled()
                            Keys.onEscapePressed: menuController.close()
                        }

                        RowLayout {
                            Layout.alignment: Qt.AlignVCenter
                            spacing: C.Theme.space1
                            visible: Chiaki.window.videoMode == ChiakiWindow.VideoMode.Zoom

                            Slider {
                                id: zoomFactor
                                orientation: Qt.Vertical
                                from: -1
                                to: 4
                                Layout.preferredHeight: 96
                                stepSize: 0.01
                                visible: Chiaki.window.videoMode == ChiakiWindow.VideoMode.Zoom
                                value: Chiaki.window.ZoomFactor
                                onMoved: {
                                    Chiaki.window.ZoomFactor = value
                                    Chiaki.settings.sZoomFactor = value
                                }
                                FocusRing { visible: zoomFactor.activeFocus }
                            }

                            SliderReadout {
                                Layout.minimumWidth: 52
                                value: {
                                    if(zoomFactor.value === -1)
                                        qsTr("No Black Bars")
                                    else if(zoomFactor.value >= 0)
                                        qsTr((zoomFactor.value + 1).toFixed(2)) + qsTr(" x")
                                    else
                                        qsTr(zoomFactor.value.toFixed(2)) + qsTr(" x")
                                }
                                caption: qsTr("Zoom")
                            }
                        }

                        MenuButton {
                            id: stretchButton
                            text: qsTr("Stretch")
                            checkable: true
                            checked: Chiaki.window.videoMode == ChiakiWindow.VideoMode.Stretch
                            onToggled: Chiaki.window.videoMode = Chiaki.window.videoMode == ChiakiWindow.VideoMode.Stretch ? ChiakiWindow.VideoMode.Normal : ChiakiWindow.VideoMode.Stretch
                            KeyNavigation.left: {
                                if(Chiaki.window.videoMode == ChiakiWindow.VideoMode.Zoom)
                                    zoomFactor
                                else
                                    zoomButton
                            }
                            KeyNavigation.right: defaultButton
                            Keys.onReturnPressed: toggled()
                            Keys.onEscapePressed: menuController.close()
                        }

                        MenuDivider { }

                        MenuButton {
                            id: defaultButton
                            text: qsTr("Default")
                            checkable: true
                            checked: Chiaki.window.videoPreset == ChiakiWindow.VideoPreset.Default
                            onToggled: {
                                Chiaki.window.videoPreset = ChiakiWindow.VideoPreset.Default
                                Chiaki.settings.videoPreset = ChiakiWindow.VideoPreset.Default
                            }
                            KeyNavigation.left: stretchButton
                            KeyNavigation.right: highQualityButton
                            Keys.onReturnPressed: toggled()
                            Keys.onEscapePressed: menuController.close()
                        }

                        MenuButton {
                            id: highQualityButton
                            text: qsTr("High Quality")
                            checkable: true
                            checked: Chiaki.window.videoPreset == ChiakiWindow.VideoPreset.HighQuality
                            onToggled: {
                                Chiaki.window.videoPreset = ChiakiWindow.VideoPreset.HighQuality
                                Chiaki.settings.videoPreset = ChiakiWindow.VideoPreset.HighQuality
                            }
                            KeyNavigation.left: defaultButton
                            KeyNavigation.right: highQualitySpatialButton
                            Keys.onReturnPressed: toggled()
                            Keys.onEscapePressed: menuController.close()
                        }

                        MenuButton {
                            id: highQualitySpatialButton
                            text: qsTr("HQ + Spatial")
                            checkable: true
                            checked: Chiaki.window.videoPreset == ChiakiWindow.VideoPreset.HighQualitySpatial
                            onToggled: {
                                Chiaki.window.videoPreset = ChiakiWindow.VideoPreset.HighQualitySpatial
                                Chiaki.settings.videoPreset = ChiakiWindow.VideoPreset.HighQualitySpatial
                            }
                            KeyNavigation.left: highQualityButton
                            KeyNavigation.right: highQualityAdvancedSpatialButton
                            Keys.onReturnPressed: toggled()
                            Keys.onEscapePressed: menuController.close()
                        }

                        MenuButton {
                            id: highQualityAdvancedSpatialButton
                            text: qsTr("HQ + Adv Spatial")
                            checkable: true
                            checked: Chiaki.window.videoPreset == ChiakiWindow.VideoPreset.HighQualityAdvancedSpatial
                            onToggled: {
                                Chiaki.window.videoPreset = ChiakiWindow.VideoPreset.HighQualityAdvancedSpatial
                                Chiaki.settings.videoPreset = ChiakiWindow.VideoPreset.HighQualityAdvancedSpatial
                            }
                            KeyNavigation.left: highQualitySpatialButton
                            KeyNavigation.right: customButton
                            Keys.onReturnPressed: toggled()
                            Keys.onEscapePressed: menuController.close()
                        }

                        MenuButton {
                            id: customButton
                            text: qsTr("Custom")
                            checkable: true
                            checked: Chiaki.window.videoPreset == ChiakiWindow.VideoPreset.Custom
                            onToggled: {
                                Chiaki.window.videoPreset = ChiakiWindow.VideoPreset.Custom
                                Chiaki.settings.videoPreset = ChiakiWindow.VideoPreset.Custom
                            }
                            KeyNavigation.left: highQualityAdvancedSpatialButton
                            KeyNavigation.right: displaySettingsButton
                            Keys.onReturnPressed: toggled()
                            Keys.onEscapePressed: menuController.close()
                        }

                        MenuDivider { }

                        MenuButton {
                            id: displaySettingsButton
                            text: qsTr("Display")
                            iconName: "settings"
                            checkable: false
                            onClicked: root.openDisplaySettings()
                            KeyNavigation.left: customButton
                            KeyNavigation.right: {
                                if(Chiaki.window.videoPreset == ChiakiWindow.VideoPreset.Custom)
                                    placeboSettingsButton;
                                else
                                    displaySettingsButton;
                            }
                            Keys.onReturnPressed: {
                                menuController.close();
                                clicked();
                            }
                            Keys.onEscapePressed: menuController.close()
                        }

                        MenuButton {
                            id: placeboSettingsButton
                            text: qsTr("Placebo")
                            iconName: "settings"
                            checkable: false
                            onClicked: root.openPlaceboSettings()
                            KeyNavigation.left: displaySettingsButton
                            visible: Chiaki.window.videoPreset == ChiakiWindow.VideoPreset.Custom
                            Keys.onReturnPressed: {
                                menuController.close();
                                clicked();
                            }
                            Keys.onEscapePressed: menuController.close()
                        }

                        Item { Layout.fillWidth: true }
                    }
                }
            }
        }
    }

    Item {
        id: menuView
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        height: streamMenuHeight
        y: menuController.open ? parent.height - height : parent.height
        visible: !useSeparateMenuWindow && (menuController.open || menuController.closing)
        enabled: !useSeparateMenuWindow && menuController.open
        onVisibleChanged: {
            if (visible)
                view.grabInput(inlineMenuContent.item ? inlineMenuContent.item.initialFocusItem : null);
        }

        Behavior on y {
            NumberAnimation {
                id: inlineMenuAnimation
                duration: 250
                onRunningChanged: {
                    if (!running && !menuController.open) {
                        menuController.closing = false;
                        view.updateOverlayInteractionActive();
                    }
                }
            }
        }

        Loader {
            id: inlineMenuContent
            anchors.fill: parent
            active: !useSeparateMenuWindow
            sourceComponent: menuContentComponent
        }
    }

    StreamMenuWindow {
        id: separateMenuWindow
        transientParent: view.hostWindow
        x: separateMenuX
        y: menuController.open ? separateMenuY : separateMenuY + streamMenuHeight
        width: separateMenuWidth > 0 ? separateMenuWidth : view.width
        height: streamMenuHeight
        open: useSeparateMenuWindow && menuController.open
        closing: useSeparateMenuWindow && menuController.closing
        onCloseRequested: menuController.close()
        onDisplaySettingsRequested: {
            menuController.close();
            root.openDisplaySettings();
        }
        onPlaceboSettingsRequested: {
            menuController.close();
            root.openPlaceboSettings();
        }
        onMainViewRequested: root.showMainView()
        onCloseAnimationFinished: {
            if (view.hostWindow)
                view.hostWindow.requestActivate();
            menuController.closing = false;
            view.updateOverlayInteractionActive();
        }
    }

    Popup {
        id: sessionStopDialog
        property int closeAction: 0
        parent: Overlay.overlay
        x: Math.round((root.width - width) / 2)
        y: Math.round((root.height - height) / 2)
        modal: true
        padding: C.Theme.space6
        background: Rectangle {
            radius: C.Theme.radiusLarge
            color: C.Theme.surface
            border.width: 1
            border.color: C.Theme.borderStrong
        }
        Overlay.modal: Rectangle { color: view.tint(C.Theme.canvas, 0.7) }
        onAboutToShow: {
            closeAction = 0;
            sessionStopDialogActive = true;
            view.updateOverlayInteractionActive();
        }
        onClosed: {
            view.releaseInput();
            sessionStopDialogActive = false;
            view.updateOverlayInteractionActive();
            if (closeAction)
                Chiaki.stopSession(closeAction == 1);
        }

        ColumnLayout {
            spacing: 0

            Label {
                Layout.alignment: Qt.AlignCenter
                text: qsTr("Disconnect session")
                font.pixelSize: C.Theme.fontHeading
                font.weight: Font.Medium
                color: C.Theme.text
            }

            Label {
                Layout.topMargin: C.Theme.space2
                Layout.alignment: Qt.AlignCenter
                text: qsTr("Should the console go to sleep after you disconnect?")
                font.pixelSize: C.Theme.fontBody
                color: C.Theme.textSecondary
            }

            RowLayout {
                Layout.topMargin: C.Theme.space5
                Layout.alignment: Qt.AlignCenter
                spacing: C.Theme.space3

                DialogButton {
                    id: sleepButton
                    Layout.preferredWidth: 200
                    text: qsTr("Sleep")
                    KeyNavigation.right: noButton
                    Keys.onReturnPressed: clicked()
                    Keys.onEscapePressed: sessionStopDialog.close()
                    onVisibleChanged: if (visible) view.grabInput(sleepButton)
                    onClicked: {
                        sessionStopDialog.closeAction = 1;
                        sessionStopDialog.close();
                    }
                }

                DialogButton {
                    id: noButton
                    Layout.preferredWidth: 200
                    text: qsTr("Leave on")
                    KeyNavigation.left: sleepButton
                    Keys.onReturnPressed: clicked()
                    Keys.onEscapePressed: sessionStopDialog.close()
                    onClicked: {
                        sessionStopDialog.closeAction = 2;
                        sessionStopDialog.close();
                    }
                }
            }
        }
    }

    Window {
        id: separateSessionStopWindow
        property int closeAction: 0
        readonly property int dialogWidth: 700
        readonly property int dialogHeight: 260
        visible: false
        flags: Qt.Dialog | Qt.FramelessWindowHint
        color: "transparent"
        transientParent: view.hostWindow
        modality: Qt.ApplicationModal
        x: separateDialogX
        y: separateDialogY
        width: dialogWidth
        height: dialogHeight

        onVisibleChanged: {
            if (visible) {
                closeAction = 0;
                view.updateSeparateDialogGeometry(width, height);
                requestActivate();
                view.grabInput(separateSleepButton);
            } else {
                view.releaseInput();
                if (closeAction)
                    Chiaki.stopSession(closeAction === 1);
            }
            view.updateOverlayInteractionActive();
        }

        Rectangle {
            anchors.fill: parent
            radius: C.Theme.radiusLarge
            color: C.Theme.surface
            border.color: C.Theme.borderStrong
            border.width: 1
        }

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 0

            Label {
                Layout.alignment: Qt.AlignCenter
                text: qsTr("Disconnect session")
                font.pixelSize: C.Theme.fontHeading
                font.weight: Font.Medium
                color: C.Theme.text
            }

            Label {
                Layout.topMargin: C.Theme.space2
                Layout.alignment: Qt.AlignCenter
                text: qsTr("Should the console go to sleep after you disconnect?")
                font.pixelSize: C.Theme.fontBody
                color: C.Theme.textSecondary
            }

            RowLayout {
                Layout.topMargin: C.Theme.space5
                Layout.alignment: Qt.AlignCenter
                spacing: C.Theme.space3

                DialogButton {
                    id: separateSleepButton
                    Layout.preferredWidth: 200
                    text: qsTr("Sleep")
                    KeyNavigation.right: separateNoButton
                    Keys.onReturnPressed: clicked()
                    Keys.onEscapePressed: separateSessionStopWindow.visible = false
                    onClicked: {
                        separateSessionStopWindow.closeAction = 1;
                        separateSessionStopWindow.visible = false;
                    }
                }

                DialogButton {
                    id: separateNoButton
                    Layout.preferredWidth: 200
                    text: qsTr("Leave on")
                    KeyNavigation.left: separateSleepButton
                    Keys.onReturnPressed: clicked()
                    Keys.onEscapePressed: separateSessionStopWindow.visible = false
                    onClicked: {
                        separateSessionStopWindow.closeAction = 2;
                        separateSessionStopWindow.visible = false;
                    }
                }
            }
        }
    }

    Dialog {
        id: sessionPinDialog
        parent: Overlay.overlay
        x: Math.round((root.width - width) / 2)
        y: Math.round((root.height - height) / 2)
        title: qsTr("Console login PIN")
        modal: true
        closePolicy: Popup.NoAutoClose
        standardButtons: Dialog.Ok | Dialog.Cancel
        onAboutToShow: {
            standardButton(Dialog.Ok).enabled = Qt.binding(function() {
                return pinField.acceptableInput;
            });
            view.grabInput(pinField);
            sessionPinDialogActive = true;
            view.updateOverlayInteractionActive();
        }
        onClosed: {
            view.releaseInput();
            sessionPinDialogActive = false;
            view.updateOverlayInteractionActive();
        }
        onAccepted: Chiaki.enterPin(pinField.text)
        onRejected: Chiaki.stopSession(false)
        Material.roundedScale: Material.MediumScale
        Material.background: C.Theme.surface
        leftPadding: C.Theme.space5
        rightPadding: C.Theme.space5
        topPadding: C.Theme.space3
        background: Rectangle {
            radius: C.Theme.radiusLarge
            color: C.Theme.surface
            border.width: 1
            border.color: C.Theme.borderStrong
        }
        header: Label {
            text: sessionPinDialog.title
            leftPadding: C.Theme.space5
            rightPadding: C.Theme.space5
            topPadding: C.Theme.space5
            font.pixelSize: C.Theme.fontTitle
            font.weight: Font.Medium
            color: C.Theme.text
        }
        Overlay.modal: Rectangle { color: view.tint(C.Theme.canvas, 0.7) }
        // The style's button box paints its own square-cornered fill; let the dialog card show through.
        Component.onCompleted: if (footer && footer.background) footer.background.visible = false

        TextField {
            id: pinField
            echoMode: Chiaki.settings.streamerMode ? TextInput.Password : TextInput.Normal
            implicitWidth: 280
            topPadding: 0
            bottomPadding: 0
            leftPadding: C.Theme.space4
            rightPadding: C.Theme.space4
            verticalAlignment: TextInput.AlignVCenter
            font.pixelSize: C.Theme.fontTitle
            font.letterSpacing: 4
            font.features: { "tnum": 1 }
            color: C.Theme.text
            selectionColor: C.Theme.accent
            selectedTextColor: C.Theme.textOnAccent
            background: Rectangle {
                implicitHeight: C.Theme.controlHeight
                radius: C.Theme.radius
                color: C.Theme.canvas
                border.width: pinField.activeFocus ? 2 : 1
                border.color: pinField.activeFocus ? C.Theme.accent : C.Theme.border
            }
            validator: RegularExpressionValidator { regularExpression: /[0-9]{4}/ }
            Keys.onReturnPressed: {
                if(sessionPinDialog.standardButton(Dialog.Ok).enabled)
                    sessionPinDialog.standardButton(Dialog.Ok).clicked()
            }
        }
    }

    Window {
        id: separateSessionPinWindow
        readonly property int dialogWidth: 360
        readonly property int dialogHeight: 220
        visible: false
        flags: Qt.Dialog | Qt.FramelessWindowHint
        color: "transparent"
        transientParent: view.hostWindow
        modality: Qt.ApplicationModal
        x: separateDialogX
        y: separateDialogY
        width: dialogWidth
        height: dialogHeight

        onVisibleChanged: {
            if (visible) {
                separatePinField.text = "";
                view.updateSeparateDialogGeometry(width, height);
                requestActivate();
                view.grabInput(separatePinField);
            } else {
                view.releaseInput();
            }
            view.updateOverlayInteractionActive();
        }

        Rectangle {
            anchors.fill: parent
            radius: C.Theme.radiusLarge
            color: C.Theme.surface
            border.color: C.Theme.borderStrong
            border.width: 1
        }

        ColumnLayout {
            anchors {
                fill: parent
                margins: C.Theme.space5
            }
            spacing: C.Theme.space4

            Label {
                text: qsTr("Console login PIN")
                font.pixelSize: C.Theme.fontTitle
                font.weight: Font.Medium
                color: C.Theme.text
            }

            TextField {
                id: separatePinField
                Layout.fillWidth: true
                echoMode: Chiaki.settings.streamerMode ? TextInput.Password : TextInput.Normal
                topPadding: 0
                bottomPadding: 0
                leftPadding: C.Theme.space4
                rightPadding: C.Theme.space4
                verticalAlignment: TextInput.AlignVCenter
                font.pixelSize: C.Theme.fontTitle
                font.letterSpacing: 4
                font.features: { "tnum": 1 }
                color: C.Theme.text
                selectionColor: C.Theme.accent
                selectedTextColor: C.Theme.textOnAccent
                background: Rectangle {
                    implicitHeight: C.Theme.controlHeight
                    radius: C.Theme.radius
                    color: C.Theme.canvas
                    border.width: separatePinField.activeFocus ? 2 : 1
                    border.color: separatePinField.activeFocus ? C.Theme.accent : C.Theme.border
                }
                validator: RegularExpressionValidator { regularExpression: /[0-9]{4}/ }
                Keys.onReturnPressed: if (acceptableInput) separatePinOkButton.clicked()
                Keys.onEscapePressed: separateSessionPinWindow.visible = false
            }

            RowLayout {
                Layout.alignment: Qt.AlignRight
                spacing: C.Theme.space2

                DialogButton {
                    implicitHeight: C.Theme.controlHeight
                    text: qsTr("Cancel")
                    Keys.onReturnPressed: clicked()
                    onClicked: {
                        separateSessionPinWindow.visible = false;
                        Chiaki.stopSession(false);
                    }
                }

                DialogButton {
                    id: separatePinOkButton
                    implicitHeight: C.Theme.controlHeight
                    text: qsTr("OK")
                    enabled: separatePinField.acceptableInput
                    Keys.onReturnPressed: clicked()
                    onClicked: {
                        const pin = separatePinField.text;
                        separateSessionPinWindow.visible = false;
                        Chiaki.enterPin(pin);
                    }
                }
            }
        }
    }

    Timer {
        id: closeTimer
        interval: 2000
        onTriggered: root.showMainView()
    }

    Connections {
        target: Chiaki

        function onSessionChanged() {
            if (!Chiaki.session) {
                if (errorTitleLabel.text)
                    closeTimer.start();
                else
                    root.showMainView();
            } else {
                sessionError = false;
                errorTitleLabel.text = "";
                errorTextLabel.text = "";
                sessionLoading = !(Chiaki.window.loadingTransitionComplete || (Chiaki.settings.audioVideoDisabled & 0x02));
            }
        }

        function onSessionError(title, text) {
            sessionError = true;
            sessionLoading = false;
            errorTitleLabel.text = title;
            errorTextLabel.text = text;
            closeTimer.start();
        }

        function onSessionPinDialogRequested() {
            if (sessionPinDialog.opened || separateSessionPinWindow.visible)
                return;
            menuController.close();
            if (useSeparateMenuWindow)
                separateSessionPinWindow.visible = true;
            else
                sessionPinDialog.open();
            Chiaki.window.requestOverlayUpdate();
        }

        function onSessionStopDialogRequested() {
            if (sessionStopDialog.opened || separateSessionStopWindow.visible)
                return;
            menuController.close();
            if (useSeparateMenuWindow)
                separateSessionStopWindow.visible = true;
            else
                sessionStopDialog.open();
            Chiaki.window.requestOverlayUpdate();
        }
    }

    Connections {
        target: Chiaki.window

        function onLoadingTransitionCompleteChanged() {
            if (Chiaki.window.loadingTransitionComplete) {
                sessionLoading = false;
                Chiaki.window.noteLoadingTransitionComplete();
                Chiaki.window.requestOverlayUpdate();
            } else if (Chiaki.session) {
                sessionLoading = !(Chiaki.settings.audioVideoDisabled & 0x02);
            }
        }

        function onMenuRequested() {
            if (sessionPinDialog.opened || sessionStopDialog.opened || separateSessionPinWindow.visible || separateSessionStopWindow.visible)
                return;
            menuController.toggle();
            Chiaki.window.requestOverlayUpdate();
        }
    }
    Connections {
        target: Chiaki

        function onSessionChanged() {
            if (!Chiaki.session)
                menuController.close();
        }
    }
    Connections {
        target: Chiaki.session

        function onConnectedChanged() {
            if (Chiaki.settings.audioVideoDisabled & 0x02)
                sessionLoading = false;
        }
    }
}
