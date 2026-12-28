import SwiftUI

/// The round symbol and two lines of text of a Control Center tile.
struct TileLabel<Icon: View>: View {
    let title: LocalizedStringKey
    let detail: Text
    var isActive = false
    @ViewBuilder let icon: Icon

    var body: some View {
        HStack(spacing: 6) {
            icon
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(isActive ? AnyShapeStyle(ControlMetrics.active) : AnyShapeStyle(.primary))
                .frame(width: ControlMetrics.disk, height: ControlMetrics.disk)
                .background(isActive ? AnyShapeStyle(.white) : AnyShapeStyle(.white.opacity(0.2)), in: .circle)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).fontWeight(.semibold).lineLimit(1)
                detail.font(.system(size: 12)).foregroundStyle(ControlMetrics.detail).lineLimit(2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(.system(size: 13))
        .padding(.horizontal, ControlMetrics.inset)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(.rect(cornerRadius: ControlMetrics.unit / 2))
    }
}

struct TileButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.6 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
