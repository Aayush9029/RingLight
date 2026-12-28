import SwiftUI

struct DisplayTile: View {
    let model: LightModel
    let open: () -> Void

    var body: some View {
        Button(action: open) {
            TileLabel(title: "Display", detail: detail) {
                Image(systemName: model.settings.target == .all ? "display.2" : "display")
                    .font(.system(size: 14, weight: .medium))
            }
        }
        .buttonStyle(TileButtonStyle())
        .accessibilityHint("Shows the displays")
    }

    private var detail: Text {
        guard case let .one(_, name) = model.settings.target else { return Text("All") }
        return model.settings.targets(in: model.displays).isEmpty ? Text("Not Connected") : Text(verbatim: name)
    }
}
