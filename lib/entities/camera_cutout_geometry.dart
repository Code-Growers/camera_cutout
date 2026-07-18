import 'dart:ui';

import 'camera_cutout_path.dart';
import 'serialization.dart';

enum CameraCutoutKind { notch, holePunch, dynamicIsland, unknown }

enum CameraCutoutAccuracy { exact, estimated, boundsOnly }

class CameraCutoutGeometry {
  const CameraCutoutGeometry({
    required this.bounds,
    required this.kind,
    required this.accuracy,
    this.path,
  });

  factory CameraCutoutGeometry.fromMap(Object? value) {
    final Map<String, Object?> map = readMap(value);
    final Map<String, Object?> bounds = readMap(map['bounds']);
    final Object? path = map['path'];
    return CameraCutoutGeometry(
      bounds: Rect.fromLTWH(
        readDouble(bounds['left']),
        readDouble(bounds['top']),
        readDouble(bounds['width']),
        readDouble(bounds['height']),
      ),
      kind: CameraCutoutKind.values.firstWhere(
        (CameraCutoutKind item) => item.name == map['kind'],
        orElse: () => CameraCutoutKind.unknown,
      ),
      accuracy: CameraCutoutAccuracy.values.firstWhere(
        (CameraCutoutAccuracy item) => item.name == map['accuracy'],
        orElse: () => CameraCutoutAccuracy.boundsOnly,
      ),
      path: path == null ? null : CameraCutoutPath.fromMap(path),
    );
  }

  final Rect bounds;
  final CameraCutoutKind kind;
  final CameraCutoutAccuracy accuracy;
  final CameraCutoutPath? path;

  bool get hasPath => path != null && !path!.isEmpty;
}
