# Hexiar

See inside an iPhone app while it runs. A tweak for jailbroken iPhones.

## Features

- **Dump**:
  - Classes, methods, offsets and views.
  - Unity (`il2cpp`) and React Native (Hermes) apps too.
  - C and C++ (symbols, vtables, class tree), Swift (types, vtables), JavaScriptCore, Flutter, Xamarin and Cordova or Capacitor apps.
  - Every dump starts with an `engines` list of what was found. Turn on Full scan in Settings to run every inspector.
- **Record**:
  - Calls, touches and screens, live.
- **Network**:
  - Requests and their answers.
- **Views**:
  - Tap one, then change it.
- **Files**:
  - Browse and edit what the app keeps.

Hold three fingers in any app to open it. Do it again to put it away.

The panel adapts to portrait and landscape, on iPhone and iPad. On a keyboard, Cmd+D dumps, Cmd+R records, Cmd+O shows or hides the panel.

Network sessions that were opened before Hexiar loads, and background sessions, are not captured.

## Install

Add `https://x6x3.github.io/repo/` to Sileo or Zebra, then install **Hexiar**. It needs iOS 15 or later.

| Package | Jailbreak |
|---|---|
| `iphoneos-arm` | Rootful |
| `iphoneos-arm64` | Rootless |
| `iphoneos-arm64e` | RootHide |

## Build

You need Xcode, `ldid` and `dpkg`.

```sh
bash pkg/make.sh
```

The packages are written to `out/`.

To put Hexiar inside an app yourself, run `./build.sh`. It writes `build/Hexiar.dylib`, which opens as soon as the app starts. Inject it, then sign the app again.

## Trace (v1.0.4)

Frida-like tracing on jailbroken devices: hook functions by RVA (args, return, stack), watch memory, find HP/cooldown/gold/position values, walk pointer chains, and sample call frequency by phase. Results are saved in the `trace` section of dumps and the dynamic dump (the manual Trace screen was removed in 1.0.6).

## Auto-trace (v1.0.5)

Dynamic Dump now traces by itself. Press Record, play (menu, match, shop), press Stop, and one `hexiar_dump_<time>.zip` is saved with: `recording.json`, `network.json`, `network.har`, `static.json`, `trace.json`, `frequency.json`, `hp_analysis.json`, `gold_analysis.json`, `cooldown_analysis.json`, `position_analysis.json`, `pointer_tree.json`, `memory_watches.json`, `summary.txt` and `metadata.json`. Settings has an Auto-trace switch (on by default).

## Capture
One-tap snapshot of everything on screen (views, SwiftUI, classes with method offsets, device motion), saved as JSON under Saved.
