import 'package:flutter/widgets.dart';

import 'camera_cutout_geometry.dart';
import 'serialization.dart';

/// The platform that reported a [CameraCutoutInfo].
enum CameraCutoutPlatformType { android, iOS, unknown }

/// A snapshot of the camera cutouts and the window they belong to.
class CameraCutoutInfo {
  CameraCutoutInfo({
    required this.platform,
    required this.deviceIdentifier,
    required this.deviceModel,
    required this.screenSize,
    required this.devicePixelRatio,
    required this.safeInsets,
    required this.isSupported,
    Iterable<CameraCutoutGeometry> cutouts = const <CameraCutoutGeometry>[],
  }) : cutouts = List<CameraCutoutGeometry>.unmodifiable(cutouts);

  factory CameraCutoutInfo.fromMap(Object? value) {
    final Map<String, Object?> map = readMap(value);
    final Map<String, Object?> screen = readMap(map['screen']);
    final Map<String, Object?> insets = readMap(map['safeInsets']);
    return CameraCutoutInfo(
      platform: CameraCutoutPlatformType.values.firstWhere(
        (CameraCutoutPlatformType item) => item.name == map['platform'],
        orElse: () => CameraCutoutPlatformType.unknown,
      ),
      deviceIdentifier: readString(map['deviceIdentifier']),
      deviceModel: readString(map['deviceModel']),
      screenSize: Size(
        readDouble(screen['width']),
        readDouble(screen['height']),
      ),
      devicePixelRatio: readDouble(map['devicePixelRatio'], 1),
      safeInsets: EdgeInsets.fromLTRB(
        readDouble(insets['left']),
        readDouble(insets['top']),
        readDouble(insets['right']),
        readDouble(insets['bottom']),
      ),
      isSupported: readBool(map['isSupported']),
      cutouts: readList(
        map['cutouts'] ?? const <Object?>[],
      ).map(CameraCutoutGeometry.fromMap),
    );
  }

  /// The platform that reported this snapshot.
  final CameraCutoutPlatformType platform;

  /// The hardware identifier, such as `iPhone18,1`, or `Build.DEVICE` on Android.
  final String deviceIdentifier;

  /// A readable device name, such as `iPhone 17 Pro`.
  final String deviceModel;

  /// The size of the application window in logical pixels.
  final Size screenSize;

  /// The number of physical pixels per logical pixel.
  final double devicePixelRatio;

  /// The insets in logical pixels that keep content clear of the cutout.
  ///
  /// On iOS these are the safe area insets of the window, which also cover system
  /// UI such as the home indicator.
  final EdgeInsets safeInsets;

  /// Whether cutouts can be detected on this device.
  ///
  /// This is false below Android 9 and on iPhones missing from the bundled
  /// catalog. An empty [cutouts] list means "no cutout" only when this is true.
  final bool isSupported;

  /// The detected cutouts. The list is unmodifiable.
  final List<CameraCutoutGeometry> cutouts;

  /// Whether at least one cutout was detected.
  bool get hasCutout => cutouts.isNotEmpty;

  /// Whether at least one cutout has a drawable path reported by the system.
  bool get hasExactPath {
    return cutouts.any(
      (CameraCutoutGeometry item) =>
          item.accuracy == CameraCutoutAccuracy.exact && item.hasPath,
    );
  }
}
