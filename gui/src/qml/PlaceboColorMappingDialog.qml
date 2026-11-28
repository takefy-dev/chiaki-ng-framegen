import QtCore
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Dialogs

import org.streetpea.chiaking

import "controls" as C

DialogView {
    enum GamutMappingFunction {
        Clip,
        Perceptual,
        SoftClip,
        Relative,
        Saturation,
        Absolute,
        Desaturate,
        Darken,
        Highlight,
        Linear
    }
    enum ToneMappingFunction {
        Clip,
        Spline,
        St209440,
        St209410,
        Bt2390,
        Bt2446a,
        Reinhard,
        Mobius,
        Hable,
        Gamma,
        Linear,
        LinearLight
    }
    id: dialog
    title: qsTr("Color Mapping Settings")
    buttonVisible: false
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
        }
    }

    // Settings are stored as floats with 1 or 2 decimals, so compare with a tolerance.
    function differs(value, fallback) {
        return Math.abs(value - fallback) > 0.0005;
    }

    // Tab in the page switcher: secondary text, primary when selected (the accent underline
    // comes from the TabBar).
    component PageTab: TabButton {
        id: tab
        focusPolicy: Qt.NoFocus
        font.pixelSize: C.Theme.fontSmall
        font.weight: checked ? Font.DemiBold : Font.Medium
        font.capitalization: Font.MixedCase
        contentItem: Label {
            text: tab.text
            font: tab.font
            color: tab.checked || tab.hovered ? C.Theme.text : C.Theme.textSecondary
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        background: Rectangle {
            color: tab.hovered && !tab.checked ? C.Theme.raised : "transparent"
        }
    }

    // A row that only applies to some choices of the function above it: indented under it.
    component SubRow: C.SettingRow {
        Layout.leftMargin: C.Theme.space5
    }

    // Current slider value, right-aligned with tabular figures.
    component ValueLabel: Label {
        Layout.preferredWidth: 72
        horizontalAlignment: Text.AlignRight
        font.pixelSize: C.Theme.fontBody
        font.features: { "tnum": 1 }
        color: C.Theme.textSecondary
    }

    Item {
        TabBar {
            id: bar
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
            }
            background: Rectangle {
                color: C.Theme.surface
                Rectangle {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                    height: 1
                    color: C.Theme.border
                }
            }

            PageTab {
                text: qsTr("Gamut mapping")
                focusPolicy: Qt.NoFocus
            }

            PageTab {
                text: qsTr("Gamut LUT")
                focusPolicy: Qt.NoFocus
            }

            PageTab {
                text: qsTr("Tone mapping")
                focusPolicy: Qt.NoFocus
            }

            PageTab {
                text: qsTr("Curve tuning")
                focusPolicy: Qt.NoFocus
            }

            PageTab {
                text: qsTr("HDR options")
                focusPolicy: Qt.NoFocus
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
            onCurrentIndexChanged: nextItemInFocusChain().forceActiveFocus(Qt.TabFocusReason)

            C.SettingsPage {
                // Gamut Mapping 1
                C.Section {
                    title: qsTr("Gamut mapping")
                    description: qsTr("How colors the display can't show are brought back into its range.")

                    C.SettingRow {
                        title: qsTr("Gamut mapping function")
                        description: qsTr("Perceptual keeps colors natural. Clip is exact but can flatten vivid areas.")
                        modified: Chiaki.settings.placeboGamutMappingFunction != PlaceboColorMappingDialog.GamutMappingFunction.Perceptual
                        defaultText: qsTr("Perceptual")
                        onReset: Chiaki.settings.placeboGamutMappingFunction = PlaceboColorMappingDialog.GamutMappingFunction.Perceptual

                        C.ComboBox {
                            Layout.preferredWidth: 300
                            firstInFocusChain: true
                            model: [qsTr("Clip"), qsTr("Perceptual"), qsTr("Soft Clip"), qsTr("Relative"), qsTr("Saturation"), qsTr("Absolute"), qsTr("Desaturate"), qsTr("Darken"), qsTr("Highlight"), qsTr("Linear")]
                            currentIndex: Chiaki.settings.placeboGamutMappingFunction
                            onActivated: index => Chiaki.settings.placeboGamutMappingFunction = index
                        }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboGamutMappingFunction == PlaceboColorMappingDialog.GamutMappingFunction.Perceptual
                        title: qsTr("Perceptual deadzone")
                        description: qsTr("Share of in-range colors left untouched before compression starts.")
                        modified: dialog.differs(Chiaki.settings.placeboGamutMappingPerceptualDeadzone, 0.30)
                        defaultText: qsTr("0.30")
                        onReset: Chiaki.settings.placeboGamutMappingPerceptualDeadzone = 0.30

                        C.Slider {
                            id: deadzoneSlider
                            Layout.preferredWidth: 280
                            from: 0.00
                            to: 1.00
                            stepSize: 0.01
                            value: Chiaki.settings.placeboGamutMappingPerceptualDeadzone
                            onMoved: Chiaki.settings.placeboGamutMappingPerceptualDeadzone = value
                        }
                        ValueLabel { text: deadzoneSlider.value.toFixed(2) }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboGamutMappingFunction == PlaceboColorMappingDialog.GamutMappingFunction.Perceptual
                        title: qsTr("Perceptual strength")
                        description: qsTr("How strongly out-of-range colors are pulled in.")
                        modified: dialog.differs(Chiaki.settings.placeboGamutMappingPerceptualStrength, 0.80)
                        defaultText: qsTr("0.80")
                        onReset: Chiaki.settings.placeboGamutMappingPerceptualStrength = 0.80

                        C.Slider {
                            id: perceptualStrengthSlider
                            Layout.preferredWidth: 280
                            from: 0.00
                            to: 1.00
                            stepSize: 0.01
                            value: Chiaki.settings.placeboGamutMappingPerceptualStrength
                            onMoved: Chiaki.settings.placeboGamutMappingPerceptualStrength = value
                        }
                        ValueLabel { text: perceptualStrengthSlider.value.toFixed(2) }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboGamutMappingFunction == PlaceboColorMappingDialog.GamutMappingFunction.Relative || Chiaki.settings.placeboGamutMappingFunction == PlaceboColorMappingDialog.GamutMappingFunction.Absolute || Chiaki.settings.placeboGamutMappingFunction == PlaceboColorMappingDialog.GamutMappingFunction.Darken
                        title: qsTr("Colorimetric gamma")
                        description: qsTr("Gamma used while clipping, so brightness stays natural.")
                        modified: dialog.differs(Chiaki.settings.placeboGamutMappingColorimetricGamma, 1.80)
                        defaultText: qsTr("1.80")
                        onReset: Chiaki.settings.placeboGamutMappingColorimetricGamma = 1.80

                        C.Slider {
                            id: colorimetricGammaSlider
                            Layout.preferredWidth: 280
                            from: 0.00
                            to: 10.00
                            stepSize: 0.01
                            value: Chiaki.settings.placeboGamutMappingColorimetricGamma
                            onMoved: Chiaki.settings.placeboGamutMappingColorimetricGamma = value
                        }
                        ValueLabel { text: colorimetricGammaSlider.value.toFixed(2) }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboGamutMappingFunction == PlaceboColorMappingDialog.GamutMappingFunction.Perceptual || Chiaki.settings.placeboGamutMappingFunction == PlaceboColorMappingDialog.GamutMappingFunction.SoftClip
                        title: qsTr("Soft clip knee")
                        description: qsTr("Where soft compression begins. Lower starts sooner and looks gentler.")
                        modified: dialog.differs(Chiaki.settings.placeboGamutMappingSoftClipKnee, 0.70)
                        defaultText: qsTr("0.70")
                        onReset: Chiaki.settings.placeboGamutMappingSoftClipKnee = 0.70

                        C.Slider {
                            id: softClipKneeSlider
                            Layout.preferredWidth: 280
                            from: 0.00
                            to: 1.00
                            stepSize: 0.01
                            value: Chiaki.settings.placeboGamutMappingSoftClipKnee
                            onMoved: Chiaki.settings.placeboGamutMappingSoftClipKnee = value
                        }
                        ValueLabel { text: softClipKneeSlider.value.toFixed(2) }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboGamutMappingFunction == PlaceboColorMappingDialog.GamutMappingFunction.SoftClip
                        title: qsTr("Soft clip desaturation")
                        description: qsTr("How much out-of-range colors are washed out to fit.")
                        modified: dialog.differs(Chiaki.settings.placeboGamutMappingSoftClipDesat, 0.35)
                        defaultText: qsTr("0.35")
                        onReset: Chiaki.settings.placeboGamutMappingSoftClipDesat = 0.35

                        C.Slider {
                            id: softClipDesatSlider
                            Layout.preferredWidth: 280
                            from: 0.00
                            to: 1.00
                            stepSize: 0.01
                            value: Chiaki.settings.placeboGamutMappingSoftClipDesat
                            onMoved: Chiaki.settings.placeboGamutMappingSoftClipDesat = value
                        }
                        ValueLabel { text: softClipDesatSlider.value.toFixed(2) }
                    }
                }
            }

            C.SettingsPage {
                // Gamut Mapping 2
                C.Section {
                    title: qsTr("3D LUT")
                    description: qsTr("Lookup table used for gamut mapping. Larger sizes are more accurate but use more GPU memory.")

                    C.SettingRow {
                        title: qsTr("LUT 3D size I")
                        description: qsTr("Steps along brightness (intensity).")
                        modified: Chiaki.settings.placeboGamutMappingLut3dSizeI != 48
                        defaultText: qsTr("48")
                        onReset: Chiaki.settings.placeboGamutMappingLut3dSizeI = 48

                        C.Slider {
                            id: lutSizeISlider
                            Layout.preferredWidth: 280
                            from: 0
                            to: 1024
                            stepSize: 1
                            value: Chiaki.settings.placeboGamutMappingLut3dSizeI
                            onMoved: Chiaki.settings.placeboGamutMappingLut3dSizeI = value
                        }
                        ValueLabel { text: Math.round(lutSizeISlider.value) }
                    }

                    C.SettingRow {
                        title: qsTr("LUT 3D size C")
                        description: qsTr("Steps along colorfulness (chroma).")
                        modified: Chiaki.settings.placeboGamutMappingLut3dSizeC != 32
                        defaultText: qsTr("32")
                        onReset: Chiaki.settings.placeboGamutMappingLut3dSizeC = 32

                        C.Slider {
                            id: lutSizeCSlider
                            Layout.preferredWidth: 280
                            from: 0
                            to: 1024
                            stepSize: 1
                            value: Chiaki.settings.placeboGamutMappingLut3dSizeC
                            onMoved: Chiaki.settings.placeboGamutMappingLut3dSizeC = value
                        }
                        ValueLabel { text: Math.round(lutSizeCSlider.value) }
                    }

                    C.SettingRow {
                        title: qsTr("LUT 3D size h")
                        description: qsTr("Steps around the color wheel (hue).")
                        modified: Chiaki.settings.placeboGamutMappingLut3dSizeH != 256
                        defaultText: qsTr("256")
                        onReset: Chiaki.settings.placeboGamutMappingLut3dSizeH = 256

                        C.Slider {
                            id: lutSizeHSlider
                            Layout.preferredWidth: 280
                            from: 0
                            to: 1024
                            stepSize: 1
                            value: Chiaki.settings.placeboGamutMappingLut3dSizeH
                            onMoved: Chiaki.settings.placeboGamutMappingLut3dSizeH = value
                        }
                        ValueLabel { text: Math.round(lutSizeHSlider.value) }
                    }

                    C.SettingRow {
                        title: qsTr("Tricubic interpolation")
                        description: qsTr("Smoother blending between LUT points, at some GPU cost (LUT 3D tricubic).")
                        modified: Chiaki.settings.placeboGamutMappingLut3dTricubicEnabled
                        defaultText: qsTr("Off")
                        onReset: Chiaki.settings.placeboGamutMappingLut3dTricubicEnabled = false

                        C.CheckBox {
                            checked: Chiaki.settings.placeboGamutMappingLut3dTricubicEnabled
                            onToggled: Chiaki.settings.placeboGamutMappingLut3dTricubicEnabled = checked
                        }
                    }
                }

                C.Section {
                    title: qsTr("Wide gamut")

                    C.SettingRow {
                        title: qsTr("Gamut expansion")
                        description: qsTr("Stretches standard colors to fill a wide-gamut display. More vivid, less accurate.")
                        modified: Chiaki.settings.placeboGamutMappingGamutExpansionEnabled
                        defaultText: qsTr("Off")
                        onReset: Chiaki.settings.placeboGamutMappingGamutExpansionEnabled = false

                        C.CheckBox {
                            checked: Chiaki.settings.placeboGamutMappingGamutExpansionEnabled
                            onToggled: Chiaki.settings.placeboGamutMappingGamutExpansionEnabled = checked
                        }
                    }
                }
            }

            C.SettingsPage {
                // Tone-mapping 1
                C.Section {
                    title: qsTr("Tone mapping")
                    description: qsTr("How HDR brightness is squeezed into what this display can show.")

                    C.SettingRow {
                        title: qsTr("Tone-mapping function")
                        description: qsTr("The curve that compresses highlights. Each curve has its own options on Curve tuning.")
                        modified: Chiaki.settings.placeboToneMappingFunction != PlaceboColorMappingDialog.ToneMappingFunction.Spline
                        defaultText: qsTr("Spline")
                        onReset: Chiaki.settings.placeboToneMappingFunction = PlaceboColorMappingDialog.ToneMappingFunction.Spline

                        C.ComboBox {
                            Layout.preferredWidth: 300
                            firstInFocusChain: true
                            model: [qsTr("Clip"), qsTr("Spline"), qsTr("St2094-40"), qsTr("St-2094-10"), qsTr("Bt2390"), qsTr("Bt2446a"), qsTr("Reinhard"), qsTr("Mobius"), qsTr("Hable"), qsTr("Gamma"), qsTr("Linear"), qsTr("Linear Light")]
                            currentIndex: Chiaki.settings.placeboToneMappingFunction
                            onActivated: index => Chiaki.settings.placeboToneMappingFunction = index
                        }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.Spline || Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.St209440 || Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.St209410
                        title: qsTr("Knee adaptation")
                        description: qsTr("How much the knee follows the scene's average brightness. 1 fully adapts, 0 stays fixed.")
                        modified: dialog.differs(Chiaki.settings.placeboToneMappingKneeAdaptation, 0.40)
                        defaultText: qsTr("0.40")
                        onReset: Chiaki.settings.placeboToneMappingKneeAdaptation = 0.40

                        C.Slider {
                            id: kneeadaptation
                            Layout.preferredWidth: 280
                            from: 0.00
                            to: 1.00
                            stepSize: 0.01
                            value: Chiaki.settings.placeboToneMappingKneeAdaptation
                            onMoved: Chiaki.settings.placeboToneMappingKneeAdaptation = value
                        }
                        ValueLabel { text: kneeadaptation.value.toFixed(2) }
                    }

                    SubRow {
                        visible: kneeadaptation.visible
                        title: qsTr("Knee minimum")
                        description: qsTr("Lowest the knee can go. The knee is where highlight compression starts.")
                        modified: dialog.differs(Chiaki.settings.placeboToneMappingKneeMinimum, 0.10)
                        defaultText: qsTr("0.10")
                        onReset: Chiaki.settings.placeboToneMappingKneeMinimum = 0.10

                        C.Slider {
                            id: kneeMinimumSlider
                            Layout.preferredWidth: 280
                            from: 0.00
                            to: 0.50
                            stepSize: 0.01
                            value: Chiaki.settings.placeboToneMappingKneeMinimum
                            onMoved: Chiaki.settings.placeboToneMappingKneeMinimum = value
                        }
                        ValueLabel { text: kneeMinimumSlider.value.toFixed(2) }
                    }

                    SubRow {
                        visible: kneeadaptation.visible
                        title: qsTr("Knee maximum")
                        description: qsTr("Highest the knee can go.")
                        modified: dialog.differs(Chiaki.settings.placeboToneMappingKneeMaximum, 0.80)
                        defaultText: qsTr("0.80")
                        onReset: Chiaki.settings.placeboToneMappingKneeMaximum = 0.80

                        C.Slider {
                            id: kneeMaximumSlider
                            Layout.preferredWidth: 280
                            from: 0.50
                            to: 1.00
                            stepSize: 0.01
                            value: Chiaki.settings.placeboToneMappingKneeMaximum
                            onMoved: Chiaki.settings.placeboToneMappingKneeMaximum = value
                        }
                        ValueLabel { text: kneeMaximumSlider.value.toFixed(2) }
                    }

                    C.SettingRow {
                        title: qsTr("Knee default")
                        description: qsTr("Knee used when the scene's brightness is unknown.")
                        modified: dialog.differs(Chiaki.settings.placeboToneMappingKneeDefault, 0.40)
                        defaultText: qsTr("0.40")
                        onReset: Chiaki.settings.placeboToneMappingKneeDefault = 0.40

                        C.Slider {
                            id: kneeDefaultSlider
                            Layout.preferredWidth: 280
                            from: 0.00
                            to: 1.00
                            stepSize: 0.01
                            value: Chiaki.settings.placeboToneMappingKneeDefault
                            onMoved: Chiaki.settings.placeboToneMappingKneeDefault = value
                        }
                        ValueLabel { text: kneeDefaultSlider.value.toFixed(2) }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.Bt2390
                        title: qsTr("Knee offset")
                        description: qsTr("Moves the BT.2390 knee. Higher keeps more highlight detail.")
                        modified: dialog.differs(Chiaki.settings.placeboToneMappingKneeOffset, 1.00)
                        defaultText: qsTr("1.00")
                        onReset: Chiaki.settings.placeboToneMappingKneeOffset = 1.00

                        C.Slider {
                            id: kneeOffsetSlider
                            Layout.preferredWidth: 280
                            from: 0.50
                            to: 2.00
                            stepSize: 0.01
                            value: Chiaki.settings.placeboToneMappingKneeOffset
                            onMoved: Chiaki.settings.placeboToneMappingKneeOffset = value
                        }
                        ValueLabel { text: kneeOffsetSlider.value.toFixed(2) }
                    }
                }
            }

            C.SettingsPage {
                // Tone-mapping 2
                C.Section {
                    visible: Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.Spline
                    title: qsTr("Spline curve")

                    C.SettingRow {
                        visible: Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.Spline
                        title: qsTr("Slope tuning")
                        description: qsTr("Steepness of the curve's midtones. Higher gives more punch.")
                        modified: dialog.differs(Chiaki.settings.placeboToneMappingSlopeTuning, 1.5)
                        defaultText: qsTr("1.5")
                        onReset: Chiaki.settings.placeboToneMappingSlopeTuning = 1.5

                        C.Slider {
                            id: slopeTuningSlider
                            Layout.preferredWidth: 280
                            from: 0.0
                            to: 10.0
                            stepSize: 0.1
                            value: Chiaki.settings.placeboToneMappingSlopeTuning
                            onMoved: Chiaki.settings.placeboToneMappingSlopeTuning = value
                        }
                        ValueLabel {
                            id: slopeTuningLabel
                            text: slopeTuningSlider.value.toFixed(1)
                        }
                    }

                    C.SettingRow {
                        visible: Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.Spline
                        title: qsTr("Slope offset")
                        description: qsTr("Raises the curve's starting slope, lifting dark midtones.")
                        modified: dialog.differs(Chiaki.settings.placeboToneMappingSlopeOffset, 0.20)
                        defaultText: qsTr("0.20")
                        onReset: Chiaki.settings.placeboToneMappingSlopeOffset = 0.20

                        C.Slider {
                            id: slopeOffsetSlider
                            Layout.preferredWidth: 280
                            from: 0.00
                            to: 1.00
                            stepSize: 0.01
                            value: Chiaki.settings.placeboToneMappingSlopeOffset
                            onMoved: Chiaki.settings.placeboToneMappingSlopeOffset = value
                        }
                        ValueLabel { text: slopeOffsetSlider.value.toFixed(2) }
                    }

                    C.SettingRow {
                        visible: Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.Spline
                        title: qsTr("Spline contrast")
                        description: qsTr("Contrast of the compressed highlights.")
                        modified: dialog.differs(Chiaki.settings.placeboToneMappingSplineContrast, 0.50)
                        defaultText: qsTr("0.50")
                        onReset: Chiaki.settings.placeboToneMappingSplineContrast = 0.50

                        C.Slider {
                            id: splineContrastSlider
                            Layout.preferredWidth: 280
                            from: 0.00
                            to: 1.50
                            stepSize: 0.01
                            value: Chiaki.settings.placeboToneMappingSplineContrast
                            onMoved: Chiaki.settings.placeboToneMappingSplineContrast = value
                        }
                        ValueLabel { text: splineContrastSlider.value.toFixed(2) }
                    }
                }

                C.Section {
                    visible: Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.Reinhard
                    title: qsTr("Reinhard curve")

                    C.SettingRow {
                        visible: Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.Reinhard
                        title: qsTr("Reinhard contrast")
                        description: qsTr("Local contrast kept in the highlights.")
                        modified: dialog.differs(Chiaki.settings.placeboToneMappingReinhardContrast, 0.50)
                        defaultText: qsTr("0.50")
                        onReset: Chiaki.settings.placeboToneMappingReinhardContrast = 0.50

                        C.Slider {
                            id: reinhardContrastSlider
                            Layout.preferredWidth: 280
                            from: 0.00
                            to: 1.00
                            stepSize: 0.01
                            value: Chiaki.settings.placeboToneMappingReinhardContrast
                            onMoved: Chiaki.settings.placeboToneMappingReinhardContrast = value
                        }
                        ValueLabel { text: reinhardContrastSlider.value.toFixed(2) }
                    }
                }

                C.Section {
                    visible: Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.Mobius || Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.Gamma
                    title: qsTr("Mobius and gamma curves")

                    C.SettingRow {
                        visible: Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.Mobius || Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.Gamma
                        title: qsTr("Linear knee")
                        description: qsTr("Brightness kept unchanged before highlights start to roll off.")
                        modified: dialog.differs(Chiaki.settings.placeboToneMappingLinearKnee, 0.30)
                        defaultText: qsTr("0.30")
                        onReset: Chiaki.settings.placeboToneMappingLinearKnee = 0.30

                        C.Slider {
                            id: linearKneeSlider
                            Layout.preferredWidth: 280
                            from: 0.00
                            to: 1.00
                            stepSize: 0.01
                            value: Chiaki.settings.placeboToneMappingLinearKnee
                            onMoved: Chiaki.settings.placeboToneMappingLinearKnee = value
                        }
                        ValueLabel { text: linearKneeSlider.value.toFixed(2) }
                    }
                }

                C.Section {
                    visible: Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.Linear || Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.LinearLight
                    title: qsTr("Linear curves")

                    C.SettingRow {
                        visible: Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.Linear || Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.LinearLight
                        title: qsTr("Exposure")
                        description: qsTr("Overall brightness scale. 1.0 is unchanged.")
                        modified: dialog.differs(Chiaki.settings.placeboToneMappingExposure, 1.0)
                        defaultText: qsTr("1.0")
                        onReset: Chiaki.settings.placeboToneMappingExposure = 1.0

                        C.Slider {
                            id: exposureSlider
                            Layout.preferredWidth: 280
                            from: 0.0
                            to: 10.0
                            stepSize: 0.1
                            value: Chiaki.settings.placeboToneMappingExposure
                            onMoved: Chiaki.settings.placeboToneMappingExposure = value
                        }
                        ValueLabel { text: exposureSlider.value.toFixed(1) }
                    }
                }

                // Empty state: the chosen curve has nothing to tune here.
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: C.Theme.space6
                    spacing: C.Theme.space3
                    visible: !(Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.Spline
                               || Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.Reinhard
                               || Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.Mobius
                               || Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.Gamma
                               || Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.Linear
                               || Chiaki.settings.placeboToneMappingFunction == PlaceboColorMappingDialog.ToneMappingFunction.LinearLight)

                    C.Icon {
                        Layout.alignment: Qt.AlignHCenter
                        name: "info"
                        size: 32
                        color: C.Theme.textTertiary
                    }
                    Label {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                        text: qsTr("This tone-mapping function has no extra settings. Spline, Reinhard, Mobius, Gamma and the Linear curves can be tuned here.")
                        font.pixelSize: C.Theme.fontBody
                        color: C.Theme.textSecondary
                    }
                }
            }

            C.SettingsPage {
                // Tone-mapping 3
                C.Section {
                    title: qsTr("HDR source")

                    C.SettingRow {
                        title: qsTr("Inverse tone mapping")
                        description: qsTr("Expands SDR content to use an HDR display's extra brightness.")
                        modified: Chiaki.settings.placeboToneMappingInverseToneMappingEnabled
                        defaultText: qsTr("Off")
                        onReset: Chiaki.settings.placeboToneMappingInverseToneMappingEnabled = false

                        C.CheckBox {
                            checked: Chiaki.settings.placeboToneMappingInverseToneMappingEnabled
                            onToggled: Chiaki.settings.placeboToneMappingInverseToneMappingEnabled = checked
                        }
                    }

                    C.SettingRow {
                        title: qsTr("Tone-mapping metadata")
                        description: qsTr("Which HDR metadata to trust for the source's brightness. Any picks the best available.")
                        modified: Chiaki.settings.placeboToneMappingMetadata != 0
                        defaultText: qsTr("Any")
                        onReset: Chiaki.settings.placeboToneMappingMetadata = 0

                        C.ComboBox {
                            Layout.preferredWidth: 260
                            firstInFocusChain: true
                            model: [qsTr("Any"), qsTr("None"), qsTr("HDR10"), qsTr("HDR10 Plus"), qsTr("Cie_y")]
                            currentIndex: Chiaki.settings.placeboToneMappingMetadata
                            onActivated: index => Chiaki.settings.placeboToneMappingMetadata = index
                        }
                    }
                }

                C.Section {
                    title: qsTr("Quality")

                    C.SettingRow {
                        title: qsTr("Tone LUT size")
                        description: qsTr("Precision of the tone curve lookup table. Higher is smoother but uses more GPU.")
                        modified: Chiaki.settings.placeboToneMappingToneLutSize != 256
                        defaultText: qsTr("256")
                        onReset: Chiaki.settings.placeboToneMappingToneLutSize = 256

                        C.Slider {
                            id: toneLutSizeSlider
                            Layout.preferredWidth: 280
                            from: 0
                            to: 4096
                            stepSize: 1
                            value: Chiaki.settings.placeboToneMappingToneLutSize
                            onMoved: Chiaki.settings.placeboToneMappingToneLutSize = value
                        }
                        ValueLabel { text: Math.round(toneLutSizeSlider.value) }
                    }

                    C.SettingRow {
                        title: qsTr("Contrast recovery")
                        description: qsTr("Restores fine detail lost when bright highlights are compressed. 0 turns it off.")
                        modified: dialog.differs(Chiaki.settings.placeboToneMappingContrastRecovery, 0)
                        defaultText: qsTr("0.00")
                        onReset: Chiaki.settings.placeboToneMappingContrastRecovery = 0

                        C.Slider {
                            id: contrastRecoverySlider
                            Layout.preferredWidth: 280
                            from: 0.00
                            to: 2.00
                            stepSize: 0.01
                            value: Chiaki.settings.placeboToneMappingContrastRecovery
                            onMoved: Chiaki.settings.placeboToneMappingContrastRecovery = value
                        }
                        ValueLabel { text: contrastRecoverySlider.value.toFixed(2) }
                    }

                    C.SettingRow {
                        title: qsTr("Contrast smoothness")
                        description: qsTr("How soft the recovered detail looks. Lower is sharper.")
                        modified: dialog.differs(Chiaki.settings.placeboToneMappingContrastSmoothness, 3.5)
                        defaultText: qsTr("3.5")
                        onReset: Chiaki.settings.placeboToneMappingContrastSmoothness = 3.5

                        C.Slider {
                            id: contrastSmoothnessSlider
                            Layout.preferredWidth: 280
                            from: 1.0
                            to: 32.0
                            stepSize: 0.1
                            value: Chiaki.settings.placeboToneMappingContrastSmoothness
                            onMoved: Chiaki.settings.placeboToneMappingContrastSmoothness = value
                        }
                        ValueLabel { text: contrastSmoothnessSlider.value.toFixed(1) }
                    }
                }
            }
        }
    }
}
