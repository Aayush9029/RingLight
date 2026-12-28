import AppKit

struct Display: Identifiable, Equatable {
    /// Stays the same across restarts and cable changes. `CGDirectDisplayID` does not.
    let id: String
    let directID: CGDirectDisplayID
    let name: String
    var frame = CGRect.zero

    static func connected() -> [Display] {
        NSScreen.screens.compactMap { screen in
            guard let directID = screen.directDisplayID,
                  let uuid = CGDisplayCreateUUIDFromDisplayID(directID)?.takeRetainedValue(),
                  let id = CFUUIDCreateString(nil, uuid) as String?
            else { return nil }
            return Display(id: id, directID: directID, name: screen.localizedName, frame: screen.frame)
        }
    }

    var screen: NSScreen? {
        NSScreen.screens.first { $0.directDisplayID == directID }
    }
}

extension NSScreen {
    var directDisplayID: CGDirectDisplayID? {
        (deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value
    }

    /// The part of the display below the menu bar and the camera housing.
    var lightFrame: CGRect {
        let hidesMenuBar = UserDefaults.standard.bool(forKey: "_HIHideMenuBar")
        return Display.lightFrame(
            frame: frame, visibleFrame: visibleFrame, safeTop: safeAreaInsets.top,
            menuBarHeight: hidesMenuBar ? 0 : NSStatusBar.system.thickness
        )
    }
}

extension Display {
    static func lightFrame(frame: CGRect, visibleFrame: CGRect, safeTop: CGFloat, menuBarHeight: CGFloat) -> CGRect {
        // An inactive screen may report no menu bar inset. Prefer its own measurement when available.
        let inset = frame.maxY - visibleFrame.maxY
        let menuBar = menuBarHeight > 0 && inset > 0 ? inset : menuBarHeight
        var area = frame
        area.size.height -= max(menuBar, safeTop)
        return area
    }
}
