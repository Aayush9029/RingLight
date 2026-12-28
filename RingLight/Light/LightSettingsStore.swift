import Foundation

struct LightSettingsStore {
    /// The names match version 1.0, so an update keeps the light as it was.
    enum Key {
        static let isOn = "ringLight:isEnabled"
        static let brightness = "ringLight:intensity"
        static let temperature = "ringLight:temperature"
        static let width = "ringLight:width"
        static let selectedDisplays = "ringLight:selectedDisplays"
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
        if let saved = defaults.object(forKey: Key.selectedDisplays) as? [String: String] {
            settings.selectedDisplays = saved.filter { !$0.key.isEmpty }
        } else if let id = defaults.string(forKey: Key.displayID), !id.isEmpty {
            settings.selectedDisplays[id] = defaults.string(forKey: Key.displayName) ?? ""
        } else if let display = displays.first(where: { Int($0.directID) == defaults.integer(forKey: Key.legacyDisplayID) }) {
            settings.selectedDisplays[display.id] = display.name
        }
        return settings
    }

    func save(_ settings: LightSettings) {
        defaults.set(settings.isOn, forKey: Key.isOn)
        defaults.set(settings.brightness, forKey: Key.brightness)
        defaults.set(settings.temperature, forKey: Key.temperature)
        defaults.set(settings.width, forKey: Key.width)
        defaults.removeObject(forKey: Key.legacyDisplayID)
        defaults.removeObject(forKey: Key.displayID)
        defaults.removeObject(forKey: Key.displayName)
        defaults.set(settings.selectedDisplays, forKey: Key.selectedDisplays)
    }

    private func number(_ key: String, in range: ClosedRange<Double>) -> Double? {
        guard let value = (defaults.object(forKey: key) as? NSNumber)?.doubleValue, value.isFinite else { return nil }
        return value.clamped(to: range)
    }
}
