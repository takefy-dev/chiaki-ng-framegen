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

    title: qsTr("Add Console Manually")
    buttonText: qsTr("Add Console")
    buttonEnabled: hostField.text.trim() && (consoleCombo.model[consoleCombo.currentIndex].index != -1)
    onAccepted: {
        Chiaki.addManualHost(consoleCombo.model[consoleCombo.currentIndex].index, hostField.text.trim());
        close();
    }

    Item {
        C.SettingsPage {
            anchors.fill: parent
            maxWidth: 720

            C.Section {
                title: qsTr("Console")
                description: qsTr("Use this when the console isn't found on your network automatically.")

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

                C.SettingRow {
                    stacked: true
                    title: qsTr("Registered console")
                    description: qsTr("Which registered console lives at this address. Not registered yet? Register it when you first connect.")

                    C.ComboBox {
                        id: consoleCombo
                        Layout.fillWidth: true
                        lastInFocusChain: true
                        textRole: "name"
                        model: {
                            let m = [];
                            if(Chiaki.settings.registeredHosts.length > 0)
                            {
                                m.push({
                                    name: qsTr("Select a console"),
                                    index: -1,
                                });
                            }
                            let i = 0;
                            for (; i < Chiaki.settings.registeredHosts.length; ++i) {
                                let host = Chiaki.settings.registeredHosts[i];
                                m.push({
                                    name: "%1 (%2)".arg(Chiaki.settings.streamerMode ? "hidden" : host.mac).arg(host.name),
                                    index: i,
                                });
                            }
                            m.push({
                                name: qsTr("Register on first connection"),
                                index: i,
                            });
                            return m;
                        }
                    }
                }
            }
        }
    }
}
