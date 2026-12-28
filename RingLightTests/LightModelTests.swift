import Foundation
import Testing

struct LightModelTests {
    private let display = Display(id: "ONE", directID: 1, name: "One")
    private let second = Display(id: "TWO", directID: 2, name: "Two")

    private func model(_ displays: [Display]) -> LightModel {
        let name = "RingLightTests.\(UUID().uuidString)"
        return LightModel(displays: displays, store: LightSettingsStore(defaults: UserDefaults(suiteName: name)!))
    }

    @Test func everyControlReachesTheLight() {
        let model = model([display])
        var updates: [LightSettings] = []
        model.onChange = { [unowned model] in updates.append(model.settings) }
        model.settings.isOn = true
        model.adjust { $0.brightness = 0.3 }
        model.adjust { $0.warmth = 1 }
        model.adjust { $0.width = 80 }
        model.settings.isOn = false
        #expect(updates.map(\.isOn) == [true, true, true, true, false])
        #expect(updates.last?.brightness == 0.3)
        #expect(updates.last?.temperature == 2800)
        #expect(updates.last?.width == 80)
        model.settings.isOn = false
        #expect(updates.count == 5)
    }

    @Test func aSliderTurnsTheLightOn() {
        let model = model([display])
        #expect(model.litDisplays.isEmpty)
        model.adjust { $0.brightness = 0.5 }
        #expect(model.litDisplays == [display])
    }

    @Test func theLightWaitsForItsDisplay() {
        let model = model([display, second])
        #expect(model.offersDisplayChoice)
        model.settings.target = .one(id: "TWO", name: "Two")
        model.settings.isOn = true
        #expect(model.litDisplays == [second])
        model.displays = [display]
        #expect(model.litDisplays.isEmpty)
        #expect(model.offersDisplayChoice)
        model.displays = [display, second]
        #expect(model.litDisplays == [second])
    }

    @Test func oneDisplayNeedsNoChoice() {
        #expect(!model([display]).offersDisplayChoice)
    }
}
