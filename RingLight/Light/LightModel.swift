import Observation

@Observable
final class LightModel {
    var displays: [Display]
    var settings: LightSettings {
        didSet {
            guard settings != oldValue else { return }
            store.save(settings)
            onChange()
        }
    }

    @ObservationIgnored var onChange: () -> Void = {}
    @ObservationIgnored private let store: LightSettingsStore

    init(displays: [Display] = Display.connected(), store: LightSettingsStore = LightSettingsStore()) {
        self.displays = displays
        self.store = store
        settings = store.load(displays: displays)
    }

    var litDisplays: [Display] {
        settings.isOn ? settings.targets(in: displays) : []
    }

    var offersDisplayChoice: Bool {
        displays.count > 1 || !settings.selectedDisplays.isEmpty
    }

    var disconnectedIDs: [String] {
        let connected = Set(displays.map(\.id))
        return settings.selectedDisplays.keys.filter { !connected.contains($0) }.sorted()
    }

    /// Moving a slider turns the light on, so each control always has a visible result.
    func adjust(_ change: (inout LightSettings) -> Void) {
        var next = settings
        change(&next)
        next.isOn = true
        settings = next
    }
}
