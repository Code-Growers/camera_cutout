import 'package:flutter/widgets.dart';

import 'camera_cutout_geometry.dart';
import 'serialization.dart';

enum CameraCutoutPlatformType { android, iOS, unknown }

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

  final CameraCutoutPlatformType platform;
  final String deviceIdentifier;
  final String deviceModel;
  final Size screenSize;
  final double devicePixelRatio;
  final EdgeInsets safeInsets;
  final bool isSupported;
  final List<CameraCutoutGeometry> cutouts;

  bool get hasCutout => cutouts.isNotEmpty;

  bool get hasExactPath {
    return cutouts.any(
      (CameraCutoutGeometry item) =>
          item.accuracy == CameraCutoutAccuracy.exact && item.hasPath,
    );
  }
}
