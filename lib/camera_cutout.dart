import 'camera_cutout_platform_interface.dart';
import 'entities/camera_cutout_info.dart';

export 'entities/camera_cutout_geometry.dart';
export 'entities/camera_cutout_info.dart';
export 'entities/camera_cutout_path.dart';

/// Reads the camera cutout geometry of the current device.
class CameraCutout {
  /// Creates a reader. All instances share the same platform implementation.
  const CameraCutout();

  /// Reads the current geometry once.
  ///
  /// On Android this needs an attached activity and otherwise completes with a
  /// `PlatformException`.
  Future<CameraCutoutInfo> getInfo() {
    return CameraCutoutPlatform.instance.getInfo();
  }

  /// Emits the current geometry when listened to, and again after rotation or
  /// other window layout changes.
  Stream<CameraCutoutInfo> get changes {
    return CameraCutoutPlatform.instance.changes;
  }
}
