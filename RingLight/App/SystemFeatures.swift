import Foundation

/// The parts of the app that depend on the macOS version.
/// A debug build with `-ringLight:forceFallback YES` shows on a new Mac what macOS 14 shows.
enum SystemFeatures {
    static let glass: Bool = {
        if #available(macOS 26.0, *) { return !forcesFallback }
        return false
    }()

    static let menuBarSessions: Bool = {
        if #available(macOS 27.0, *) { return !forcesFallback }
        return false
    }()

    #if DEBUG
    private static let forcesFallback = UserDefaults.standard.bool(forKey: "ringLight:forceFallback")
    #else
    private static let forcesFallback = false
    #endif
}
