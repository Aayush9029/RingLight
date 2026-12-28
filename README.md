<div align="center">
  <img src="resources/appicon.png" alt="RingLight icon" width="160"/>

  # RingLight

  A soft ring of light around your screen, for video calls and recordings.

  [![Download](https://img.shields.io/github/v/release/Aayush9029/RingLight?label=Download&style=for-the-badge)](https://github.com/Aayush9029/RingLight/releases/latest)

  <img src="resources/screenshot.jpg" alt="RingLight turned on, with its controls open in the menu bar" width="720"/>
</div>

## Use

Click RingLight in the menu bar.

| Control | What it does |
|---------|--------------|
| Ring Light | Turns the light on or off |
| Display | Choose one display, several displays, or all of them. |
| Brightness | Goes above normal white on HDR and XDR displays |
| Warmth | 7000 K (cool) to 2800 K (warm) |
| Size | The width of the ring |

- The light is below the menu bar and behind the Dock. Clicks go through it.
- RingLight remembers your settings. If a selected display disconnects, the others stay lit. The light returns when the display reconnects.
- RingLight does not use the camera or the microphone.

## Choose displays

Open **Display** and check the screens you want to light. Select **All Displays** or clear the last checkmark to include every screen. Click the chevron to return to the controls.

<img src="resources/displays.png" alt="RingLight’s Displays panel with Studio Display and Portrait Display selected and Projector unchecked" width="320"/>

## Requirements

macOS 14 or later on Intel or Apple silicon. The controls use Liquid Glass on macOS 26 and later, and the system materials on macOS 14 and 15.

## Build

Open `RingLight.xcodeproj` in Xcode 27 or later, or run:

```sh
xcodebuild -project RingLight.xcodeproj -scheme RingLight test
```

There are no package dependencies. To see the macOS 14 design on a newer Mac, run a debug build with `-ringLight:forceFallback YES`.

---

Built by Aayush, maintained by **AI**
[apps.aayush.art](https://apps.aayush.art)
