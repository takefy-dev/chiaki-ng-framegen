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

    property var consoleIndex
    title: qsTr("Set Console PIN")
    buttonText: qsTr("Save PIN")
    buttonEnabled: pin.acceptableInput
    onAccepted: {
        Chiaki.setConsolePin(consoleIndex, pin.text.trim());
        stack.pop();
    }
    Item {
        C.SettingsPage {
            anchors.fill: parent
            maxWidth: 640

            C.Section {
                title: qsTr("Console PIN")
                description: qsTr("chiaki-ng enters this PIN for you each time you connect to this console.")

                C.SettingRow {
                    stacked: true
                    title: qsTr("PIN")
                    description: qsTr("4 digits, the same one you use to log in on the console.")

                    // Plain TextField (not C.TextField) so typing starts as soon as it has focus.
                    TextField {
                        id: pin
                        validator: RegularExpressionValidator { regularExpression: /[0-9]{4}/ }
                        echoMode: Chiaki.settings.streamerMode ? TextInput.Password : TextInput.Normal
                        Layout.preferredWidth: 220
                        FieldHint { text: "1234" }
                        implicitHeight: C.Theme.controlHeight
                        leftPadding: C.Theme.space4
                        rightPadding: C.Theme.space4
                        topPadding: 0
                        bottomPadding: 0
                        verticalAlignment: TextInput.AlignVCenter
                        font.pixelSize: C.Theme.fontBody
                        font.features: { "tnum": 1 }
                        font.letterSpacing: 2
                        color: C.Theme.text
                        placeholderTextColor: C.Theme.textTertiary
                        selectionColor: C.Theme.accent
                        selectedTextColor: C.Theme.textOnAccent
                        background: Rectangle {
                            implicitHeight: C.Theme.controlHeight
                            radius: C.Theme.radius
                            color: C.Theme.canvas
                            border.width: pin.activeFocus ? 2 : 1
                            border.color: pin.activeFocus ? C.Theme.accent : C.Theme.border
                        }
                    }
                }
            }
        }
    }
}
