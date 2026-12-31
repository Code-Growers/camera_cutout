# Changelog

## 0.1.2

- Raised the minimum iOS version from 13 to 15, and the minimum Flutter version from 3.38 to 3.47, the first release that itself requires iOS 15. Apps on older Flutter versions keep getting 0.1.1.
- Built the Android part with Android Gradle plugin 9.3.1 and Kotlin 2.4.20, the versions Flutter 3.50 uses.
- The Dart API and the behavior did not change.

## 0.1.1

- Added API documentation for the reader and the geometry models.
- Updated the example to `material_ui` and to the Android build versions Flutter 3.50 requires. It now needs Flutter 3.44 or later. The plugin itself still supports Flutter 3.38.

## 0.1.0

- Added Android camera cutout bounds, exact-path sampling, safe insets, and change events.
- Added the iOS hardware catalog through iPhone 17e with estimated drawable paths.
- Added shared Flutter geometry models and path conversion.
- Added an animated edge-to-edge example application.
- Added Dart, widget, integration, and Android unit tests.
