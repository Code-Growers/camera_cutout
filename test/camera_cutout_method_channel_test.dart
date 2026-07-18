import 'package:camera_cutout/camera_cutout_method_channel.dart';
import 'package:camera_cutout/camera_cutout_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel(
    MethodChannelCameraCutout.methodChannelName,
  );
  final TestDefaultBinaryMessenger messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  test('is the default platform implementation', () {
    expect(CameraCutoutPlatform.instance, isA<MethodChannelCameraCutout>());
  });

  test('uses the namespaced method and event channels', () {
    final MethodChannelCameraCutout platform = MethodChannelCameraCutout();

    expect(
      platform.methodChannel.name,
      'tech.codegrowers.camera_cutout/methods',
    );
    expect(platform.eventChannel.name, 'tech.codegrowers.camera_cutout/events');
  });

  test('decodes the native response', () async {
    messenger.setMockMethodCallHandler(channel, (MethodCall call) async {
      expect(call.method, 'getInfo');
      return _emptyFixture;
    });

    final info = await MethodChannelCameraCutout().getInfo();

    expect(info.deviceIdentifier, 'sdk_gphone64_arm64');
    expect(info.hasCutout, isFalse);
    expect(info.isSupported, isTrue);
  });
}

const Map<String, Object?> _emptyFixture = <String, Object?>{
  'platform': 'android',
  'deviceIdentifier': 'sdk_gphone64_arm64',
  'deviceModel': 'Google sdk_gphone64_arm64',
  'screen': <String, Object?>{'width': 412, 'height': 915},
  'devicePixelRatio': 2.625,
  'safeInsets': <String, Object?>{'top': 0, 'left': 0, 'right': 0, 'bottom': 0},
  'isSupported': true,
  'cutouts': <Object?>[],
};
