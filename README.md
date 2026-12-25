# Hexiar

See inside an iPhone app while it runs. A tweak for jailbroken iPhones.

## Features

- **Dump**:
  - Classes, methods, offsets and views.
  - Unity (`il2cpp`) and React Native (Hermes) apps too.
- **Record**:
  - Calls, touches and screens, live.
- **Network**:
  - Requests and their answers.
- **Views**:
  - Tap one, then change it.
- **Files**:
  - Browse and edit what the app keeps.

Hold three fingers in any app to open it. Do it again to put it away.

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
