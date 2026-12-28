import SwiftUI

struct SliderTile<Low: View, High: View>: View {
    let title: LocalizedStringKey
    let value: Double
    let range: ClosedRange<Double>
    let valueText: String
    let isActive: Bool
    let onChange: (Double) -> Void
    @ViewBuilder let low: Low
    @ViewBuilder let high: High

    @State private var isHovering = false
    @State private var isEditing = false

    private var showsDetail: Bool { isHovering || isEditing }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(title).fontWeight(.semibold)
                Spacer()
                Text(valueText)
                    .monospacedDigit()
                    .foregroundStyle(ControlMetrics.detail)
                    .opacity(showsDetail ? 1 : 0)
            }
            .font(.system(size: 13))
            .accessibilityHidden(true)
            HStack(spacing: 6) {
                low.frame(width: 16).accessibilityHidden(true)
                Slider(value: Binding(get: { value }, set: { onChange($0) }), in: range) { isEditing = $0 }
                    .labelsHidden()
                    .controlSize(.small)
                    .tint(.white)
                    .thumb(isVisible: showsDetail)
                    .accessibilityLabel(Text(title))
                    .accessibilityValue(valueText)
                high.frame(width: 18).accessibilityHidden(true)
            }
            .font(.system(size: 13))
            .frame(height: 20)
            .opacity(isActive ? 1 : 0.65)
        }
        .padding(.horizontal, 16)
        .frame(height: ControlMetrics.unit)
        .contentShape(.rect)
        .onHover { isHovering = $0 }
        .animation(.easeOut(duration: 0.2), value: showsDetail)
        .animation(.easeOut(duration: 0.2), value: isActive)
    }
}

private extension View {
    @ViewBuilder func thumb(isVisible: Bool) -> some View {
        if #available(macOS 26.0, *), SystemFeatures.glass {
            sliderThumbVisibility(isVisible ? .visible : .hidden)
        } else {
            self
        }
    }
}
