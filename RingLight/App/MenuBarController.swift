import AppKit

/// Owns the menu bar item, and opens and closes the controls below it.
final class MenuBarController: NSObject {
    private let model: LightModel
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private var panel: ControlPanel?
    private var observers: [Any] = []
    private var closedAt = 0.0

    init(model: LightModel) {
        self.model = model
        super.init()
        item.autosaveName = "RingLight"
        item.button?.setAccessibilityLabel("RingLight")
        if #available(macOS 27.0, *), SystemFeatures.menuBarSessions {
            item.expandedInterfaceDelegate = self
        } else {
            item.button?.target = self
            item.button?.action = #selector(itemPressed)
            item.button?.sendAction(on: [.leftMouseDown, .rightMouseDown])
        }
    }

    func refreshIcon() {
        let isLit = !model.litDisplays.isEmpty
        let icon = NSImage(resource: isLit ? .menuBarOn : .menuBarOff)
        // At this size the ring is as tall as the Control Center symbol.
        icon.size = NSSize(width: 16, height: 16)
        item.button?.image = icon
        item.button?.setAccessibilityValue(isLit ? String(localized: "On") : String(localized: "Off"))
    }

    func open() {
        guard panel == nil, let screen = clickedScreen, let button = item.button else { return }
        let itemWindow = button.window
        let itemFrame = itemWindow?.screen == screen ? itemWindow?.frame : nil
        let panel = ControlPanel(model: model, close: { [weak self] in self?.close() })
        self.panel = panel
        panel.show(on: screen, below: itemFrame?.midX ?? NSEvent.mouseLocation.x)
        observeOutsideClicks()
        if !SystemFeatures.menuBarSessions {
            Task { [weak self] in
                // The button clears its highlight when the mouse button goes up.
                repeat { try? await Task.sleep(for: .milliseconds(20)) } while NSEvent.pressedMouseButtons != 0
                if self?.panel === panel { button.highlight(true) }
            }
        }
    }

    func close() {
        if #available(macOS 27.0, *), let session = item.expandedInterfaceSession {
            session.cancel()
        }
        hide()
    }

    private func hide() {
        guard let panel else { return }
        self.panel = nil
        closedAt = ProcessInfo.processInfo.systemUptime
        observers.forEach(NSEvent.removeMonitor)
        observers = []
        NSWorkspace.shared.notificationCenter.removeObserver(self)
        panel.hide()
        if !SystemFeatures.menuBarSessions { item.button?.highlight(false) }
    }

    @objc private func itemPressed() {
        if panel != nil {
            close()
        } else if ProcessInfo.processInfo.systemUptime - closedAt > 0.2 {
            // The outside-click monitor can close the panel before the same click arrives here.
            open()
        }
    }

    @objc private func spaceChanged() {
        close()
    }

    private var clickedScreen: NSScreen? {
        NSScreen.screens.first { $0.frame.contains(NSEvent.mouseLocation) && NSEvent.mouseLocation.y > $0.frame.maxY - 60 }
            ?? item.button?.window?.screen
            ?? NSScreen.main
    }

    private func observeOutsideClicks() {
        let monitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown]) { [weak self] _ in
            self?.close()
        }
        observers = [monitor].compactMap(\.self)
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(spaceChanged),
            name: NSWorkspace.activeSpaceDidChangeNotification,
            object: nil
        )
    }
}

@available(macOS 27.0, *)
extension MenuBarController: NSStatusItemExpandedInterfaceDelegate {
    func statusItem(_: NSStatusItem, didBegin _: NSStatusItemExpandedInterfaceSession) {
        open()
    }

    func statusItemDidEndExpandedInterfaceSession(_: NSStatusItem, animated _: Bool) {
        hide()
    }
}
