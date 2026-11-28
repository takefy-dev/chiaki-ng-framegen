import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Window

import org.streetpea.chiaking

import "controls" as C

Window {
    id: streamMenuWindow

    property bool open: false
    property bool closing: false
    // Same threshold the "Unstable connection" indicator uses (Settings › packet loss notification).
    readonly property bool packetLossHigh: Chiaki.session ? Chiaki.session.averagePacketLoss > (Chiaki.settings.wifiDroppedNotif * 0.01) : false

    signal closeRequested()
    signal displaySettingsRequested()
    signal placeboSettingsRequested()
    signal mainViewRequested()
    signal closeAnimationFinished()

    visible: open || closing
    flags: Qt.Tool | Qt.FramelessWindowHint
    color: "transparent"
    modality: Qt.NonModal

    function focusInitialItem() {
        requestActivate();
        closeButton.forceActiveFocus(Qt.TabFocusReason);
    }

    onVisibleChanged: {
        if (visible)
            focusTimer.restart();
    }

    onActiveChanged: {
        if (active && visible)
            focusTimer.restart();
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

    Shortcut {
        sequence: StandardKey.Cancel
        onActivated: streamMenuWindow.closeRequested()
    }

    Shortcut {
        sequence: "Ctrl+O"
        onActivated: {
            if (streamMenuWindow.open)
                streamMenuWindow.closeRequested();
        }
    }

    Behavior on y {
        NumberAnimation {
            id: menuAnimation
            duration: 250
            onRunningChanged: {
                if (!running && !streamMenuWindow.open)
                    streamMenuWindow.closeAnimationFinished();
            }
        }
    }

    Timer {
        id: focusTimer
        interval: 0
        repeat: false
        onTriggered: {
            if (streamMenuWindow.visible)
                streamMenuWindow.focusInitialItem();
        }
    }

    FocusScope {
        anchors.fill: parent
        focus: true
        Keys.onMenuPressed: streamMenuWindow.closeRequested()
        Keys.onEscapePressed: streamMenuWindow.closeRequested()

        // This is its own top-level window over the video, so it stays opaque (transparency
        // depends on the compositor). A hairline on top separates it from the picture.
        Rectangle {
            anchors.fill: parent
            color: C.Theme.surface

            Rectangle {
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                }
                height: 1
                color: C.Theme.border
            }
        }

        ColumnLayout {
            anchors {
                fill: parent
                leftMargin: C.Theme.space5
                rightMargin: C.Theme.space6
                topMargin: C.Theme.space4
                bottomMargin: C.Theme.space4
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
                                color: streamMenuWindow.packetLossHigh ? C.Theme.warning : C.Theme.text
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
                    activeFocusOnTab: true
                    onClicked: {
                        if (Chiaki.session)
                            Chiaki.window.close();
                        else
                            streamMenuWindow.mainViewRequested();
                    }
                    KeyNavigation.right: volumeSlider
                    Keys.onReturnPressed: clicked()
                    Keys.onEscapePressed: streamMenuWindow.closeRequested()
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
                        Keys.onEscapePressed: streamMenuWindow.closeRequested()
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
                    Keys.onEscapePressed: streamMenuWindow.closeRequested()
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
                    Keys.onEscapePressed: streamMenuWindow.closeRequested()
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
                    Keys.onEscapePressed: streamMenuWindow.closeRequested()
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
                    Keys.onEscapePressed: streamMenuWindow.closeRequested()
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
                    Keys.onEscapePressed: streamMenuWindow.closeRequested()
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
                    Keys.onEscapePressed: streamMenuWindow.closeRequested()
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
                    Keys.onEscapePressed: streamMenuWindow.closeRequested()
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
                    Keys.onEscapePressed: streamMenuWindow.closeRequested()
                }

                MenuDivider { }

                MenuButton {
                    id: displaySettingsButton
                    text: qsTr("Display")
                    iconName: "settings"
                    checkable: false
                    onClicked: streamMenuWindow.displaySettingsRequested()
                    KeyNavigation.left: customButton
                    KeyNavigation.right: {
                        if(Chiaki.window.videoPreset == ChiakiWindow.VideoPreset.Custom)
                            placeboSettingsButton;
                        else
                            displaySettingsButton;
                    }
                    Keys.onReturnPressed: clicked()
                    Keys.onEscapePressed: streamMenuWindow.closeRequested()
                }

                MenuButton {
                    id: placeboSettingsButton
                    text: qsTr("Placebo")
                    iconName: "settings"
                    checkable: false
                    onClicked: streamMenuWindow.placeboSettingsRequested()
                    KeyNavigation.left: displaySettingsButton
                    visible: Chiaki.window.videoPreset == ChiakiWindow.VideoPreset.Custom
                    Keys.onReturnPressed: clicked()
                    Keys.onEscapePressed: streamMenuWindow.closeRequested()
                }

                Item { Layout.fillWidth: true }
            }
        }
    }
}
