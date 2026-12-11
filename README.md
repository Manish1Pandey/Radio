<div align="center">

<img src="app/assets/icon/icon.png" alt="Radio app icon" width="120" height="120">

# Radio

**Offline FM from your phone's own chip. Live internet radio from anywhere.**<br>
One Android app. No account. No server.

![Flutter](https://img.shields.io/badge/Flutter-3.50-2FE3C8?style=flat-square&labelColor=07090D)
![Android](https://img.shields.io/badge/Android-arm64-7C66FF?style=flat-square&labelColor=07090D)
![UI](https://img.shields.io/badge/UI-Una_0.1.3-2FE3C8?style=flat-square&labelColor=07090D)
![Status](https://img.shields.io/badge/status-stage_1_of_3-7C66FF?style=flat-square&labelColor=07090D)

</div>

---

## Why this exists

Older phones shipped with an FM radio you could use without internet. Most phones no longer expose it, and Android
does not let ordinary apps reach the FM chip even where it exists. This project does two things about that:

1. It drives the Qualcomm FM chip directly on phones that have one, through a small root helper.
2. It wraps that in a normal radio app that also plays internet stations, so the same app is useful on every phone.

## Features

| | Offline FM | Online radio |
|---|---|---|
| **Needs** | Rooted phone with a Qualcomm FM chip | Any Android phone with internet |
| **Tuning** | Sliding dial, 0.1 MHz steps, seek up and down | Search by name, pick a country or all countries |
| **Finding stations** | One-tap band scan, results saved | Radio Browser directory, most-clicked first |
| **Output** | Earphones or speaker | Earphones or speaker |
| **Favourites** | Yes, FM and online together | Yes |
| **Background play** | Yes | Yes, with notification and lock-screen controls |
| **Stepping between stations** | Seek | Previous and next, or swipe |

**Instant station stepping.** The stations either side of the one you are playing stay connected and silent, so
pressing next or previous starts audio at once. This runs on Wi-Fi only, because each connection downloads audio.

**No account, no server.** Favourites and last settings are stored on the phone.

## How offline FM works

Android blocks apps from the FM chip, so the app starts a small Java program as root and talks to it over a pipe.

```mermaid
flowchart LR
    A["Flutter app<br/>(Dart)"] -- "text commands<br/>over su" --> B["fmhelper<br/>(Java, root)"]
    B -- "qcom.fmradio<br/>+ JNI" --> C["FM HAL"]
    C --> D["FM chip"]
    B -- "handle_fm<br/>fm_routing" --> E["Audio HAL"]
    D -- "audio" --> E
    E --> F["Earphones or speaker"]
```

The helper reuses the phone's own Qualcomm FM library (`/system/framework/qcom.fmradio.jar`) and talks to the audio
system the same way the built-in FM app does, including its order for switching between earphones and speaker.

### Helper commands

One command per line on standard input, one reply per line on standard output.

| Command | Does |
|---|---|
| `on` | Switch the chip on (87.5 to 108 MHz, 50 µs, 100 kHz steps, RDS) |
| `tune <kHz>` | Tune, for example `tune 98100` |
| `seek up` / `seek down` | Jump to the next station |
| `play` / `stop` | Start or mute the audio path |
| `output speaker` / `output earphones` | Move audio between outputs |
| `signal` | Report the tuned frequency and signal reading |
| `off`, `quit` | Switch the chip off and exit |

Replies start with `ok ...`, `event ...` (for example `event found 98300`) or `error ...`. The phone's volume buttons
control FM volume, because the helper mirrors the media volume onto the FM path.

## Requirements

- **Offline FM:** root (tested with Magisk 31.1) and the phone's Qualcomm FM driver.
  On any other phone the FM tab shows "FM is not available on this phone." and the rest of the app works normally.
- **FM antenna:** on most phones the wired earphone cable is the antenna, so reception is poor without it.
- **Online radio:** Android with internet access.

### Tested on

| Phone | Offline FM | Online radio |
|---|---|---|
| Redmi K20 Pro, Evolution X 12.4 (Android 17), rooted | Works | Works |
| OnePlus 11R | Not available | Works |

AM, medium wave and short wave are not possible with the phone's own hardware.

## Build

You need Flutter 3.50 or later, the Android SDK and a JDK.

```sh
# 1. Build the FM helper
cd fmhelper
./build.sh                          # produces out/fmhelper.jar
cp out/fmhelper.jar ../app/assets/fm/

# 2. Build the app
cd ../app
flutter pub get
flutter build apk --release --target-platform android-arm64
```

The APK is written to `app/build/app/outputs/flutter-apk/app-release.apk`.

## Project layout

```
Radio/
├── app/                     Flutter app
│   ├── lib/
│   │   ├── main.dart        Screens: FM, Online, Favourites
│   │   ├── player.dart      One player for FM and internet radio, three-slot preloading
│   │   ├── fm.dart          Talks to the root helper
│   │   ├── directory.dart   Radio Browser client
│   │   ├── store.dart       Favourites and settings on the phone
│   │   └── ui/              FM dial, online player, station rows
│   ├── assets/fm/           The helper (jar and launcher script) bundled into the app
│   └── packages/just_audio/ Local copy of just_audio 0.10.6 with speaker selection added
├── fmhelper/                Root FM helper (Java) and its build script
└── root/                    Notes on rooting the test phone
```

## Built with

[Flutter](https://flutter.dev) · [Una](https://pub.dev/packages/una) ·
[just_audio](https://pub.dev/packages/just_audio) · [audio_service](https://pub.dev/packages/audio_service) ·
[Radio Browser](https://www.radio-browser.info) · [Magisk](https://github.com/topjohnwu/Magisk)

## Roadmap

- [x] **Stage 1:** offline FM and internet radio
- [ ] **Stage 2:** nearby broadcast over Wi-Fi or a phone hotspot, with no internet needed
- [ ] **Stage 3:** internet broadcast with Serverpod and LiveKit

## Notes

- Rooting changes how a phone boots. Keep the original boot image and read `root/README.md` before you start.
- Station streams come from third parties through the Radio Browser directory. Some are slow or go offline.
