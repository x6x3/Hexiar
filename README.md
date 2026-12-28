# Hexiar

See inside an iPhone app while it runs. A tweak for jailbroken iPhones on iOS 15 or later.

Hold three fingers in any app and a small button appears. Tap it to open the panel. Hold three fingers again to put it all away.

## What it does

| | |
|---|---|
| **Dump** | Every class, method and offset, as text or JSON |
| **IL2CPP Deep** | Unity classes, fields and the objects alive right now |
| **Dynamic Dump** | Press play, use the app, press pause. Calls, touches, screens and requests are saved in one zip |
| **Network** | Requests and their answers, with GraphQL names. Copy one as cURL |
| **FLEX** | Tap anything on screen to dump it, then change its properties |
| **Capture** | The current screen: views, SwiftUI, classes and method offsets, as JSON |
| **Search** | Find a value in memory, then edit or lock it. Or watch for it to change |
| **Browse** | The app's own files. Open, edit, rename, import and share them |
| **Saved** | All your dumps and recordings, also the ones saved before a crash |

It reads Objective-C, Swift, C and C++, Unity (`il2cpp`), React Native (Hermes), Flutter, Xamarin, JavaScriptCore, and Cordova or Capacitor apps.

## New in 1.7

- A redesigned panel. Every tool is in one list, in Liquid Glass on iOS 26 and a blurred panel before that.
- Memory Watcher: tell it the value you see and how much it will change, and it finds the place.
- Exports show their progress at the top of the screen.

## Install

Add `https://x6x3.github.io/repo/` to Sileo or Zebra, then install **Hexiar**.

You can also take a file from [Releases](https://github.com/x6x3/Hexiar/releases/latest):

| File | For |
|---|---|
| `iphoneos-arm.deb` | Rootful |
| `iphoneos-arm64.deb` | Rootless |
| `iphoneos-arm64e.deb` | RootHide |
| `Hexiar.dylib` | Putting it inside an app yourself |

The dylib opens as soon as the app starts. Inject it, then sign the app again.

## Good to know

- With a keyboard, Cmd+D dumps, Cmd+R records, Cmd+N opens Network and Cmd+O shows or hides the panel.
- Sessions opened before Hexiar loads, and background sessions, are not in Network.
- Settings has a Light mode for Live recording, if an app gets slow.

## Build

You need Xcode, `ldid` and `dpkg`.

```sh
bash pkg/make.sh
```

The packages are written to `out/`. For the dylib alone, run `./build.sh`. It writes `build/Hexiar.dylib`.
