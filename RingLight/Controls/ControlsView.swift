import SwiftUI

struct ControlsView: View {
    let model: LightModel
    let close: () -> Void

    @State private var isChoosingDisplay = false
    @Namespace private var glass
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GlassGroup {
            VStack(spacing: ControlMetrics.gap) {
                if isChoosingDisplay {
                    DisplayList(model: model, back: showControls)
                        .tile(cornerRadius: ControlMetrics.sliderRadius, id: "display", in: glass)
                        .transition(.opacity)
                } else {
                    controls.transition(.opacity)
                }
            }
            .frame(width: ControlMetrics.gridWidth)
        }
        // Reusing the glass container leaves the old hit regions over the returning controls.
        .id(isChoosingDisplay)
        .frame(height: ControlMetrics.unit * 4 + ControlMetrics.gap * 4 + 28, alignment: .top)
        .padding(.top, ControlMetrics.topMargin)
        .padding([.horizontal, .bottom], ControlMetrics.sideMargin)
        .background { Color.clear.contentShape(.rect).onTapGesture(perform: close) }
    }

    @ViewBuilder private var controls: some View {
        HStack(spacing: ControlMetrics.gap) {
            LightTile(isOn: model.settings.isOn, isWaiting: model.litDisplays.isEmpty) { model.settings.isOn = $0 }
                .tile(cornerRadius: ControlMetrics.unit / 2, id: "light", in: glass)
            if model.offersDisplayChoice {
                DisplayTile(model: model, open: showDisplays)
                    .tile(cornerRadius: ControlMetrics.unit / 2, id: "display", in: glass)
            }
        }
        .frame(height: ControlMetrics.unit)
        sliders
        Button("Quit RingLight") { NSApp.terminate(nil) }
            .buttonStyle(QuitButtonStyle())
            .keyboardShortcut("q")
            .tile(cornerRadius: 12, id: "quit", in: glass)
            .padding(.top, 4)
    }

    @ViewBuilder private var sliders: some View {
        let settings = model.settings
        SliderTile(
            title: "Brightness",
            value: settings.brightness,
            range: LightSettings.brightnessRange,
            valueText: settings.brightness.formatted(.percent.precision(.fractionLength(0))),
            isActive: settings.isOn
        ) { value in
            model.adjust { $0.brightness = value }
        } low: {
            Image(systemName: "sun.min.fill")
        } high: {
            Image(systemName: "sun.max.fill")
        }
        .tile(cornerRadius: ControlMetrics.sliderRadius, id: "brightness", in: glass)

        SliderTile(
            title: "Warmth",
            value: settings.warmth,
            range: 0...1,
            valueText: "\(Int((settings.temperature / 50).rounded() * 50)) K",
            isActive: settings.isOn
        ) { value in
            model.adjust { $0.warmth = value }
        } low: {
            Image(systemName: "circle.fill").foregroundStyle(Color(LightColor(temperature: 9000)))
        } high: {
            Image(systemName: "circle.fill").foregroundStyle(Color(LightColor(temperature: 2800)))
        }
        .tile(cornerRadius: ControlMetrics.sliderRadius, id: "warmth", in: glass)

        SliderTile(
            title: "Size",
            value: settings.width,
            range: LightSettings.widthRange,
            valueText: "\(Int(settings.width.rounded())) pt",
            isActive: settings.isOn
        ) { value in
            model.adjust { $0.width = value }
        } low: {
            Image(systemName: "circle").fontWeight(.light)
        } high: {
            Image(systemName: "circle").fontWeight(.black)
        }
        .tile(cornerRadius: ControlMetrics.sliderRadius, id: "size", in: glass)
    }

    private func showDisplays() {
        withAnimation(animation) { isChoosingDisplay = true }
    }

    private func showControls() {
        withAnimation(animation) { isChoosingDisplay = false }
    }

    private var animation: Animation {
        reduceMotion ? .easeOut(duration: 0.15) : .spring(duration: 0.32, bounce: 0.12)
    }
}

private extension Color {
    init(_ light: LightColor) {
        self.init(.sRGBLinear, red: light.red, green: light.green, blue: light.blue)
    }
}
