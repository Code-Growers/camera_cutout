import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'camera_cutout_platform_interface.dart';
import 'entities/camera_cutout_info.dart';

class MethodChannelCameraCutout extends CameraCutoutPlatform {
  static const String methodChannelName =
      'tech.codegrowers.camera_cutout/methods';
  static const String eventChannelName =
      'tech.codegrowers.camera_cutout/events';

  @visibleForTesting
  final methodChannel = const MethodChannel(methodChannelName);

  @visibleForTesting
  final eventChannel = const EventChannel(eventChannelName);

  late final Stream<CameraCutoutInfo> _changes = eventChannel
      .receiveBroadcastStream()
      .map(CameraCutoutInfo.fromMap);

  @override
  Future<CameraCutoutInfo> getInfo() async {
    final Object? value = await methodChannel.invokeMethod<Object?>('getInfo');
    return CameraCutoutInfo.fromMap(value);
  }

  @override
  Stream<CameraCutoutInfo> get changes => _changes;
}
