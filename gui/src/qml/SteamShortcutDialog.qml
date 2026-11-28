import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import org.streetpea.chiaking

import "controls" as C

DialogView {
    // In-field hint. Material's own placeholder floats onto the border when the field is
    // focused, so the hint is drawn here and simply hides once there is text.
    component FieldHint: Label {
        anchors.fill: parent
        leftPadding: C.Theme.space4
        rightPadding: C.Theme.space4
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        font.pixelSize: C.Theme.fontBody
        color: C.Theme.textTertiary
        visible: parent.length === 0
    }

    id: dialog
    property bool opening: false
    property bool succeeded: false
    property bool fromReminder
    title: qsTr("Steam Shortcut")
    buttonText: qsTr("Add to Steam")
    buttonEnabled: name.text.trim() && !opening
    function close() {
        root.closeDialog();
        if(dialog.fromReminder && Chiaki.settings.remotePlayAsk)
        {
            if(!Chiaki.settings.psnRefreshToken || !Chiaki.settings.psnAuthToken || !Chiaki.settings.psnAuthTokenExpiry || !Chiaki.settings.psnAccountId)
                root.showRemindDialog(qsTr("Remote Play via PSN"), qsTr("Would you like to connect to PSN?\nThis enables:\n- Automatic registration\n- Playing outside of your home network without port forwarding?") + "\n\n" + qsTr("(Note: If you select no now and want to do this later, go to the Config section of the settings.)"), true, () => root.showPSNTokenDialog(false));
            else
                Chiaki.settings.remotePlayAsk = false;
        }
    }
    onAccepted: {
        opening = true;
        logDialog.open();
        Chiaki.createSteamShortcut(name.text.trim(), options.text.trim(), function(msg, ok, done) {
            if(ok)
            {
                succeeded = true;
                Chiaki.settings.addSteamShortcutAsk = false;
            }
            if (!done)
                logArea.text += msg + "\n";
            else
            {
                logArea.text += msg + "\n";
                logDialog.standardButtons = Dialog.Close;
                opening = false;
            }
        }, shortcutGrid.steamBasePath);
    }

    Item {
        C.SettingsPage {
            id: shortcutGrid
            property var steamBasePath: ""
            anchors.fill: parent
            maxWidth: 760

            C.Section {
                title: qsTr("Steam shortcut")
                description: qsTr("Adds chiaki-ng to your Steam library so you can launch it from Steam.")

                C.SettingRow {
                    stacked: true
                    title: qsTr("Name in Steam")

                    C.TextField {
                        id: name
                        Layout.fillWidth: true
                        text: Chiaki.settings.currentProfile ? qsTr("chiaki-ng ") + Chiaki.settings.currentProfile: qsTr("chiaki-ng")
                        firstInFocusChain: true
                        FieldHint { text: "chiaki-ng" }
                    }
                }

                C.SettingRow {
                    stacked: true
                    title: qsTr("Launch options (optional)")
                    description: qsTr("Extra arguments passed to chiaki-ng when Steam starts it.")

                    C.TextField {
                        id: options
                        text: Chiaki.settings.currentProfile ? qsTr("--profile=") + Chiaki.settings.currentProfile : ""
                        Layout.fillWidth: true
                        FieldHint { text: "--profile=deck" }
                    }
                }
            }

            C.Section {
                title: qsTr("Steam location")

                C.SettingRow {
                    title: qsTr("Steam folder (optional)")
                    description: shortcutGrid.steamBasePath ? shortcutGrid.steamBasePath : qsTr("Found automatically. Choose a folder only if Steam is installed somewhere unusual.")

                    C.Button {
                        id: choosePathButton
                        text: shortcutGrid.steamBasePath ? qsTr("Change folder") : qsTr("Choose folder")
                        onClicked: {
                            shortcutGrid.steamBasePath = Chiaki.settings.chooseSteamBasePath();
                        }
                    }
                }
            }
        }

        Item {
            Dialog {
                id: logDialog
                parent: Overlay.overlay
                x: Math.round((root.width - width) / 2)
                y: Math.round((root.height - height) / 2)
                title: qsTr("Adding to Steam")
                modal: true
                closePolicy: Popup.NoAutoClose
                standardButtons: Dialog.Cancel
                Material.roundedScale: Material.MediumScale
                padding: C.Theme.space5
                topPadding: C.Theme.space4
                bottomPadding: C.Theme.space2
                background: Rectangle {
                    color: C.Theme.raised
                    radius: C.Theme.radiusLarge
                    border.width: 1
                    border.color: C.Theme.borderStrong
                }
                Overlay.modal: Rectangle {
                    color: Qt.rgba(C.Theme.canvas.r, C.Theme.canvas.g, C.Theme.canvas.b, 0.72)
                }
                header: Item {
                    implicitHeight: logDialogHeader.implicitHeight + C.Theme.space5
                    RowLayout {
                        id: logDialogHeader
                        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: C.Theme.space5; rightMargin: C.Theme.space5 }
                        spacing: C.Theme.space3
                        Label {
                            Layout.fillWidth: true
                            text: logDialog.title
                            wrapMode: Text.Wrap
                            font.pixelSize: C.Theme.fontTitle
                            font.weight: Font.DemiBold
                            color: C.Theme.text
                        }
                        // Spins until the process reports it is done (Cancel turns into Close).
                        BusyIndicator {
                            implicitWidth: 28
                            implicitHeight: 28
                            padding: 0
                            visible: logDialog.standardButtons == Dialog.Cancel
                            running: visible
                        }
                    }
                }
                footer: DialogButtonBox {
                    alignment: Qt.AlignRight
                    padding: C.Theme.space3
                    background: null
                }
                onOpened: logArea.forceActiveFocus(Qt.TabFocusReason)
                onClosed: if(succeeded) { restartDialog.open(); }

                Flickable {
                    id: logFlick
                    implicitWidth: 600
                    implicitHeight: 400
                    clip: true
                    contentWidth: logArea.contentWidth
                    contentHeight: logArea.contentHeight
                    flickableDirection: Flickable.AutoFlickIfNeeded
                    ScrollBar.vertical: ScrollBar {
                        id: logScrollbar
                        policy: ScrollBar.AlwaysOn
                        visible: logFlick.contentHeight > logFlick.implicitHeight
                    }

                    Label {
                        id: logArea
                        width: logFlick.width
                        height: logFlick.height
                        wrapMode: Text.Wrap
                        font.pixelSize: C.Theme.fontSmall
                        lineHeight: 1.3
                        color: C.Theme.textSecondary
                        Keys.onReturnPressed: if (logDialog.standardButtons == Dialog.Close) logDialog.close()
                        Keys.onEscapePressed: logDialog.close()
                        Keys.onPressed: (event) => {
                            switch (event.key) {
                            case Qt.Key_Up:
                                if(logScrollbar.position > 0.001)
                                    logFlick.flick(0, 500);
                                event.accepted = true;
                                break;
                            case Qt.Key_Down:
                                if(logScrollbar.position < 1.0 - logScrollbar.size - 0.001)
                                    logFlick.flick(0, -500);
                                event.accepted = true;
                                break;
                            }
                        }
                    }
                }
            }
        }

        Dialog {
            id: restartDialog
            parent: Overlay.overlay
            x: Math.round((root.width - width) / 2)
            y: Math.round((root.height - height) / 2)
            title: qsTr("Restart Steam")
            modal: true
            closePolicy: Popup.NoAutoClose
            standardButtons: Dialog.Close
            Material.roundedScale: Material.MediumScale
            padding: C.Theme.space5
            topPadding: C.Theme.space4
            bottomPadding: C.Theme.space2
            background: Rectangle {
                color: C.Theme.raised
                radius: C.Theme.radiusLarge
                border.width: 1
                border.color: C.Theme.borderStrong
            }
            Overlay.modal: Rectangle {
                color: Qt.rgba(C.Theme.canvas.r, C.Theme.canvas.g, C.Theme.canvas.b, 0.72)
            }
            header: Item {
                implicitHeight: restartDialogHeader.implicitHeight + C.Theme.space5
                RowLayout {
                    id: restartDialogHeader
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: C.Theme.space5; rightMargin: C.Theme.space5 }
                    spacing: C.Theme.space3
                    Label {
                        Layout.fillWidth: true
                        text: restartDialog.title
                        wrapMode: Text.Wrap
                        font.pixelSize: C.Theme.fontTitle
                        font.weight: Font.DemiBold
                        color: C.Theme.text
                    }
                }
            }
            footer: DialogButtonBox {
                alignment: Qt.AlignRight
                padding: C.Theme.space3
                background: null
            }
            onOpened: restartArea.forceActiveFocus(Qt.TabFocusReason)
            onClosed: dialog.close()

            Flickable {
                id: restartFlick
                implicitWidth: 600
                implicitHeight: 50
                clip: true
                contentWidth: restartArea.contentWidth
                contentHeight: restartArea.contentHeight
                flickableDirection: Flickable.AutoFlickIfNeeded
                ScrollIndicator.vertical: ScrollIndicator { }

                Label {
                    id: restartArea
                    text: qsTr("Restart Steam so %1 shows up in your library.").arg(name.text.trim())
                    width: restartFlick.width
                    wrapMode: Text.Wrap
                    font.pixelSize: C.Theme.fontBody
                    color: C.Theme.textSecondary
                    Keys.onReturnPressed: if (restartDialog.standardButtons == Dialog.Close) restartDialog.close()
                    Keys.onEscapePressed: restartDialog.close()
                }
            }
        }
    }
}