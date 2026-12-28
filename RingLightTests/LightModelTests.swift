import Foundation
import Testing

struct LightModelTests {
    private let display = Display(id: "ONE", directID: 1, name: "One")
    private let second = Display(id: "TWO", directID: 2, name: "Two")

    private func model(_ displays: [Display]) -> LightModel {
        LightModel(displays: displays, store: LightSettingsStore(defaults: MemoryDefaults()))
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
        model.settings.toggle(second)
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

    @Test func individualChoicesDoNotLightAnUnselectedDisplay() {
        let third = Display(id: "THREE", directID: 3, name: "Three")
        let store = LightSettingsStore(defaults: MemoryDefaults())
        let all = [display, second, third]
        let model = LightModel(displays: all, store: store)
        model.settings.toggle(display)
        model.settings.toggle(third)
        #expect(model.litDisplays.isEmpty)
        model.settings.isOn = true
        #expect(model.litDisplays == [display, third])
        model.displays = [display, second]
        #expect(model.litDisplays == [display])
        #expect(model.disconnectedIDs == [third.id])

        let reconnected = Display(id: third.id, directID: 42, name: third.name)
        let restored = LightModel(displays: [second, reconnected, display], store: store)
        #expect(restored.litDisplays == [reconnected, display])
        restored.settings.toggle(display)
        #expect(restored.litDisplays == [reconnected])
        restored.settings.toggle(reconnected)
        #expect(restored.settings.selectedDisplays.isEmpty)
        #expect(restored.litDisplays == restored.displays)
        #expect(store.load(displays: all).targets(in: all) == all)
    }

    @Test func explicitlyChoosingAllCurrentDisplaysDoesNotSelectANewOne() {
        let model = model([display, second])
        model.settings.toggle(display)
        model.settings.toggle(second)
        model.settings.isOn = true
        model.displays.append(Display(id: "THREE", directID: 3, name: "Three"))
        #expect(model.litDisplays == [display, second])
        model.settings.selectedDisplays.removeAll()
        #expect(model.litDisplays == model.displays)
    }
}
