# Radio

An Android radio app: offline FM from the phone's own chip, and live internet radio.

## Parts

| Folder | What it is |
|---|---|
| `app/` | The Flutter app (Una 0.1.3 for the interface) |
| `fmhelper/` | Java engine that drives the Qualcomm FM chip. It runs as root and talks to the app over standard input and output |
| `root/` | Notes on rooting the test phone |

## Features

- **FM** (rooted phones with a Qualcomm FM chip): tuning dial, seek, scan, favourites, earphones or speaker.
- **Online**: stations from the Radio Browser directory, search by name and country, favourites, background play with notification controls.
  The stations before and after the current one stay connected silently on Wi-Fi, so stepping to them is instant.
- No account, no server.

FM works only where the phone has the Qualcomm FM driver (`/system/framework/qcom.fmradio.jar`) and root access.
Elsewhere the FM tab shows "FM is not available on this phone." and online radio works as normal.

## Build

    cd fmhelper && ./build.sh            # builds out/fmhelper.jar
    cp out/fmhelper.jar ../app/assets/fm/
    cd ../app && flutter build apk --release --target-platform android-arm64

Needs Flutter 3.50 or later and the Android SDK. `app/packages/just_audio` is a local copy of just_audio 0.10.6
with one addition: a `setSpeaker` call that sends playback to the phone speaker.

## Planned

Nearby broadcast over Wi-Fi, then internet broadcast (Serverpod and LiveKit).
