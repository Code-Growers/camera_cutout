import 'dart:ui';

import 'camera_cutout_path.dart';
import 'serialization.dart';

/// The shape family of a camera cutout.
enum CameraCutoutKind { notch, holePunch, dynamicIsland, unknown }

/// How closely a [CameraCutoutGeometry] matches the real cutout.
///
/// Values are [exact] for a path reported by the system, [estimated] for a shape
/// from the bundled iOS catalog, and [boundsOnly] when there is no path.
enum CameraCutoutAccuracy { exact, estimated, boundsOnly }

/// The position and shape of a single camera cutout.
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

  /// The bounding box in logical pixels, relative to the application window.
  final Rect bounds;

  /// The shape family of the cutout.
  final CameraCutoutKind kind;

  /// How closely [bounds] and [path] match the real cutout.
  final CameraCutoutAccuracy accuracy;

  /// The outline of the cutout, or null when only [bounds] are known.
  final CameraCutoutPath? path;

  /// Whether [path] is available and not empty.
  bool get hasPath => path != null && !path!.isEmpty;
}
