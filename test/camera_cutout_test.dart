import 'dart:ui';

import 'package:camera_cutout/camera_cutout.dart';
import 'package:camera_cutout/camera_cutout_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockCameraCutoutPlatform
    with MockPlatformInterfaceMixin
    implements CameraCutoutPlatform {
  MockCameraCutoutPlatform(this.info);

  final CameraCutoutInfo info;
  final Stream<CameraCutoutInfo> stream =
      const Stream<CameraCutoutInfo>.empty();
  bool getInfoCalled = false;

  @override
  Stream<CameraCutoutInfo> get changes => stream;

  @override
  Future<CameraCutoutInfo> getInfo() async {
    getInfoCalled = true;
    return info;
  }
}

void main() {
  final CameraCutoutInfo info = CameraCutoutInfo.fromMap(_fixture);
  late CameraCutoutPlatform originalPlatform;

  setUp(() {
    originalPlatform = CameraCutoutPlatform.instance;
  });

  tearDown(() {
    CameraCutoutPlatform.instance = originalPlatform;
  });

  test('delegates getInfo to the platform instance', () async {
    final MockCameraCutoutPlatform platform = MockCameraCutoutPlatform(info);
    CameraCutoutPlatform.instance = platform;

    final CameraCutoutInfo result = await const CameraCutout().getInfo();

    expect(result, same(info));
    expect(platform.getInfoCalled, isTrue);
  });

  test('delegates changes to the platform instance', () {
    final MockCameraCutoutPlatform platform = MockCameraCutoutPlatform(info);
    CameraCutoutPlatform.instance = platform;

    expect(const CameraCutout().changes, same(platform.stream));
  });

  test('parses geometry and produces a drawable path', () {
    expect(info.platform, CameraCutoutPlatformType.iOS);
    expect(info.isSupported, isTrue);
    expect(info.hasCutout, isTrue);
    expect(info.hasExactPath, isFalse);
    expect(info.screenSize, const Size(393, 852));
    expect(info.cutouts.single.kind, CameraCutoutKind.dynamicIsland);
    expect(
      info.cutouts.single.path!.toPath().getBounds(),
      const Rect.fromLTWH(133.5, 11, 126, 37),
    );
  });

  test('rejects commands with the wrong point count', () {
    expect(
      () => CameraCutoutPathCommand(
        operation: CameraCutoutPathOperation.cubicTo,
        points: const <Offset>[Offset.zero],
      ),
      throwsArgumentError,
    );
  });
}

const Map<String, Object?> _fixture = <String, Object?>{
  'platform': 'iOS',
  'deviceIdentifier': 'iPhone15,2',
  'deviceModel': 'iPhone 14 Pro',
  'screen': <String, Object?>{'width': 393, 'height': 852},
  'devicePixelRatio': 3,
  'safeInsets': <String, Object?>{
    'top': 59,
    'left': 0,
    'right': 0,
    'bottom': 34,
  },
  'isSupported': true,
  'cutouts': <Object?>[
    <String, Object?>{
      'bounds': <String, Object?>{
        'left': 133.5,
        'top': 11,
        'width': 126,
        'height': 37,
      },
      'kind': 'dynamicIsland',
      'accuracy': 'estimated',
      'path': <Object?>[
        <String, Object?>{
          'operation': 'moveTo',
          'points': <Object?>[133.5, 29.5],
        },
        <String, Object?>{
          'operation': 'lineTo',
          'points': <Object?>[259.5, 29.5],
        },
        <String, Object?>{
          'operation': 'lineTo',
          'points': <Object?>[259.5, 48],
        },
        <String, Object?>{
          'operation': 'lineTo',
          'points': <Object?>[133.5, 48],
        },
        <String, Object?>{
          'operation': 'lineTo',
          'points': <Object?>[133.5, 11],
        },
        <String, Object?>{'operation': 'close', 'points': <Object?>[]},
      ],
    },
  ],
};
