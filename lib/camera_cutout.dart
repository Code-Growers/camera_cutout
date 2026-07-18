import 'camera_cutout_platform_interface.dart';
import 'entities/camera_cutout_info.dart';

export 'entities/camera_cutout_geometry.dart';
export 'entities/camera_cutout_info.dart';
export 'entities/camera_cutout_path.dart';

class CameraCutout {
  const CameraCutout();

  Future<CameraCutoutInfo> getInfo() {
    return CameraCutoutPlatform.instance.getInfo();
  }

  Stream<CameraCutoutInfo> get changes {
    return CameraCutoutPlatform.instance.changes;
  }
}
