import AppKit

/// Keeps one light window on each lit display.
final class LightOverlay {
    private var windows: [String: LightWindow] = [:]

    func show(_ settings: LightSettings, on displays: [Display]) {
        let connected = Set(Display.connected().map(\.id))
        for (id, window) in windows where !displays.contains(where: { $0.id == id }) {
            if connected.contains(id) {
                window.dismiss { [weak self] in
                    if self?.windows[id] === window { self?.windows[id] = nil }
                }
            } else {
                // macOS moves the windows of a removed display to another one, so do not fade there.
                window.remove()
                windows[id] = nil
            }
        }
        for display in displays {
            guard let screen = display.screen else { continue }
            let window = windows[display.id] ?? LightWindow()
            windows[display.id] = window
            window.show(settings, on: screen)
        }
    }
}
