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
        // `visibleFrame` leaves out the menu bar of a display that is not active, so ask for its height too.
        let menuBar = hidesMenuBar ? 0 : max(frame.maxY - visibleFrame.maxY, NSStatusBar.system.thickness)
        var area = frame
        area.size.height -= max(menuBar, safeAreaInsets.top)
        return area
    }
}
