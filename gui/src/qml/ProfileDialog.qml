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

    title: qsTr("Profiles")
    header: Chiaki.settings.currentProfile ? qsTr("Current: %1").arg(Chiaki.settings.currentProfile) : qsTr("Current: default")

    buttonText: {
        if(deleteBox.visible && deleteBox.checked)
            qsTr("Delete Profile")
        else if(profileName.visible)
            qsTr("Create Profile")
        else
            qsTr("Switch Profile")
    }
    buttonDestructive: deleteBox.visible && deleteBox.checked
    buttonEnabled: {
        if(deleteBox.visible && deleteBox.checked)
            true
        else if(profileName.visible)
            profileName.text.trim();
        else
            !(profileComboBox.model[profileComboBox.currentIndex] == "default" && Chiaki.settings.currentProfile == "") && profileComboBox.model[profileComboBox.currentIndex] != Chiaki.settings.currentProfile
    }
    onAccepted: {
        if(deleteBox.visible && deleteBox.checked)
            Chiaki.settings.deleteProfile(profileComboBox.model[profileComboBox.currentIndex])
        else if(profileName.visible)
            Chiaki.settings.currentProfile = profileName.text.trim()
        else
            Chiaki.settings.currentProfile = profileComboBox.model[profileComboBox.currentIndex] == "default" ? "" : profileComboBox.model[profileComboBox.currentIndex]
        stack.pop()

    }

    Item {
        C.SettingsPage {
            anchors.fill: parent
            maxWidth: 720

            C.Section {
                title: qsTr("User profile")
                description: qsTr("Each profile keeps its own settings. Pick one to switch to it, or create a new one.")

                C.SettingRow {
                    stacked: true
                    title: qsTr("Profile")

                    C.ComboBox {
                        id: profileComboBox
                        Layout.fillWidth: true
                        firstInFocusChain: true
                        model: Chiaki.settings.profiles
                        currentIndex: Math.max(0, model.indexOf(Chiaki.settings.currentProfile))
                        lastInFocusChain: model[currentIndex] == "default" || model[currentIndex] == Chiaki.settings.currentProfile
                    }
                }

                C.SettingRow {
                    stacked: true
                    visible: profileComboBox.currentIndex == profileComboBox.model.indexOf("create new profile")
                    title: qsTr("New profile name")

                    C.TextField {
                        id: profileName
                        visible: profileComboBox.currentIndex == profileComboBox.model.indexOf("create new profile")
                        Layout.fillWidth: true
                        FieldHint { text: qsTr("e.g. deck") }
                        lastInFocusChain: true
                    }
                }

                C.SettingRow {
                    visible: profileComboBox.model[profileComboBox.currentIndex] != "default" && profileComboBox.model[profileComboBox.currentIndex] != "create new profile" && profileComboBox.model[profileComboBox.currentIndex] != Chiaki.settings.currentProfile
                    title: qsTr("Delete this profile")
                    description: deleteBox.checked
                        ? qsTr("Press Delete Profile to remove it and its settings. This can't be undone.")
                        : qsTr("Removes the profile and its settings.")

                    C.CheckBox {
                        id: deleteBox
                        visible: profileComboBox.model[profileComboBox.currentIndex] != "default" && profileComboBox.model[profileComboBox.currentIndex] != "create new profile" && profileComboBox.model[profileComboBox.currentIndex] != Chiaki.settings.currentProfile
                        lastInFocusChain: true
                    }
                }
            }
        }
    }
}
