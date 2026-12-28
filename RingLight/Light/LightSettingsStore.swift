import Foundation

struct LightSettingsStore {
    /// The names match version 1.0, so an update keeps the light as it was.
    enum Key {
        static let isOn = "ringLight:isEnabled"
        static let brightness = "ringLight:intensity"
        static let temperature = "ringLight:temperature"
        static let width = "ringLight:width"
        static let displayID = "ringLight:displayUUID"
        static let displayName = "ringLight:displayName"
        static let legacyDisplayID = "ringLight:selectedDisplayID"
    }

    var defaults = UserDefaults.standard

    func load(displays: [Display]) -> LightSettings {
        var settings = LightSettings()
        settings.isOn = defaults.bool(forKey: Key.isOn)
        settings.brightness = number(Key.brightness, in: LightSettings.brightnessRange) ?? settings.brightness
        settings.temperature = number(Key.temperature, in: LightSettings.temperatureRange) ?? settings.temperature
        settings.width = number(Key.width, in: LightSettings.widthRange) ?? settings.width
        if let id = defaults.string(forKey: Key.displayID) {
            settings.target = .one(id: id, name: defaults.string(forKey: Key.displayName) ?? "")
        } else if let display = displays.first(where: { Int($0.directID) == defaults.integer(forKey: Key.legacyDisplayID) }) {
            settings.target = .one(id: display.id, name: display.name)
        }
        return settings
    }

    func save(_ settings: LightSettings) {
        defaults.set(settings.isOn, forKey: Key.isOn)
        defaults.set(settings.brightness, forKey: Key.brightness)
        defaults.set(settings.temperature, forKey: Key.temperature)
        defaults.set(settings.width, forKey: Key.width)
        defaults.removeObject(forKey: Key.legacyDisplayID)
        switch settings.target {
        case .all:
            defaults.removeObject(forKey: Key.displayID)
            defaults.removeObject(forKey: Key.displayName)
        case let .one(id, name):
            defaults.set(id, forKey: Key.displayID)
            defaults.set(name, forKey: Key.displayName)
        }
    }

    private func number(_ key: String, in range: ClosedRange<Double>) -> Double? {
        guard let value = (defaults.object(forKey: key) as? NSNumber)?.doubleValue, value.isFinite else { return nil }
        return value.clamped(to: range)
    }
}
