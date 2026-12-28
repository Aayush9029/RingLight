import SwiftUI

struct QuitButtonStyle: ButtonStyle {
    @State private var isHovering = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12))
            .foregroundStyle(isHovering ? .white : ControlMetrics.detail)
            .padding(.horizontal, 10)
            .frame(height: 24)
            .opacity(configuration.isPressed ? 0.6 : 1)
            .contentShape(.capsule)
            .onHover { isHovering = $0 }
    }
}
