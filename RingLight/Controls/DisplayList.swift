import SwiftUI

struct DisplayList: View {
    let model: LightModel
    let back: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Button(action: back) {
                HStack {
                    Text("Display").fontWeight(.semibold)
                    Spacer()
                    Image(systemName: "chevron.up").font(.system(size: 11, weight: .bold)).foregroundStyle(ControlMetrics.detail)
                }
                .padding(.horizontal, 6)
                .frame(height: 28)
                .contentShape(.rect)
            }
            .buttonStyle(TileButtonStyle())
            .accessibilityHint("Shows all controls")
            row(Text("All Displays"), symbol: "display.2", target: .all)
            ForEach(model.displays) { display in
                row(Text(verbatim: display.name), symbol: "display", target: .one(id: display.id, name: display.name))
            }
        }
        .font(.system(size: 13))
        .padding(.horizontal, 10)
        .padding(.top, 6)
        .padding(.bottom, 10)
    }

    private func row(_ name: Text, symbol: String, target: LightSettings.Target) -> some View {
        let isSelected = model.settings.target.id == target.id
        return Button {
            model.settings.target = target
            back()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: symbol)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(isSelected ? AnyShapeStyle(ControlMetrics.active) : AnyShapeStyle(.primary))
                    .frame(width: 26, height: 26)
                    .background(isSelected ? AnyShapeStyle(.white) : AnyShapeStyle(.white.opacity(0.2)), in: .circle)
                name.lineLimit(1)
                Spacer(minLength: 0)
            }
        }
        .buttonStyle(RowButtonStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private extension LightSettings.Target {
    var id: String? {
        if case let .one(id, _) = self { id } else { nil }
    }
}

private struct RowButtonStyle: ButtonStyle {
    @State private var isHovering = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 6)
            .frame(height: 34)
            .background(.primary.opacity(configuration.isPressed ? 0.16 : isHovering ? 0.08 : 0), in: .rect(cornerRadius: 12))
            .contentShape(.rect(cornerRadius: 12))
            .onHover { isHovering = $0 }
    }
}
