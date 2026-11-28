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

    property bool ps5: true
    property alias host: hostField.text
    title: qsTr("Register Console")
    buttonText: qsTr("Register")
    buttonEnabled: hostField.text.trim() && pin.acceptableInput && cpin.acceptableInput && (!onlineId.visible || onlineId.text.trim()) && (!accountId.visible || accountId.text.trim())
    StackView.onActivated: {
        if(Chiaki.settings.psnAccountId)
            accountId.text = Chiaki.settings.psnAccountId
    }
    onAccepted: {
        let psnId = onlineId.visible ? onlineId.text.trim() : accountId.text.trim();
        let registerOk = Chiaki.registerHost(hostField.text.trim(), psnId, pin.text.trim(), cpin.text.trim(), hostField.text.trim() == "255.255.255.255", consoleButtons.checkedButton.target, function(msg, ok, done) {
            if (!done)
                logArea.text += msg + "\n";
            else
                logDialog.standardButtons = Dialog.Close;
        });
        if (registerOk) {
            logArea.text = "";
            logDialog.open();
        }
    }

    Item {
        C.SettingsPage {
            anchors.fill: parent
            maxWidth: 760

            C.Section {
                title: qsTr("Console")

                C.SettingRow {
                    stacked: true
                    title: qsTr("Host")
                    description: qsTr("The console's IP address or hostname.")

                    C.TextField {
                        id: hostField
                        echoMode: Chiaki.settings.streamerMode ? TextInput.Password : TextInput.Normal
                        Layout.fillWidth: true
                        FieldHint { text: "192.168.1.20" }
                        firstInFocusChain: true
                    }
                }
            }

            C.Section {
                title: qsTr("PSN account")
                description: qsTr("The account you play on. The console only accepts devices linked to it.")

                C.SettingRow {
                    stacked: true
                    visible: ps4_7.checked
                    title: qsTr("PSN online ID")
                    description: qsTr("Your PSN username. It's case-sensitive.")

                    C.TextField {
                        id: onlineId
                        echoMode: Chiaki.settings.streamerMode ? TextInput.Password : TextInput.Normal
                        visible: ps4_7.checked
                        FieldHint { text: qsTr("username") }
                        Layout.fillWidth: true
                    }
                }

                C.SettingRow {
                    stacked: true
                    visible: !ps4_7.checked
                    title: qsTr("PSN account ID")
                    description: Chiaki.settings.psnAccountId
                        ? qsTr("Filled in from your PSN login.")
                        : qsTr("Sign in to PSN to fill this in, or look it up if your profile is public.")

                    C.TextField {
                        id: accountId
                        visible: !ps4_7.checked
                        echoMode: Chiaki.settings.streamerMode ? TextInput.Password : TextInput.Normal
                        FieldHint { text: "AbC1dEf2GhI=" }
                        Layout.fillWidth: true
                        KeyNavigation.priority: {
                            if(readOnly)
                                KeyNavigation.BeforeItem
                            else
                                KeyNavigation.AfterItem
                        }
                        KeyNavigation.up: hostField
                        KeyNavigation.right: loginButton
                        KeyNavigation.down: pin
                    }

                    C.Button {
                        id: loginButton
                        // Match the field height: no Material inset around the fill.
                        topInset: 0
                        bottomInset: 0
                        text: qsTr("Sign in to PSN")
                        onClicked: stack.push(psnLoginDialogComponent, {login: true, callback: (id) => accountId.text = id})
                        visible: !Chiaki.settings.psnAccountId
                        KeyNavigation.priority: KeyNavigation.BeforeItem
                        KeyNavigation.up: hostField
                        KeyNavigation.left: accountId
                        KeyNavigation.right: lookupButton
                        KeyNavigation.down: pin
                    }
                    C.Button {
                        id: lookupButton
                        // Match the field height: no Material inset around the fill.
                        topInset: 0
                        bottomInset: 0
                        flat: true
                        text: qsTr("Look up")
                        onClicked: stack.push(psnLoginDialogComponent, {login: false, callback: (id) => accountId.text = id})
                        visible: !Chiaki.settings.psnAccountId
                        KeyNavigation.up: hostField
                        KeyNavigation.priority: KeyNavigation.BeforeItem
                        KeyNavigation.left: loginButton
                        KeyNavigation.right: lookupButton
                        KeyNavigation.down: pin
                    }
                }
            }

            C.Section {
                title: qsTr("Pairing")

                C.SettingRow {
                    stacked: true
                    title: qsTr("Remote Play PIN")
                    description: qsTr("The 8-digit code the console shows when you add a Remote Play device.")

                    C.TextField {
                        id: pin
                        validator: RegularExpressionValidator { regularExpression: /[0-9]{8}/ }
                        Layout.preferredWidth: 280
                        FieldHint { text: "12345678" }
                        font.features: { "tnum": 1 }
                        echoMode: Chiaki.settings.streamerMode ? TextInput.Password : TextInput.Normal
                        KeyNavigation.priority: {
                            if(readOnly)
                                KeyNavigation.BeforeItem
                            else
                                KeyNavigation.AfterItem
                        }
                        KeyNavigation.up: accountId
                    }
                }

                C.SettingRow {
                    stacked: true
                    title: qsTr("Console PIN (optional)")
                    description: qsTr("Your 4-digit console login PIN, entered for you when you connect.")

                    C.TextField {
                        id: cpin
                        echoMode: Chiaki.settings.streamerMode ? TextInput.Password : TextInput.Normal
                        validator: RegularExpressionValidator { regularExpression: /^$|[0-9]{4}/ }
                        Layout.preferredWidth: 280
                        FieldHint { text: "1234" }
                        font.features: { "tnum": 1 }
                    }
                }
            }

            C.Section {
                title: qsTr("Console type")
                description: qsTr("Pick the model, and for a PS4 its system software version.")

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: C.Theme.space2
                    Layout.bottomMargin: C.Theme.space2
                    Layout.leftMargin: C.Theme.space3
                    Layout.rightMargin: C.Theme.space3
                    spacing: 0

                    C.RadioButton {
                        id: ps4_7
                        property int target: 800
                        text: qsTr("PS4, system software below 7.0")
                    }

                    C.RadioButton {
                        id: ps4_75
                        property int target: 900
                        text: qsTr("PS4, system software 7.0 to 7.x")
                    }

                    C.RadioButton {
                        id: ps4_8
                        property int target: 1000
                        text: qsTr("PS4, system software 8.0 or later")
                        checked: !ps5
                    }

                    C.RadioButton {
                        id: ps5_0
                        property int target: 1000100
                        lastInFocusChain: true
                        text: qsTr("PS5")
                        checked: ps5
                    }
                }
            }
        }

        ButtonGroup {
            id: consoleButtons
            buttons: [ps4_7, ps4_75, ps4_8, ps5_0]
        }

        Item {
            Dialog {
                id: logDialog
                parent: Overlay.overlay
                x: Math.round((root.width - width) / 2)
                y: Math.round((root.height - height) / 2)
                title: qsTr("Registering console")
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
                    implicitHeight: logHeader.implicitHeight + C.Theme.space5
                    RowLayout {
                        id: logHeader
                        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: C.Theme.space5; rightMargin: C.Theme.space5 }
                        spacing: C.Theme.space3
                        Label {
                            Layout.fillWidth: true
                            text: logDialog.title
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
                onClosed: stack.pop();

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
                        wrapMode: TextEdit.Wrap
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

        Component {
            id: psnLoginDialogComponent
            PSNLoginDialog { }
        }
    }
}
