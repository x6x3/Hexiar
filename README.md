# Hexiar

Dumper And Debug Tool For Dynamic Analysis On iOS.

For Jailbroken/Jailed Devices On iOS 15+

Hold three fingers in any app, then tap the button. Hold again to hide it.

- **Dump**: classes, methods and offsets, as text or JSON.
- **Unity**: classes, fields and live objects.
- **Record**: calls, touches, screens and requests, in one zip.
- **Network**: requests and Responses. Copy as cURL.
- **FLEX**: tap anything on screen to dump it.
- **Capture**: the current screen as JSON.
- **Memory**: find a value, then edit or lock it.
- **Files**: open, edit and share the app's files.

Works with Objective-C, Swift, C++, Unity, React Native, Flutter, Xamarin and Cordova apps.

## Install

Add `https://x6x3.github.io/repo/` to Sileo or Zebra and install **Hexiar**.

Or download it from [Releases](https://github.com/x6x3/Hexiar/releases/latest): `arm` is rootful, `arm64` is rootless, `arm64e` is RootHide. Use `Hexiar.dylib` to put it inside an app yourself, then sign the app again.

## Build

Needs Xcode, `ldid` and `dpkg`.

```sh
bash pkg/make.sh   # packages, in out/
./build.sh         # just the dylib, in build/
```
