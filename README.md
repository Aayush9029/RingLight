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
| Display | Lights all displays or only one. Shown when you have more than one display. |
| Brightness | Goes above normal white on HDR and XDR displays |
| Warmth | 7000 K (cool) to 2800 K (warm) |
| Size | The width of the ring |

- The light is below the menu bar and behind the Dock. Clicks go through it.
- RingLight remembers your settings. If the display you chose is disconnected, the light waits for it.
- RingLight does not use the camera or the microphone.

## Requirements

macOS 14 or later. The controls use Liquid Glass on macOS 26 and later, and the system materials on macOS 14 and 15.

## Build

Open `RingLight.xcodeproj` in Xcode 27 or later, or run:

```sh
xcodebuild -project RingLight.xcodeproj -scheme RingLight test
```

There are no package dependencies. To see the macOS 14 design on a newer Mac, run a debug build with `-ringLight:forceFallback YES`.

---

Built by Aayush, maintained by **AI**
[apps.aayush.art](https://apps.aayush.art)
