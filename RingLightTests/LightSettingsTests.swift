import Foundation
import Testing

struct LightSettingsTests {
    private let left = Display(id: "LEFT", directID: 4, name: "Left")
    private let right = Display(id: "RIGHT", directID: 7, name: "Right")

    private func store() -> LightSettingsStore {
        let name = "RingLightTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return LightSettingsStore(defaults: defaults)
    }

    @Test func warmthRunsFromCoolToWarm() {
        var settings = LightSettings()
        settings.warmth = 0
        #expect(settings.temperature == 7000)
        settings.warmth = 1
        #expect(settings.temperature == 2800)
        settings.warmth = 0.25
        #expect(abs(settings.warmth - 0.25) < 1e-9)
    }

    @Test func settingsSurviveARestart() {
        let store = store()
        let saved = LightSettings(isOn: true, brightness: 0.4, temperature: 3100, width: 90, target: .one(id: "RIGHT", name: "Right"))
        store.save(saved)
        #expect(store.load(displays: [left]) == saved)
    }

    @Test func versionOneSettingsCarryOver() {
        let store = store()
        store.defaults.set(true, forKey: "ringLight:isEnabled")
        store.defaults.set(0.6, forKey: "ringLight:intensity")
        store.defaults.set(3400.0, forKey: "ringLight:temperature")
        store.defaults.set(240.0, forKey: "ringLight:width")
        store.defaults.set(7, forKey: "ringLight:selectedDisplayID")
        let loaded = store.load(displays: [left, right])
        #expect(loaded == LightSettings(isOn: true, brightness: 0.6, temperature: 3400, width: 240, target: .one(id: "RIGHT", name: "Right")))
        store.save(loaded)
        #expect(store.defaults.object(forKey: "ringLight:selectedDisplayID") == nil)
        #expect(store.load(displays: [left, right]) == loaded)
    }

    @Test func damagedValuesStayInRange() {
        let store = store()
        store.defaults.set(9.0, forKey: "ringLight:intensity")
        store.defaults.set(-5.0, forKey: "ringLight:width")
        store.defaults.set("hot", forKey: "ringLight:temperature")
        let loaded = store.load(displays: [])
        #expect(loaded.brightness == 1)
        #expect(loaded.width == 40)
        #expect(loaded.temperature == 5200)
    }

    @Test func aMissingDisplayNeverMovesTheLight() {
        var settings = LightSettings(isOn: true)
        #expect(settings.targets(in: [left, right]) == [left, right])
        settings.target = .one(id: "RIGHT", name: "Right")
        #expect(settings.targets(in: [left, right]) == [right])
        #expect(settings.targets(in: [left]).isEmpty)
    }
}
