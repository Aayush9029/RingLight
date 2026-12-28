import SwiftUI

struct DisplayList: View {
    let model: LightModel
    let back: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Button(action: back) {
                HStack {
                    Text("Displays").fontWeight(.semibold)
                    Spacer()
                    Image(systemName: "chevron.up")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(ControlMetrics.detail)
                }
                .padding(.horizontal, 6)
                .frame(height: 28)
                .contentShape(.rect)
            }
            .buttonStyle(TileButtonStyle())
            .accessibilityHint("Shows all controls")
            row(Text("All Displays"), symbol: "display.2", selected: model.settings.selectedDisplays.isEmpty) {
                model.settings.selectedDisplays.removeAll()
            }
            ViewThatFits(in: .vertical) {
                screens.fixedSize(horizontal: false, vertical: true)
                ScrollView { screens }
            }
        }
        .font(.system(size: 13))
        .padding(.horizontal, 10)
        .padding(.vertical, 10)
    }

    private var screens: some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(model.displays) { display in
                row(Text(verbatim: display.name), symbol: "display", selected: model.settings.selectedDisplays[display.id] != nil) {
                    model.settings.toggle(display)
                }
            }
            ForEach(model.disconnectedIDs, id: \.self) { id in
                let name = model.settings.selectedDisplays[id] ?? ""
                row(Text(verbatim: name.isEmpty ? "Display" : name), symbol: "display", selected: true, offline: true) {
                    model.settings.selectedDisplays[id] = nil
                }
            }
        }
    }

    private func row(_ name: Text, symbol: String, selected: Bool, offline: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 9) {
                Image(systemName: symbol)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(selected ? AnyShapeStyle(ControlMetrics.active) : AnyShapeStyle(.primary))
                    .frame(width: 26, height: 26)
                    .background(selected ? AnyShapeStyle(.white) : AnyShapeStyle(.white.opacity(0.2)), in: .circle)
                    .accessibilityHidden(true)
                name.lineLimit(1)
                Spacer(minLength: 0)
                if offline { Text("Offline").foregroundStyle(ControlMetrics.detail) }
                if selected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .semibold))
                        .accessibilityHidden(true)
                }
            }
            .padding(.leading, 6)
            .padding(.trailing, 10)
            .frame(height: 34)
            .contentShape(.rect)
        }
        .buttonStyle(RowButtonStyle())
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

private struct RowButtonStyle: ButtonStyle {
    @State private var isHovering = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(.primary.opacity(configuration.isPressed ? 0.16 : isHovering ? 0.08 : 0), in: .rect(cornerRadius: 12))
            .contentShape(.rect(cornerRadius: 12))
            .onHover { isHovering = $0 }
    }
}
