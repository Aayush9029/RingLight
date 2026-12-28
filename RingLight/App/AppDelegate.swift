import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let model = LightModel()
    private let overlay = LightOverlay()
    private var menuBar: MenuBarController?

    func applicationDidFinishLaunching(_: Notification) {
        let menuBar = MenuBarController(model: model)
        self.menuBar = menuBar
        model.onChange = { [model, overlay] in
            overlay.show(model.settings, on: model.litDisplays)
            menuBar.refreshIcon()
        }
        model.onChange()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screensChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }

    func applicationShouldHandleReopen(_: NSApplication, hasVisibleWindows _: Bool) -> Bool {
        menuBar?.open()
        return false
    }

    @objc private func screensChanged() {
        let displays = Display.connected()
        // The light itself causes this notification on HDR displays, when their peak brightness changes.
        if displays != model.displays {
            model.displays = displays
            menuBar?.close()
        }
        model.onChange()
    }
}
