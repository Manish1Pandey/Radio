<div align="center">

<img src="app/assets/icon/icon.png" alt="Radio app icon" width="120" height="120">

# Radio

**Offline FM from your phone's own chip. Live internet radio from anywhere.**<br>
One Android app. No account.

![Flutter](https://img.shields.io/badge/Flutter-3.50-2FE3C8?style=flat-square&labelColor=07090D)
![Android](https://img.shields.io/badge/Android-arm64-7C66FF?style=flat-square&labelColor=07090D)
![UI](https://img.shields.io/badge/UI-Una_0.1.3-2FE3C8?style=flat-square&labelColor=07090D)
![Status](https://img.shields.io/badge/status-FM_and_online_radio-7C66FF?style=flat-square&labelColor=07090D)

</div>

---

<div align="center">
<img src="docs/screenshots/online.png" alt="Online player with the station's logo colours" width="300">
&nbsp;&nbsp;
<img src="docs/screenshots/online-browsing.png" alt="The player shrinks to a bar while browsing" width="300">
</div>

## Why this exists

Older phones shipped with an FM radio you could use without internet. Most phones no longer expose it, and Android
does not let ordinary apps reach the FM chip even where it exists. This project does two things about that:

1. It drives the Qualcomm FM chip directly on phones that have one, through a small root helper.
2. It wraps that in a normal radio app that also plays internet stations, so the same app is useful on every phone.
3. It also contains a live broadcast feature between phones, built but switched off in the app for now (see
   [Broadcasting](#broadcasting)).

## Features

| | Offline FM | Online radio |
|---|---|---|
| **Needs** | Rooted phone with a Qualcomm FM chip | Any Android phone with internet |
| **Tuning** | Sliding dial, 0.1 MHz steps, seek up and down | Search by name, pick a country or all countries |
| **Finding stations** | One-tap band scan, results saved | Radio Browser directory; sort by popular, top rated or best sound; filter by genre |
| **Output** | Earphones or speaker | Earphones or speaker |
| **Favourites** | Yes, FM and online together | Yes |
| **Background play** | Yes | Yes, with notification, logo and song title on the lock screen |
| **Stepping between stations** | Seek | Previous and next, or swipe, with three stations either side kept ready |

**Instant station stepping.** The three stations either side of the one you are playing stay connected and silent, so
pressing next or previous starts audio at once. They are released while the app is hidden or the screen is off, and
reconnect when you return, so a locked phone does not keep downloading six extra streams.

**Everything the directory knows.** Each station shows its logo, language, country, bitrate, format and votes, plus
genre tags you can filter by. Sort by most popular, top rated or best sound. When a station sends the title of the song
on air, it shows on the player card, in the notification and on the lock screen.

**A display with its own colours.** The Online player card and the FM dial sit inside a Flame-drawn radar display: pulse
rings, a turning tick bezel, a sweep, orbiting particles and equaliser bars. Each station takes the colours of its own
logo. A ring ripples out when a station starts or the song changes, and tuning static plays while connecting. It runs at
30 fps and stops drawing completely when nothing is playing. On Online and FM the motion is decorative, because Android
does not give an app the audio of what it plays; on a live broadcast it follows your real microphone level.

**No account.** Favourites and last settings are stored on the phone.

## Broadcasting

> **Currently hidden.** The Nearby and Internet tabs are built but not shown in the app. Nearby was tested between two
> phones; Internet has only run against a local server. The code, the server and the permissions are still here. To bring them back, add `NearbyPage` and
> `InternetPage` to the tabs in `app/lib/main.dart`.

Anyone with the app can go live on a channel number from 1 to 999 and anyone else can tune in.

| | Nearby | Internet |
|---|---|---|
| **Needs** | Same Wi-Fi or phone hotspot, no internet | Internet and the Radio server |
| **How** | Phones find each other over mDNS (`_radiocast._tcp`), audio goes over a direct TCP link | Serverpod issues a pass, LiveKit carries the audio |
| **Audio** | 16-bit mono, 16 kHz | Opus through LiveKit |
| **Listing** | Channels live on this network | Channels live anywhere, with listener counts |
| **Safety** | Local only | Report a channel, block a broadcaster on your phone; the server owner can close channels and block devices |

Both keep running with the screen off, using a foreground service with the microphone or media type. Starting
anything (FM, online radio, Nearby, Internet) stops the others, so only one thing plays at a time.

### Radio server

The Internet tab needs the server in `radio_server/`: a Serverpod 4.2 app with PostgreSQL, plus a LiveKit server. It
holds no accounts. A phone is identified only by a random id made on first run.

```sh
cd radio_server
./dev.sh            # runs LiveKit and the Serverpod server on this Mac
```

`dev.sh` creates random LiveKit and admin keys in `radio_server_server/config/passwords.yaml`, which is not committed.
Build the app against it with `--dart-define=SERVER_URL=http://<your Mac's IP>:8080/`. Without `SERVER_URL` the
Internet tab is disabled and everything else works. Hosting the server somewhere public is not set up yet.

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
- **Nearby broadcast:** two phones on the same Wi-Fi or hotspot. **Internet broadcast:** the Radio server.

### Tested on

| Phone | Offline FM | Online radio |
|---|---|---|
| Redmi K20 Pro, Evolution X 12.4 (Android 17), rooted | Works | Works |
| OnePlus 11R | Not available | Works |

Nearby broadcast was tested between the two phones above. The Internet broadcast has been run against a local server
and has not been tested on a public one.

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
flutter build apk --release --target-platform android-arm64 \
  --dart-define=SERVER_URL=http://<server address>:8080/    # optional, used by the hidden Internet tab
```

The APK is written to `app/build/app/outputs/flutter-apk/app-release.apk`.

## Project layout

```
Radio/
├── app/                        Flutter app
│   ├── lib/
│   │   ├── main.dart           Tabs: Online, FM, Saved (Nearby and Internet are built but hidden)
│   │   ├── player.dart         One player for FM and internet radio, three-each-side preloading
│   │   ├── fm.dart             Talks to the root helper
│   │   ├── directory.dart      Radio Browser client
│   │   ├── station.dart        Station data: logo, tags, bitrate, country, votes
│   │   ├── store.dart          Favourites and settings on the phone
│   │   ├── nearby/             Wi-Fi broadcasting and listening, foreground service (hidden)
│   │   ├── internet/           Serverpod and LiveKit broadcasting and listening (hidden)
│   │   └── ui/                 Screens, station rows, the Flame display and the logo colours
│   ├── assets/fm/              The helper (jar and launcher script) bundled into the app
│   └── packages/               Local copies: just_audio (speaker selection), flutter_pcm_sound (newer SDK)
├── fmhelper/                   Root FM helper (Java) and its build script
├── radio_server/               Serverpod server, generated client, local run script
└── root/                       Notes on rooting the test phone
```

## Built with

[Flutter](https://flutter.dev) · [Una](https://pub.dev/packages/una) ·
[Flame](https://flame-engine.org) · [just_audio](https://pub.dev/packages/just_audio) ·
[audio_service](https://pub.dev/packages/audio_service) · [Serverpod](https://serverpod.dev) ·
[LiveKit](https://livekit.io) ·
[Radio Browser](https://www.radio-browser.info) · [Magisk](https://github.com/topjohnwu/Magisk)

## Roadmap

- [x] **Stage 1:** offline FM and internet radio
- [x] **Stage 2:** nearby broadcast over Wi-Fi or a phone hotspot, with no internet needed (built, hidden)
- [x] **Stage 3:** internet broadcast with Serverpod and LiveKit (built, hidden)
- [ ] Show the broadcast tabs again
- [ ] Host the Radio server publicly
- [ ] Screenshots of the FM screen

## Notes

- Rooting changes how a phone boots. Keep the original boot image and read `root/README.md` before you start.
- Station streams come from third parties through the Radio Browser directory. Some are slow or go offline.
