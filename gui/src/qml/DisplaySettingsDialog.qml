import QtCore
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Dialogs

import org.streetpea.chiaking

import "controls" as C

DialogView {
    id: dialog
    property alias gridHeight: page.contentHeight
    title: qsTr("Display Settings")
    buttonVisible: false

    C.SettingsPage {
        id: page

        C.Section {
            title: qsTr("Color output")
            description: qsTr("How the stream's colors are mapped to this screen. Leave these on Auto unless the picture looks wrong.")

            C.SettingRow {
                title: qsTr("Color gamut")
                description: qsTr("Target primaries. Auto uses the gamut this display reports.")
                modified: Chiaki.settings.displayTargetPrim != 0
                defaultText: qsTr("Auto")
                onReset: Chiaki.settings.displayTargetPrim = 0

                C.ComboBox {
                    firstInFocusChain: true
                    Layout.preferredWidth: 420
                    model: [qsTr("Auto"), qsTr("ITU-R Rec. BT.601 NTSC (Standard Gamut)"), qsTr("ITU-R Rec. BT.601 PAL (Standard Gamut)"), qsTr("ITU-R Rec. BT.709 (Standard Gamut)"), qsTr("ITU-R Rec. BT.470 M (Standard Gamut)"), qsTr("EBU Tech. 3213-E (Standard Gamut)"), qsTr("ITU-R Rec. BT.2020 (Wide Gamut)"), qsTr("Apple RGB (Wide Gamut)"), qsTr("Adobe RGB (Wide Gamut)"), qsTr("ProPhoto RGB (Wide Gamut)"), qsTr("CIE 1931 RGB primaries (Wide Gamut)"), qsTr("DCI-P3 (Wide Gamut)"), qsTr("DCI-P3 with D65 white point (Wide Gamut)"), qsTr("Panasonic V-Gamut (Wide Gamut)"), qsTr("Sony S-Gamut (Wide Gamut)"), qsTr("Traditional film primaries with Illuminant C (Wide Gamut)"), qsTr("ACES Primaries #0 (Wide Gamut)"), qsTr("ACES Primaries #1 (Wide Gamut)")]
                    currentIndex: Chiaki.settings.displayTargetPrim
                    onActivated: index => Chiaki.settings.displayTargetPrim = index
                }
            }

            C.SettingRow {
                title: qsTr("Gamma curve")
                description: qsTr("Target transfer characteristics. If the stream looks too dark on a computer monitor, try sRGB.")
                modified: Chiaki.settings.displayTargetTrc != 0
                defaultText: qsTr("Auto")
                onReset: Chiaki.settings.displayTargetTrc = 0

                C.ComboBox {
                    Layout.preferredWidth: 420
                    model: [qsTr("Auto"), qsTr("ITU-R Rec. BT.1886 (SDR)"), qsTr("IEC 61966-2-4 sRGB (SDR)"), qsTr("Linear light content (SDR)"), qsTr("Pure power gamma 1.8 (SDR)"), qsTr("Pure power gamma 2.0 (SDR)"), qsTr("Pure power gamma 2.2 (SDR)"), qsTr("Pure power gamma 2.4 (SDR)"), qsTr("Pure power gamma 2.6 (SDR)"), qsTr("Pure power gamma 2.8 (SDR)"), qsTr("ProPhoto RGB (SDR)"), qsTr("Digital Cinema Distribution Master (SDR)"), qsTr("ITU-R BT.2100 PQ / SMPTE ST2048 (HDR)"), qsTr("ITU-R BT.2100 HLG / ARIB STD-B67 (HDR)"), qsTr("Panasonic V-Log (HDR)"), qsTr("Sony S-Log1 (HDR)"), qsTr("Sony S-Log2 (HDR)")]
                    currentIndex: Chiaki.settings.displayTargetTrc
                    onActivated: index => Chiaki.settings.displayTargetTrc = index
                }
            }
        }

        C.Section {
            title: qsTr("HDR brightness")
            description: qsTr("Only used for HDR streams. Auto reads these values from the display.")

            C.SettingRow {
                title: qsTr("Peak brightness")
                description: qsTr("The brightest white the display can show.")
                modified: Chiaki.settings.displayTargetPeak != 0
                defaultText: qsTr("Auto")
                onReset: Chiaki.settings.displayTargetPeak = 0

                C.ComboBox {
                    id: targetPeakChoice
                    Layout.preferredWidth: 260
                    model: [qsTr("Auto"), qsTr("Custom")]
                    currentIndex: Chiaki.settings.displayTargetPeak == 0 ? 0 : 1
                    onActivated: index => {
                        if(index == 0)
                            Chiaki.settings.displayTargetPeak = 0;
                        else if(index == 1)
                            Chiaki.settings.displayTargetPeak = 1000;
                    }
                }
            }

            C.SettingRow {
                visible: targetPeakChoice.currentIndex == 1
                title: qsTr("Peak value")
                modified: Chiaki.settings.displayTargetPeak != 1000
                defaultText: qsTr("1,000 nits")
                onReset: Chiaki.settings.displayTargetPeak = 1000

                C.Slider {
                    id: targetPeakValue
                    Layout.preferredWidth: 280
                    from: 10
                    to: 10000
                    stepSize: 10
                    value: Chiaki.settings.displayTargetPeak
                    onMoved: Chiaki.settings.displayTargetPeak = value
                }
                Label {
                    Layout.preferredWidth: 110
                    horizontalAlignment: Text.AlignRight
                    text: qsTr("%1 nits").arg(Number(targetPeakValue.value).toLocaleString(Qt.locale(), "f", 0))
                    font.features: { "tnum": 1 }
                    color: C.Theme.textSecondary
                }
            }

            C.SettingRow {
                title: qsTr("Contrast")
                description: qsTr("Ratio between the brightest white and the deepest black.")
                modified: Chiaki.settings.displayTargetContrast != 0
                defaultText: qsTr("Auto")
                onReset: Chiaki.settings.displayTargetContrast = 0

                C.ComboBox {
                    id: targetContrastChoice
                    Layout.preferredWidth: 260
                    lastInFocusChain: currentIndex != 2
                    model: [qsTr("Auto"), qsTr("Infinite"), qsTr("Custom")]
                    currentIndex: {
                        if(Chiaki.settings.displayTargetContrast == -1)
                            1;
                        else if(Chiaki.settings.displayTargetContrast == 0)
                            0;
                        else
                            2;
                    }
                    onActivated: index => {
                        if(index == 0)
                            Chiaki.settings.displayTargetContrast = 0;
                        else if(index == 1)
                            Chiaki.settings.displayTargetContrast = -1;
                        else if(index == 2)
                            Chiaki.settings.displayTargetContrast = 1000;
                    }
                }
            }

            C.SettingRow {
                visible: targetContrastChoice.currentIndex == 2
                title: qsTr("Contrast value")
                modified: Chiaki.settings.displayTargetContrast != 1000
                defaultText: qsTr("1,000:1")
                onReset: Chiaki.settings.displayTargetContrast = 1000

                C.Slider {
                    id: targetContrastValue
                    Layout.preferredWidth: 280
                    from: 10
                    to: 1000000
                    stepSize: 1000
                    value: Chiaki.settings.displayTargetContrast
                    onMoved: Chiaki.settings.displayTargetContrast = value
                    lastInFocusChain: true
                }
                Label {
                    Layout.preferredWidth: 110
                    horizontalAlignment: Text.AlignRight
                    text: qsTr("%1:1").arg(Number(targetContrastValue.value).toLocaleString(Qt.locale(), "f", 0))
                    font.features: { "tnum": 1 }
                    color: C.Theme.textSecondary
                }
            }
        }
    }
}
