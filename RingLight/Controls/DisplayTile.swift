import SwiftUI

struct DisplayTile: View {
    let model: LightModel
    let open: () -> Void

    var body: some View {
        Button(action: open) {
            TileLabel(title: "Display", detail: detail) {
                Image(systemName: model.settings.selectedDisplays.count == 1 ? "display" : "display.2")
                    .font(.system(size: 14, weight: .medium))
            }
        }
        .buttonStyle(TileButtonStyle())
        .accessibilityHint("Shows the displays")
    }

    private var detail: Text {
        let count = model.settings.selectedDisplays.count
        guard count > 0 else { return Text("All") }
        let connected = model.settings.targets(in: model.displays)
        guard let first = connected.first else { return Text("Not Connected") }
        if count == 1 { return Text(verbatim: first.name) }
        if connected.count < count { return Text("\(connected.count) of \(count) connected") }
        return Text("\(count) selected")
    }
}
