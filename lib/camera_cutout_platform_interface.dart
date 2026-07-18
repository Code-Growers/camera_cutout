import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'camera_cutout_method_channel.dart';
import 'entities/camera_cutout_info.dart';

abstract class CameraCutoutPlatform extends PlatformInterface {
  CameraCutoutPlatform() : super(token: _token);

  static final Object _token = Object();

  static CameraCutoutPlatform _instance = MethodChannelCameraCutout();

  static CameraCutoutPlatform get instance => _instance;

  static set instance(CameraCutoutPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<CameraCutoutInfo> getInfo() {
    throw UnimplementedError('getInfo() has not been implemented.');
  }

  Stream<CameraCutoutInfo> get changes {
    throw UnimplementedError('changes has not been implemented.');
  }
}
