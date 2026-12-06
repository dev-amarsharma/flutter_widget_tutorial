# Platform Channels: Android and iOS Code

> **In one line:** a `MethodChannel` sends messages between Dart and native code (Kotlin/Java on Android, Swift/Objective-C on iOS) so you can call platform APIs Flutter doesn't wrap.

**Module 3 · Structure** · ⏱ 12 min · After: Packages, Futures

## Why it matters
Most device features already have plugins – but sometimes you need a vendor SDK, a brand-new OS API or existing native code. Channels are how every plugin works under the hood.

## How it works
```text
Dart                             Native (Android / iOS)
MethodChannel('app/battery')     MethodChannel("app/battery")
  invokeMethod('level') ───────▶ setMethodCallHandler { call, result ->
  ◀──────────── result.success(87) / result.error(...) }
```
Messages are **asynchronous** and use a standard codec (null, bool, num, String, List, Map, Uint8List).

## Dart side
```dart
import 'package:flutter/services.dart';

class BatteryService {
  static const _channel = MethodChannel('app/battery');

  Future<int?> level() async {
    try {
      return await _channel.invokeMethod<int>('level');
    } on PlatformException catch (e) {
      debugPrint('Native error: ${e.message}');
      return null;
    } on MissingPluginException {
      return null;            // e.g. on web, or not implemented on this platform
    }
  }
}
```

## Android (Kotlin) – MainActivity.kt
```kotlin
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app/battery")
            .setMethodCallHandler { call, result ->
                if (call.method == "level") {
                    val bm = getSystemService(BATTERY_SERVICE) as BatteryManager
                    result.success(bm.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY))
                } else {
                    result.notImplemented()
                }
            }
    }
}
```

## iOS (Swift) – AppDelegate.swift
```swift
let controller = window?.rootViewController as! FlutterViewController
let channel = FlutterMethodChannel(name: "app/battery", binaryMessenger: controller.binaryMessenger)
channel.setMethodCallHandler { call, result in
  guard call.method == "level" else { result(FlutterMethodNotImplemented); return }
  UIDevice.current.isBatteryMonitoringEnabled = true
  result(Int(UIDevice.current.batteryLevel * 100))
}
```

## Other channel types
| Channel | For |
|---|---|
| `MethodChannel` | request → response calls |
| `EventChannel` | native → Dart **stream** (sensors, location updates) |
| `BasicMessageChannel` | raw messages with a custom codec |
| **Pigeon** (package) | generates type-safe channel code for both sides – recommended for anything non-trivial |
| `dart:ffi` | call C libraries directly, synchronously |

## Common mistakes
- **Channel name mismatch** between Dart and native → `MissingPluginException`.
- **Heavy work on the platform main thread** → janky UI; move it to a background thread and reply on the main thread.
- **Forgetting `result.notImplemented()`** for unknown methods → the Dart future never completes.

## Remember it
> **"Same name on both ends, async in the middle, always answer."**

## Mind map
```text
Platform channels
├── MethodChannel: invokeMethod ⇄ setMethodCallHandler → success · error · notImplemented
├── EventChannel: native stream → Dart Stream
├── Codec: null · bool · num · String · List · Map · bytes
├── Safer: Pigeon (generated, typed) · FFI for C
└── Pitfalls: name mismatch · main-thread work · unanswered calls
```

## Practice
Add a `"model"` method that returns the device model string (`Build.MODEL` on Android).

**Solution**
```kotlin
"model" -> result.success(android.os.Build.MODEL)
```
```dart
Future<String?> model() => _channel.invokeMethod<String>('model');
```

## Connects to
- Next track: [Firebase Setup with FlutterFire](assets/firebase_initialization.md)
- Before: [Packages and Plugins](assets/packages_plugins.md).

## Reference
- Flutter docs, *Writing custom platform-specific code*: https://docs.flutter.dev/platform-integration/platform-channels
- Package: pigeon – https://pub.dev/packages/pigeon
