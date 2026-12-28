import SwiftUI

struct LightTile: View {
    let isOn: Bool
    /// The light is on, but its display is not connected.
    let isWaiting: Bool
    let onChange: (Bool) -> Void

    var body: some View {
        Toggle(isOn: Binding(get: { isOn }, set: { onChange($0) })) {
            TileLabel(title: "Ring Light", detail: detail, isActive: isOn) {
                Image(isOn ? .menuBarOn : .menuBarOff)
            }
        }
        .toggleStyle(TileToggleStyle())
    }

    private var detail: Text {
        if !isOn { return Text("Off") }
        return isWaiting ? Text("Waiting") : Text("On")
    }
}

private struct TileToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button { configuration.isOn.toggle() } label: { configuration.label }
            .buttonStyle(TileButtonStyle())
    }
}
