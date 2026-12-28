import Foundation
import Testing

struct LightSettingsTests {
    private let left = Display(id: "LEFT", directID: 4, name: "Left")
    private let right = Display(id: "RIGHT", directID: 7, name: "Right")

    private func store() -> LightSettingsStore {
        LightSettingsStore(defaults: MemoryDefaults())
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
        let saved = LightSettings(isOn: true, brightness: 0.4, temperature: 3100, width: 90, selectedDisplays: ["RIGHT": "Right"])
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
        #expect(loaded == LightSettings(isOn: true, brightness: 0.6, temperature: 3400, width: 240, selectedDisplays: ["RIGHT": "Right"]))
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
        settings.toggle(right)
        #expect(settings.targets(in: [left, right]) == [right])
        #expect(settings.targets(in: [left]).isEmpty)
    }

    @Test func previousSingleSelectionSurvivesAnUpgradeWhileDisconnected() {
        let store = store()
        store.defaults.set(right.id, forKey: "ringLight:displayUUID")
        store.defaults.set(right.name, forKey: "ringLight:displayName")
        var saved = store.load(displays: [left])
        #expect(saved.selectedDisplays == [right.id: right.name])
        #expect(saved.targets(in: [left]).isEmpty)
        saved.toggle(left)
        store.save(saved)
        #expect(store.load(displays: [right, left]) == saved)
        #expect(store.defaults.object(forKey: "ringLight:displayUUID") == nil)
        saved.selectedDisplays.removeAll()
        store.save(saved)
        #expect(store.load(displays: [left, right]).selectedDisplays.isEmpty)
    }

    @Test func externalScreensUseTheirOwnMenuBarInsets() {
        let screen = CGRect(x: -1920, y: 180, width: 1920, height: 1080)
        let visible = CGRect(x: -1920, y: 250, width: 1920, height: 986)
        let area = Display.lightFrame(frame: screen, visibleFrame: visible, safeTop: 0, menuBarHeight: 38)
        #expect(area == CGRect(x: -1920, y: 180, width: 1920, height: 1056))
        let inactive = Display.lightFrame(frame: screen, visibleFrame: screen, safeTop: 0, menuBarHeight: 24)
        #expect(inactive == area)
        let hidden = Display.lightFrame(frame: screen, visibleFrame: visible, safeTop: 0, menuBarHeight: 0)
        #expect(hidden == screen)
        let notched = Display.lightFrame(frame: screen, visibleFrame: visible, safeTop: 36, menuBarHeight: 24)
        #expect(notched.maxY == screen.maxY - 36)
    }
}
