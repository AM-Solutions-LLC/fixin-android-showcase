<p align="center">
  <img src=".github/assets/banner.svg" width="100%" alt="fixin for Android. The same on-device diagnosis, built natively for Android. Dart, Flutter, TensorFlow Lite. On Google Play.">
</p>

<p align="center">
  <a href="https://play.google.com/store/apps/details?id=com.fixin.android"><img alt="On Google Play" src="https://img.shields.io/badge/Google%20Play-available-3E48DA?style=flat-square&logo=googleplay&logoColor=white"></a>
  <img alt="Flutter and Dart" src="https://img.shields.io/badge/Flutter%20%C2%B7%20Dart-Android%20app-3E48DA?style=flat-square&logo=flutter&logoColor=white">
  <img alt="TensorFlow Lite, on device" src="https://img.shields.io/badge/TensorFlow%20Lite-on%20device-3E48DA?style=flat-square&logo=tensorflow&logoColor=white">
  <img alt="Nine languages" src="https://img.shields.io/badge/languages-9-3E48DA?style=flat-square">
  <a href="https://github.com/AM-Solutions-LLC/fixin-Android-Release/releases"><img alt="Signed APKs on GitHub" src="https://img.shields.io/badge/APK-GitHub%20releases-24292F?style=flat-square&logo=github&logoColor=white"></a>
</p>

<img src=".github/assets/icon.png" align="right" width="96" alt="The fixin app icon: the [fxn] mark in blue and white on navy.">

fixin is a repair app for cars, homes and boats. **fixin for Android** lets you photograph what's broken, or describe it in words, and tells you what it most likely is and how sure it is, all on the phone. Repair guides, projects, worksheets, history and a garage then keep the job together. It's a Flutter app written for Android on its own: the iPhone app is Swift, the two share no code, and features are ported between them by hand.

> [!NOTE]
> This is a presentation repo. fixin for Android's source code is private. This page describes what the app does and how it's built. To install it, use [Google Play](https://play.google.com/store/apps/details?id=com.fixin.android), or a signed APK from [fixin-Android-Release](https://github.com/AM-Solutions-LLC/fixin-Android-Release/releases) for phones without Google Play.

## What it does

- **Diagnoses from a photo.** Take one with the camera, pick one with the system Photo Picker, or share one to fixin from another app. The engine works out the domain (car, home or boat), the category and, on paid plans, a best guess at the specific fault. It runs on the phone, so it works offline.
- **Or from a description.** The Describe tab takes the problem in words and ranks likely causes with on-device text models. Picking one opens the same results page a photo gets.
- **Says how sure it is.** Results read *Strong*, *Possible* or *Low match* instead of a percentage, say when a retake would help, and list close alternatives when the answer isn't clear-cut.
- **Puts safety first.** On the results page, a confident answer for a fault that isn't safe to keep using leads with a warning worded for a car, a home or a boat. The home warning gives the emergency number for the phone's region.
- **Helps with the fix.** Parts and tools for the job, repair guides written at three skill levels (Beginner, Intermediate and Pro / Tech), and **Analyze Again** to re-run a saved photo on the current engine.
- **Keeps the job together.** History saves each diagnosis automatically. Projects have a Planning page for steps, notes, parts and tools, and repair worksheets export to PDF. The Garage keeps your vehicles, plus boat and home equipment, in one place.
- **Reads the car, too.** With a Bluetooth OBD-II reader (sold separately), car results can show live engine data and stored and pending trouble codes. It only reads from the car.
- **Speaks nine languages.** English, German, Spanish (Mexico), Dutch, Traditional Chinese, French, Japanese, Portuguese (Brazil) and Korean, following the phone. Repair guides and diagnosis names are in English.

## How it fits together

<p align="center">
  <img src=".github/assets/architecture.svg" width="100%" alt="Architecture diagram. Android: a photo or description (camera, Photo Picker, the share sheet, or typed words) goes to the diagnosis engine; an optional OBD-II reader (Bluetooth LE or Classic, read-only, cars only) adds live data to car results; launcher shortcuts and the Active Repair notification follow the repair in progress. In the app, offline: the diagnosis engine runs in TensorFlow Lite on the phone and produces a result (match strength, safety warning, parts and tools, repair guides), which goes into History, Projects, Worksheets and the Garage. Online: engine packs from a signed catalog are checked on the phone before they replace the engine, and an optional fixin account handles sign-in, backup and restore.">
</p>

The middle column runs entirely on the phone, so a diagnosis works with no signal: in a garage, a basement or on the water. New engines arrive as packs listed in a catalog signed with Ed25519, with a SHA-256 for every file; the public copy is [fixin-model-updates](https://github.com/MatthewMcLellan/fixin-model-updates).

## Built for Android

Each fixin app follows its own platform's conventions. On Android, that means:

| Android feature | How fixin uses it |
| --- | --- |
| **Photo Picker and the camera app** | Photos come in without a camera or storage permission |
| **Share target** | "Diagnose with fixin" appears when you share a photo from another app |
| **Launcher shortcuts** | Diagnose, Describe and History, plus "Continue" for the repair in progress |
| **Active Repair notification** | The current worksheet step, a progress bar and a Done button; on Android 16 it asks to be shown as a Live Update |
| **Per-app language** | The app follows the phone's language, including the per-app language Android 13 and later let you set |
| **Bluetooth LE and Classic** | Works with both kinds of OBD-II reader, including Classic-only ELM327 clones |

## Engineering highlights

- **The diagnosis needs no connection.** The photo engine, the text models and the repair-guide library all ship inside the app, and the engine runs in TensorFlow Lite on the phone. A fresh install can diagnose before it has ever connected.
- **Two Bluetooth stacks behind one interface.** Bluetooth LE and Classic serial readers sit behind the same transport, so the cheap Classic-only ELM327 clones that an iPhone can't talk to work here. The decoder that turns a reader's replies into codes and live data is made of pure functions, tested without Bluetooth, a reader or a car.
- **Dependencies chosen for their licences.** For Bluetooth, a commercially licensed package and a GPL one were turned down in favour of BSD-3 and MIT alternatives, and the reasons are written down next to the dependencies.
- **Careful with permissions.** Because photos come through the Photo Picker and the camera app, fixin needs no camera or storage permission. A photo shared from another app stays only in the cache and is deleted after use or within an hour. Notification permission is asked the first time a notification would help, never at launch.
- **Region, not language.** The nine languages follow the phone live, with no restart. The emergency number and the units for engine data follow the phone's region instead, because they depend on where you are, not what you read: a German-language phone set to the US gets 911 and °F.
- **Tested.** About 1,150 test cases, 124 of them widget tests, in about 100 test files. Pure-Dart controllers, such as the one behind the Active Repair notification, are driven with fakes and a fake clock. Accessibility work includes screen-reader labels and respecting the system's "remove animations" setting.
- **Every build of main is published.** GitHub Actions builds a signed APK and App Bundle on every push, with the same release script used for store builds, which stops if a build is incomplete. Each build of main goes out as a pre-release APK on two public release pages, [fixin-Android-Release](https://github.com/AM-Solutions-LLC/fixin-Android-Release/releases) and [fixin-releases](https://github.com/MatthewMcLellan/fixin-releases). A manual run makes a build the Latest, and a push never replaces a full release.
- **Store copy is checked against the code.** Each release's notes keep a dated "do not claim on Android" table of tempting lines the code doesn't support yet, and the listing is checked against it before it goes out.

## Tech stack

| | |
| --- | --- |
| **Language and UI** | Dart, Flutter, Material 3 |
| **State and navigation** | Riverpod, go_router |
| **On-device ML** | TensorFlow Lite through `tflite_flutter` |
| **Native Android** | About 1,100 lines of Kotlin for the share target, launcher shortcuts, and the Active Repair notification |
| **Bluetooth** | `universal_ble` (Bluetooth LE) and `flutter_classic_bluetooth` (Classic serial) |
| **Also** | `dio` for networking, `pdf` and `printing` for worksheets, `workmanager` for background work, `flutter_local_notifications` |
| **Build** | Gradle with the Kotlin DSL, Android Gradle Plugin 9, Kotlin 2.3, JDK 21, GitHub Actions |
| **Tests** | `flutter_test` unit and widget tests, `flutter_lints` |

## Selected code

A few short excerpts from the private source, trimmed in places. More in [samples/](samples/).

- Tabs that keep their state and cross-fade, with the widget test ([`fade_indexed_stack.dart`](samples/fade_indexed_stack.dart), [`fade_indexed_stack_test.dart`](samples/fade_indexed_stack_test.dart))
- The emergency number a safety warning gives, by the phone's region ([`emergency_number.dart`](samples/emergency_number.dart))
- Showing metric OBD-II readings in local units ([`measurement_units.dart`](samples/measurement_units.dart))
- Reading OBD-II trouble codes, letting the bus protocol decide the reply's layout ([`obd_trouble_codes.dart`](samples/obd_trouble_codes.dart))

## More from fixin

| | |
| --- | --- |
| [fixin-showcase](https://github.com/AM-Solutions-LLC/fixin-showcase) | What fixin is and how it all fits together |
| [fixin-ios-showcase](https://github.com/AM-Solutions-LLC/fixin-ios-showcase) | fixin for iPhone and iPad |
| [fixin-core-showcase](https://github.com/AM-Solutions-LLC/fixin-core-showcase) | fixin Core for Windows |
| [fixin-web-showcase](https://github.com/AM-Solutions-LLC/fixin-web-showcase) | fixin Web and the API the apps share |
| [fixin-engines-showcase](https://github.com/AM-Solutions-LLC/fixin-engines-showcase) | The on-device diagnosis engines |
| [fixin-admin-showcase](https://github.com/AM-Solutions-LLC/fixin-admin-showcase) | The internal tools behind fixin |
| [fixin-simulators-showcase](https://github.com/AM-Solutions-LLC/fixin-simulators-showcase) | A software car for testing fixin's OBD-II support |

---

<sub>© 2026 AM Solutions, LLC, Seattle, WA. All rights reserved. fixin for Android's source code is not public, and the text and images in this repository may not be reused without permission; see <a href="LICENSE">LICENSE</a>. Android, Google Play and TensorFlow are trademarks of Google LLC. Bluetooth and ELM327 are named only to describe compatible hardware; they are trademarks of their owners.</sub>
