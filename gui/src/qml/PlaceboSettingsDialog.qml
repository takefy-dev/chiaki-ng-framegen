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
    property string options_url: ""
    title: qsTr("Placebo Renderer Settings")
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

    // Settings are stored as floats with 1 to 3 decimals, so compare with a tolerance.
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

    // A row that only exists because of the toggle or preset above it: indented under it.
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
                text: qsTr("General")
                focusPolicy: Qt.NoFocus
            }

            PageTab {
                text: qsTr("Scaling")
                focusPolicy: Qt.NoFocus
            }

            PageTab {
                text: qsTr("Deinterlacing")
                focusPolicy: Qt.NoFocus
            }

            PageTab {
                text: qsTr("Debanding")
                focusPolicy: Qt.NoFocus
            }

            PageTab {
                text: qsTr("Sigmoidization")
                focusPolicy: Qt.NoFocus
            }

            PageTab {
                text: qsTr("Color")
                focusPolicy: Qt.NoFocus
            }

            PageTab {
                text: qsTr("Peak detection")
                focusPolicy: Qt.NoFocus
            }

            PageTab {
                text: qsTr("Color mapping")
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
                // General
                C.Section {
                    title: qsTr("Documentation")

                    C.SettingRow {
                        title: qsTr("libplacebo options")
                        description: options_url
                            ? qsTr("The link was copied. Paste it into a web browser to read the guide.")
                            : qsTr("Explains every renderer option on these tabs in detail.")

                        C.Button {
                            id: openwebpage
                            text: qsTr("Open documentation")
                            onClicked: {
                                options_url = Chiaki.openPlaceboOptionsLink()
                            }
                            visible: !options_url
                        }

                        TextField {
                            id: openurl
                            echoMode: Chiaki.settings.streamerMode ? TextInput.Password : TextInput.Normal
                            text: options_url
                            visible: false
                            Layout.preferredWidth: 400
                        }

                        C.Button {
                            id: copyUrl
                            text: qsTr("Copy link again")
                            onClicked: {
                                openurl.selectAll()
                                openurl.copy()
                            }
                            visible: options_url
                        }
                    }
                }

                C.Section {
                    title: qsTr("Backup")
                    description: qsTr("Move these renderer settings between devices or keep a copy.")

                    C.SettingRow {
                        title: qsTr("Export render settings")
                        description: qsTr("Save every value on these tabs to a file.")

                        C.Button {
                            id: exportButton
                            text: qsTr("Export")
                            onClicked: {
                                Chiaki.settings.exportPlaceboSettings();
                            }
                            KeyNavigation.down: importButton
                            KeyNavigation.right: importButton
                        }
                    }

                    C.SettingRow {
                        title: qsTr("Import render settings")
                        description: qsTr("Load values from a file. This replaces the current ones.")

                        C.Button {
                            id: importButton
                            lastInFocusChain: true
                            text: qsTr("Import")
                            onClicked: {
                                Chiaki.settings.importPlaceboSettings();
                            }
                            KeyNavigation.up: exportButton
                            KeyNavigation.left: exportButton
                        }
                    }
                }
            }

            C.SettingsPage {
                // Scaling
                C.Section {
                    title: qsTr("Upscaling")
                    description: qsTr("Used when the stream is smaller than the window.")

                    C.SettingRow {
                        title: qsTr("Upscaler")
                        description: qsTr("Filter that enlarges the picture. Sharper filters cost more GPU time.")
                        modified: Chiaki.settings.placeboUpscaler != 9
                        defaultText: qsTr("EwaLanczosSharp")
                        onReset: Chiaki.settings.placeboUpscaler = 9

                        C.ComboBox {
                            Layout.preferredWidth: 340
                            firstInFocusChain: true
                            model: [qsTr("Custom"), qsTr("Nearest"), qsTr("Bilinear"), qsTr("Oversample"), qsTr("Bicubic"), qsTr("Gaussian"), qsTr("Catmull Rom"), qsTr("Lanczos"), qsTr("EwaLanczos"), qsTr("EwaLanczosSharp"), qsTr("EwaLanczosSharpest"), qsTr("FSR"), qsTr("FSRCNNX x2 8-0-4-1"), qsTr("FSRCNNX x2 16-0-4-1")]
                            currentIndex: Chiaki.settings.placeboUpscaler
                            onActivated: index => Chiaki.settings.placeboUpscaler = index
                        }
                    }

                    C.SettingRow {
                        title: qsTr("Plane upscaler")
                        description: qsTr("Separate filter for the color (chroma) planes. Chosen upscaler reuses the one above.")
                        modified: Chiaki.settings.placeboPlaneUpscaler != 0
                        defaultText: qsTr("Chosen upscaler")
                        onReset: Chiaki.settings.placeboPlaneUpscaler = 0

                        C.ComboBox {
                            Layout.preferredWidth: 340
                            firstInFocusChain: true
                            model: [qsTr("Chosen Upscaler"), qsTr("Nearest"), qsTr("Bilinear"), qsTr("Oversample"), qsTr("Bicubic"), qsTr("Gaussian"), qsTr("Catmull Rom"), qsTr("Lanczos"), qsTr("EwaLanczos"), qsTr("EwaLanczosSharp"), qsTr("EwaLanczosSharpest")]
                            currentIndex: Chiaki.settings.placeboPlaneUpscaler
                            onActivated: index => Chiaki.settings.placeboPlaneUpscaler = index
                        }
                    }
                }

                C.Section {
                    title: qsTr("Downscaling")
                    description: qsTr("Used when the stream is larger than the window.")

                    C.SettingRow {
                        title: qsTr("Downscaler")
                        description: qsTr("Filter that shrinks the picture.")
                        modified: Chiaki.settings.placeboDownscaler != 2
                        defaultText: qsTr("Hermite")
                        onReset: Chiaki.settings.placeboDownscaler = 2

                        C.ComboBox {
                            Layout.preferredWidth: 340
                            firstInFocusChain: true
                            model: [qsTr("Custom"), qsTr("Box"), qsTr("Hermite"), qsTr("Bilinear"), qsTr("Bicubic"), qsTr("Gaussian"), qsTr("Catmull Rom"), qsTr("Mitchell"), qsTr("Lanczos")]
                            currentIndex: Chiaki.settings.placeboDownscaler
                            onActivated: index => Chiaki.settings.placeboDownscaler = index
                        }
                    }

                    C.SettingRow {
                        title: qsTr("Plane downscaler")
                        description: qsTr("Separate filter for the color (chroma) planes. Chosen downscaler reuses the one above.")
                        modified: Chiaki.settings.placeboPlaneDownscaler != 0
                        defaultText: qsTr("Chosen downscaler")
                        onReset: Chiaki.settings.placeboPlaneDownscaler = 0

                        C.ComboBox {
                            Layout.preferredWidth: 340
                            firstInFocusChain: true
                            model: [qsTr("Chosen Downscaler"), qsTr("Box"), qsTr("Hermite"), qsTr("Bilinear"), qsTr("Bicubic"), qsTr("Gaussian"), qsTr("Catmull Rom"), qsTr("Mitchell"), qsTr("Lanczos")]
                            currentIndex: Chiaki.settings.placeboPlaneDownscaler
                            onActivated: index => Chiaki.settings.placeboPlaneDownscaler = index
                        }
                    }
                }

                C.Section {
                    title: qsTr("Edges")

                    C.SettingRow {
                        title: qsTr("Anti-ringing strength")
                        description: qsTr("Reduces halos around sharp edges that some filters add. 0 turns it off.")
                        modified: dialog.differs(Chiaki.settings.placeboAntiringingStrength, 0)
                        defaultText: qsTr("0.00")
                        onReset: Chiaki.settings.placeboAntiringingStrength = 0

                        C.Slider {
                            id: antiringingSlider
                            Layout.preferredWidth: 280
                            from: 0.00
                            to: 1.00
                            stepSize: 0.01
                            value: Chiaki.settings.placeboAntiringingStrength
                            onMoved: Chiaki.settings.placeboAntiringingStrength = value
                        }
                        ValueLabel { text: antiringingSlider.value.toFixed(2) }
                    }
                }
            }

            C.SettingsPage {
                // Deinterlace
                C.Section {
                    title: qsTr("Deinterlacing")
                    description: qsTr("Only matters for interlaced video. Game streams are normally progressive, so this usually stays off.")

                    C.SettingRow {
                        title: qsTr("Deinterlace")
                        description: qsTr("Rebuilds full frames from interlaced fields to remove comb-like lines.")
                        modified: Chiaki.settings.placeboDeinterlaceEnabled
                        defaultText: qsTr("Off")
                        onReset: Chiaki.settings.placeboDeinterlaceEnabled = false

                        C.CheckBox {
                            checked: Chiaki.settings.placeboDeinterlaceEnabled
                            onToggled: Chiaki.settings.placeboDeinterlaceEnabled = checked
                        }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboDeinterlaceEnabled
                        title: qsTr("Preset")
                        modified: Chiaki.settings.placeboDeinterlacePreset != 0
                        defaultText: qsTr("Default")
                        onReset: Chiaki.settings.placeboDeinterlacePreset = 0

                        C.ComboBox {
                            Layout.preferredWidth: 260
                            model: [qsTr("Default")]
                            currentIndex: Chiaki.settings.placeboDeinterlacePreset
                            enabled: Chiaki.settings.placeboDeinterlaceEnabled
                            onActivated: index => Chiaki.settings.placeboDeinterlacePreset = index
                        }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboDeinterlaceEnabled
                        title: qsTr("Algorithm")
                        description: qsTr("Weave and Bob are fastest. Yadif and Bwdif look smoother in motion.")
                        modified: Chiaki.settings.placeboDeinterlaceAlgorithm != 2
                        defaultText: qsTr("Yadif")
                        onReset: Chiaki.settings.placeboDeinterlaceAlgorithm = 2

                        C.ComboBox {
                            Layout.preferredWidth: 260
                            model: [qsTr("Weave"), qsTr("Bob"), qsTr("Yadif"), qsTr("Bwdif")]
                            currentIndex: Chiaki.settings.placeboDeinterlaceAlgorithm
                            enabled: Chiaki.settings.placeboDeinterlaceEnabled
                            onActivated: index => Chiaki.settings.placeboDeinterlaceAlgorithm = index
                        }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboDeinterlaceEnabled
                        title: qsTr("Skip spatial check")
                        description: qsTr("Faster Yadif and Bwdif, with a little more flicker on fine detail.")
                        modified: Chiaki.settings.placeboDeinterlaceSkipSpatial
                        defaultText: qsTr("Off")
                        onReset: Chiaki.settings.placeboDeinterlaceSkipSpatial = false

                        C.CheckBox {
                            checked: Chiaki.settings.placeboDeinterlaceSkipSpatial
                            enabled: Chiaki.settings.placeboDeinterlaceEnabled
                            onToggled: Chiaki.settings.placeboDeinterlaceSkipSpatial = checked
                        }
                    }
                }
            }

            C.SettingsPage {
                // Debanding
                C.Section {
                    title: qsTr("Debanding")

                    C.SettingRow {
                        title: qsTr("Debanding")
                        description: qsTr("Removes color banding in smooth gradients like skies and dark scenes.")
                        modified: !Chiaki.settings.placeboDebandEnabled
                        defaultText: qsTr("On")
                        onReset: Chiaki.settings.placeboDebandEnabled = true

                        C.CheckBox {
                            checked: Chiaki.settings.placeboDebandEnabled
                            onToggled: Chiaki.settings.placeboDebandEnabled = checked
                        }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboDebandEnabled
                        title: qsTr("Deband preset")
                        description: qsTr("Default uses libplacebo's tuned values. Custom uses the values below.")
                        modified: Chiaki.settings.placeboDebandPreset != 0
                        defaultText: qsTr("Custom")
                        onReset: Chiaki.settings.placeboDebandPreset = 0

                        C.ComboBox {
                            Layout.preferredWidth: 260
                            model: [qsTr("Custom"), qsTr("Default")]
                            currentIndex: Chiaki.settings.placeboDebandPreset
                            onActivated: index => Chiaki.settings.placeboDebandPreset = index
                        }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboDebandEnabled && (Chiaki.settings.placeboDebandPreset == 0)
                        title: qsTr("Iterations")
                        description: qsTr("Smoothing passes. More removes more banding but costs GPU time. 0 turns it off.")
                        modified: Chiaki.settings.placeboDebandIterations != 1
                        defaultText: qsTr("1")
                        onReset: Chiaki.settings.placeboDebandIterations = 1

                        C.Slider {
                            id: debandIterationsSlider
                            Layout.preferredWidth: 280
                            from: 0
                            to: 16
                            stepSize: 1
                            value: Chiaki.settings.placeboDebandIterations
                            onMoved: Chiaki.settings.placeboDebandIterations = value
                        }
                        ValueLabel { text: Math.round(debandIterationsSlider.value) }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboDebandEnabled && (Chiaki.settings.placeboDebandPreset == 0)
                        title: qsTr("Threshold")
                        description: qsTr("How big a color step gets smoothed. Higher removes more banding but can blur fine detail.")
                        modified: dialog.differs(Chiaki.settings.placeboDebandThreshold, 3.0)
                        defaultText: qsTr("3.0")
                        onReset: Chiaki.settings.placeboDebandThreshold = 3.0

                        C.Slider {
                            id: debandThresholdSlider
                            Layout.preferredWidth: 280
                            from: 0.0
                            to: 1000.0
                            stepSize: 0.1
                            value: Chiaki.settings.placeboDebandThreshold
                            onMoved: Chiaki.settings.placeboDebandThreshold = value
                        }
                        ValueLabel { text: debandThresholdSlider.value.toFixed(1) }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboDebandEnabled && (Chiaki.settings.placeboDebandPreset == 0)
                        title: qsTr("Radius")
                        description: qsTr("How far around each pixel the filter looks for a gradient.")
                        modified: dialog.differs(Chiaki.settings.placeboDebandRadius, 16.0)
                        defaultText: qsTr("16.0")
                        onReset: Chiaki.settings.placeboDebandRadius = 16.0

                        C.Slider {
                            id: debandRadiusSlider
                            Layout.preferredWidth: 280
                            from: 0.0
                            to: 1000.0
                            stepSize: 0.1
                            value: Chiaki.settings.placeboDebandRadius
                            onMoved: Chiaki.settings.placeboDebandRadius = value
                        }
                        ValueLabel { text: debandRadiusSlider.value.toFixed(1) }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboDebandEnabled && (Chiaki.settings.placeboDebandPreset == 0)
                        title: qsTr("Grain")
                        description: qsTr("Adds fine noise that hides any banding left over.")
                        modified: dialog.differs(Chiaki.settings.placeboDebandGrain, 4.0)
                        defaultText: qsTr("4.0")
                        onReset: Chiaki.settings.placeboDebandGrain = 4.0

                        C.Slider {
                            id: debandGrainSlider
                            Layout.preferredWidth: 280
                            from: 0.0
                            to: 1000.0
                            stepSize: 0.1
                            value: Chiaki.settings.placeboDebandGrain
                            onMoved: Chiaki.settings.placeboDebandGrain = value
                        }
                        ValueLabel { text: debandGrainSlider.value.toFixed(1) }
                    }
                }
            }

            C.SettingsPage {
                // Sigmoidization
                C.Section {
                    title: qsTr("Sigmoidization")

                    C.SettingRow {
                        title: qsTr("Sigmoidization")
                        description: qsTr("Upscales along an S-shaped light curve, which reduces ringing and halos on edges.")
                        modified: !Chiaki.settings.placeboSigmoidEnabled
                        defaultText: qsTr("On")
                        onReset: Chiaki.settings.placeboSigmoidEnabled = true

                        C.CheckBox {
                            checked: Chiaki.settings.placeboSigmoidEnabled
                            onToggled: Chiaki.settings.placeboSigmoidEnabled = checked
                        }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboSigmoidEnabled
                        title: qsTr("Sigmoid preset")
                        description: qsTr("Default uses libplacebo's tuned values. Custom uses the values below.")
                        modified: Chiaki.settings.placeboSigmoidPreset != 0
                        defaultText: qsTr("Custom")
                        onReset: Chiaki.settings.placeboSigmoidPreset = 0

                        C.ComboBox {
                            Layout.preferredWidth: 260
                            model: [qsTr("Custom"), qsTr("Default")]
                            currentIndex: Chiaki.settings.placeboSigmoidPreset
                            onActivated: index => Chiaki.settings.placeboSigmoidPreset = index
                        }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboSigmoidEnabled && (Chiaki.settings.placeboSigmoidPreset == 0)
                        title: qsTr("Sigmoid center")
                        description: qsTr("Brightness where the curve is centered.")
                        modified: dialog.differs(Chiaki.settings.placeboSigmoidCenter, 0.75)
                        defaultText: qsTr("0.75")
                        onReset: Chiaki.settings.placeboSigmoidCenter = 0.75

                        C.Slider {
                            id: sigmoidCenterSlider
                            Layout.preferredWidth: 280
                            from: 0.00
                            to: 1.00
                            stepSize: 0.01
                            value: Chiaki.settings.placeboSigmoidCenter
                            onMoved: Chiaki.settings.placeboSigmoidCenter = value
                        }
                        ValueLabel { text: sigmoidCenterSlider.value.toFixed(2) }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboSigmoidEnabled && (Chiaki.settings.placeboSigmoidPreset == 0)
                        title: qsTr("Sigmoid slope")
                        description: qsTr("Steepness of the curve. Higher reduces ringing more but can soften the picture.")
                        modified: dialog.differs(Chiaki.settings.placeboSigmoidSlope, 6.5)
                        defaultText: qsTr("6.5")
                        onReset: Chiaki.settings.placeboSigmoidSlope = 6.5

                        C.Slider {
                            id: sigmoidSlopeSlider
                            Layout.preferredWidth: 280
                            from: 1.0
                            to: 20.0
                            stepSize: 0.1
                            value: Chiaki.settings.placeboSigmoidSlope
                            onMoved: Chiaki.settings.placeboSigmoidSlope = value
                        }
                        ValueLabel { text: sigmoidSlopeSlider.value.toFixed(1) }
                    }
                }
            }

            C.SettingsPage {
                // Color
                C.Section {
                    title: qsTr("Color adjustment")

                    C.SettingRow {
                        title: qsTr("Color adjustment")
                        description: qsTr("Manual picture controls such as brightness, saturation and white balance.")
                        modified: !Chiaki.settings.placeboColorAdjustmentEnabled
                        defaultText: qsTr("On")
                        onReset: Chiaki.settings.placeboColorAdjustmentEnabled = true

                        C.CheckBox {
                            checked: Chiaki.settings.placeboColorAdjustmentEnabled
                            onToggled: Chiaki.settings.placeboColorAdjustmentEnabled = checked
                        }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboColorAdjustmentEnabled
                        title: qsTr("Color adjustment preset")
                        description: qsTr("Neutral leaves the picture unchanged. Custom uses the values below.")
                        modified: Chiaki.settings.placeboColorAdjustmentPreset != 0
                        defaultText: qsTr("Custom")
                        onReset: Chiaki.settings.placeboColorAdjustmentPreset = 0

                        C.ComboBox {
                            Layout.preferredWidth: 260
                            model: [qsTr("Custom"), qsTr("Neutral")]
                            currentIndex: Chiaki.settings.placeboColorAdjustmentPreset
                            onActivated: index => Chiaki.settings.placeboColorAdjustmentPreset = index
                        }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboColorAdjustmentEnabled && (Chiaki.settings.placeboColorAdjustmentPreset == 0)
                        title: qsTr("Brightness")
                        description: qsTr("Lifts or lowers the whole picture. 0 is unchanged.")
                        modified: dialog.differs(Chiaki.settings.placeboColorAdjustmentBrightness, 0)
                        defaultText: qsTr("0.00")
                        onReset: Chiaki.settings.placeboColorAdjustmentBrightness = 0

                        C.Slider {
                            id: brightnessSlider
                            Layout.preferredWidth: 280
                            from: -1.00
                            to: 1.00
                            stepSize: 0.01
                            value: Chiaki.settings.placeboColorAdjustmentBrightness
                            onMoved: Chiaki.settings.placeboColorAdjustmentBrightness = value
                        }
                        ValueLabel { text: brightnessSlider.value.toFixed(2) }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboColorAdjustmentEnabled && (Chiaki.settings.placeboColorAdjustmentPreset == 0)
                        title: qsTr("Contrast")
                        description: qsTr("Gap between dark and bright areas. 1.0 is unchanged.")
                        modified: dialog.differs(Chiaki.settings.placeboColorAdjustmentContrast, 1.0)
                        defaultText: qsTr("1.0")
                        onReset: Chiaki.settings.placeboColorAdjustmentContrast = 1.0

                        C.Slider {
                            id: contrastSlider
                            Layout.preferredWidth: 280
                            from: 0.0
                            to: 100.0
                            stepSize: 0.1
                            value: Chiaki.settings.placeboColorAdjustmentContrast
                            onMoved: Chiaki.settings.placeboColorAdjustmentContrast = value
                        }
                        ValueLabel { text: contrastSlider.value.toFixed(1) }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboColorAdjustmentEnabled && (Chiaki.settings.placeboColorAdjustmentPreset == 0)
                        title: qsTr("Saturation")
                        description: qsTr("Color intensity. 0 is grayscale, 1.0 is unchanged.")
                        modified: dialog.differs(Chiaki.settings.placeboColorAdjustmentSaturation, 1.0)
                        defaultText: qsTr("1.0")
                        onReset: Chiaki.settings.placeboColorAdjustmentSaturation = 1.0

                        C.Slider {
                            id: saturationSlider
                            Layout.preferredWidth: 280
                            from: 0.0
                            to: 100.0
                            stepSize: 0.1
                            value: Chiaki.settings.placeboColorAdjustmentSaturation
                            onMoved: Chiaki.settings.placeboColorAdjustmentSaturation = value
                        }
                        ValueLabel { text: saturationSlider.value.toFixed(1) }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboColorAdjustmentEnabled && (Chiaki.settings.placeboColorAdjustmentPreset == 0)
                        title: qsTr("Hue")
                        description: qsTr("Rotates every color around the color wheel, in radians. 0 is unchanged.")
                        modified: dialog.differs(Chiaki.settings.placeboColorAdjustmentHue, 0)
                        defaultText: qsTr("0.00")
                        onReset: Chiaki.settings.placeboColorAdjustmentHue = 0

                        C.Slider {
                            id: hueSlider
                            Layout.preferredWidth: 280
                            from: 0.00
                            to: 6.28
                            stepSize: 0.01
                            value: Chiaki.settings.placeboColorAdjustmentHue
                            onMoved: Chiaki.settings.placeboColorAdjustmentHue = value
                        }
                        ValueLabel { text: hueSlider.value.toFixed(2) }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboColorAdjustmentEnabled && (Chiaki.settings.placeboColorAdjustmentPreset == 0)
                        title: qsTr("Gamma")
                        description: qsTr("Brightens or darkens midtones without moving black and white. 1.0 is unchanged.")
                        modified: dialog.differs(Chiaki.settings.placeboColorAdjustmentGamma, 1.0)
                        defaultText: qsTr("1.0")
                        onReset: Chiaki.settings.placeboColorAdjustmentGamma = 1.0

                        C.Slider {
                            id: gammaSlider
                            Layout.preferredWidth: 280
                            from: 0.0
                            to: 100.0
                            stepSize: 0.1
                            value: Chiaki.settings.placeboColorAdjustmentGamma
                            onMoved: Chiaki.settings.placeboColorAdjustmentGamma = value
                        }
                        ValueLabel { text: gammaSlider.value.toFixed(1) }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboColorAdjustmentEnabled && (Chiaki.settings.placeboColorAdjustmentPreset == 0)
                        title: qsTr("Temperature")
                        description: qsTr("White balance relative to 6500 K. Below 0 is warmer, above 0 is cooler.")
                        modified: dialog.differs(Chiaki.settings.placeboColorAdjustmentTemperature, 0)
                        defaultText: qsTr("0.000")
                        onReset: Chiaki.settings.placeboColorAdjustmentTemperature = 0

                        C.Slider {
                            id: temperatureSlider
                            Layout.preferredWidth: 280
                            from: -1.143
                            to: 5.286
                            stepSize: 0.001
                            value: Chiaki.settings.placeboColorAdjustmentTemperature
                            onMoved: Chiaki.settings.placeboColorAdjustmentTemperature = value
                        }
                        ValueLabel { text: temperatureSlider.value.toFixed(3) }
                    }
                }
            }

            C.SettingsPage {
                // Peak Detection
                C.Section {
                    title: qsTr("HDR peak detection")

                    C.SettingRow {
                        title: qsTr("Peak detection")
                        description: qsTr("Measures how bright each HDR frame really is, so highlights are tone-mapped without clipping or dimming.")
                        modified: !Chiaki.settings.placeboPeakDetectionEnabled
                        defaultText: qsTr("On")
                        onReset: Chiaki.settings.placeboPeakDetectionEnabled = true

                        C.CheckBox {
                            checked: Chiaki.settings.placeboPeakDetectionEnabled
                            onToggled: Chiaki.settings.placeboPeakDetectionEnabled = checked
                        }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboPeakDetectionEnabled
                        title: qsTr("Peak detection preset")
                        description: qsTr("Default and High Quality use libplacebo's tuned values. Custom uses the values below.")
                        modified: Chiaki.settings.placeboPeakDetectionPreset != 0
                        defaultText: qsTr("Custom")
                        onReset: Chiaki.settings.placeboPeakDetectionPreset = 0

                        C.ComboBox {
                            Layout.preferredWidth: 260
                            model: [qsTr("Custom"), qsTr("Default"), qsTr("High Quality")]
                            currentIndex: Chiaki.settings.placeboPeakDetectionPreset
                            onActivated: index => Chiaki.settings.placeboPeakDetectionPreset = index
                        }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboPeakDetectionEnabled && (Chiaki.settings.placeboPeakDetectionPreset == 0)
                        title: qsTr("Peak smoothing period")
                        description: qsTr("Frames used to average brightness. Higher is steadier, lower reacts faster.")
                        modified: dialog.differs(Chiaki.settings.placeboPeakDetectionPeakSmoothingPeriod, 20.0)
                        defaultText: qsTr("20.0")
                        onReset: Chiaki.settings.placeboPeakDetectionPeakSmoothingPeriod = 20.0

                        C.Slider {
                            id: smoothingPeriodSlider
                            Layout.preferredWidth: 280
                            from: 0.0
                            to: 1000.0
                            stepSize: 0.1
                            value: Chiaki.settings.placeboPeakDetectionPeakSmoothingPeriod
                            onMoved: Chiaki.settings.placeboPeakDetectionPeakSmoothingPeriod = value
                        }
                        ValueLabel { text: smoothingPeriodSlider.value.toFixed(1) }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboPeakDetectionEnabled && (Chiaki.settings.placeboPeakDetectionPreset == 0)
                        title: qsTr("Scene threshold low")
                        description: qsTr("Brightness change where smoothing starts to speed up for a new scene.")
                        modified: dialog.differs(Chiaki.settings.placeboPeakDetectionSceneThresholdLow, 1.0)
                        defaultText: qsTr("1.0")
                        onReset: Chiaki.settings.placeboPeakDetectionSceneThresholdLow = 1.0

                        C.Slider {
                            id: sceneLowSlider
                            Layout.preferredWidth: 280
                            from: 0.0
                            to: 100.0
                            stepSize: 0.1
                            value: Chiaki.settings.placeboPeakDetectionSceneThresholdLow
                            onMoved: Chiaki.settings.placeboPeakDetectionSceneThresholdLow = value
                        }
                        ValueLabel { text: sceneLowSlider.value.toFixed(1) }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboPeakDetectionEnabled && (Chiaki.settings.placeboPeakDetectionPreset == 0)
                        title: qsTr("Scene threshold high")
                        description: qsTr("Brightness change treated as a scene cut, which resets smoothing at once.")
                        modified: dialog.differs(Chiaki.settings.placeboPeakDetectionSceneThresholdHigh, 3.0)
                        defaultText: qsTr("3.0")
                        onReset: Chiaki.settings.placeboPeakDetectionSceneThresholdHigh = 3.0

                        C.Slider {
                            id: sceneHighSlider
                            Layout.preferredWidth: 280
                            from: 0.0
                            to: 100.0
                            stepSize: 0.1
                            value: Chiaki.settings.placeboPeakDetectionSceneThresholdHigh
                            onMoved: Chiaki.settings.placeboPeakDetectionSceneThresholdHigh = value
                        }
                        ValueLabel { text: sceneHighSlider.value.toFixed(1) }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboPeakDetectionEnabled && (Chiaki.settings.placeboPeakDetectionPreset == 0)
                        title: qsTr("Peak percentile")
                        description: qsTr("Ignores the brightest specks when measuring. 100 uses the true peak.")
                        modified: dialog.differs(Chiaki.settings.placeboPeakDetectionPeakPercentile, 100.0)
                        defaultText: qsTr("100.000")
                        onReset: Chiaki.settings.placeboPeakDetectionPeakPercentile = 100.0

                        C.Slider {
                            id: peakPercentileSlider
                            Layout.preferredWidth: 280
                            from: 0.0
                            to: 100.0
                            stepSize: 0.001
                            value: Chiaki.settings.placeboPeakDetectionPeakPercentile
                            onMoved: Chiaki.settings.placeboPeakDetectionPeakPercentile = value
                        }
                        ValueLabel { text: peakPercentileSlider.value.toFixed(3) }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboPeakDetectionEnabled && (Chiaki.settings.placeboPeakDetectionPreset == 0)
                        title: qsTr("Black cutoff")
                        description: qsTr("Ignores near-black pixels, so black bars don't skew the measurement.")
                        modified: dialog.differs(Chiaki.settings.placeboPeakDetectionBlackCutoff, 1.0)
                        defaultText: qsTr("1.0")
                        onReset: Chiaki.settings.placeboPeakDetectionBlackCutoff = 1.0

                        C.Slider {
                            id: blackCutoffSlider
                            Layout.preferredWidth: 280
                            from: 0.0
                            to: 100.0
                            stepSize: 0.1
                            value: Chiaki.settings.placeboPeakDetectionBlackCutoff
                            onMoved: Chiaki.settings.placeboPeakDetectionBlackCutoff = value
                        }
                        ValueLabel { text: blackCutoffSlider.value.toFixed(1) }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboPeakDetectionEnabled && (Chiaki.settings.placeboPeakDetectionPreset == 0)
                        title: qsTr("Allow delayed peak")
                        description: qsTr("Lets the measurement lag one frame behind, which can improve performance.")
                        modified: Chiaki.settings.placeboPeakDetectionAllowDelayedPeak
                        defaultText: qsTr("Off")
                        onReset: Chiaki.settings.placeboPeakDetectionAllowDelayedPeak = false

                        C.CheckBox {
                            checked: Chiaki.settings.placeboPeakDetectionAllowDelayedPeak
                            onToggled: Chiaki.settings.placeboPeakDetectionAllowDelayedPeak = checked
                        }
                    }
                }
            }

            C.SettingsPage {
                // Color Mapping
                C.Section {
                    title: qsTr("Color mapping")

                    C.SettingRow {
                        title: qsTr("Color mapping")
                        description: qsTr("Fits the stream's colors and HDR brightness to what this display can show.")
                        modified: !Chiaki.settings.placeboColorMappingEnabled
                        defaultText: qsTr("On")
                        onReset: Chiaki.settings.placeboColorMappingEnabled = true

                        C.CheckBox {
                            checked: Chiaki.settings.placeboColorMappingEnabled
                            onToggled: Chiaki.settings.placeboColorMappingEnabled = checked
                        }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboColorMappingEnabled
                        title: qsTr("Color mapping preset")
                        description: qsTr("Default and High Quality use libplacebo's tuned values. Custom uses your gamut and tone-mapping settings.")
                        modified: Chiaki.settings.placeboColorMappingPreset != 0
                        defaultText: qsTr("Custom")
                        onReset: Chiaki.settings.placeboColorMappingPreset = 0

                        C.ComboBox {
                            Layout.preferredWidth: 260
                            model: [qsTr("Custom"), qsTr("Default"), qsTr("High Quality")]
                            currentIndex: Chiaki.settings.placeboColorMappingPreset
                            onActivated: index => Chiaki.settings.placeboColorMappingPreset = index
                        }
                    }

                    SubRow {
                        visible: Chiaki.settings.placeboColorMappingEnabled && Chiaki.settings.placeboColorMappingPreset == 0
                        title: qsTr("Gamut and tone mapping")
                        description: qsTr("Tune how out-of-range colors and HDR highlights are handled.")

                        C.Button {
                            text: qsTr("Open")
                            onClicked: root.showPlaceboColorMappingDialog()
                        }
                    }
                }
            }
        }
    }
}
