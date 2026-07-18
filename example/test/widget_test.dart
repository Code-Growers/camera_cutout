import 'package:camera_cutout/camera_cutout_method_channel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:camera_cutout_example/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel methodChannel = MethodChannel(
    MethodChannelCameraCutout.methodChannelName,
  );
  const MethodChannel eventChannel = MethodChannel(
    MethodChannelCameraCutout.eventChannelName,
  );
  final TestDefaultBinaryMessenger messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    messenger.setMockMethodCallHandler(methodChannel, (MethodCall call) async {
      return _fixture;
    });
    messenger.setMockMethodCallHandler(eventChannel, (MethodCall call) async {
      return null;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(methodChannel, null);
    messenger.setMockMethodCallHandler(eventChannel, null);
  });

  testWidgets('shows the known no-cutout state', (WidgetTester tester) async {
    await tester.pumpWidget(const CameraCutoutExampleApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('CAMERA CUTOUT'), findsOneWidget);
    expect(find.text('No camera cutout detected'), findsOneWidget);
    expect(find.text('iPhone SE'), findsOneWidget);
  });
}

const Map<String, Object?> _fixture = <String, Object?>{
  'platform': 'iOS',
  'deviceIdentifier': 'iPhone14,6',
  'deviceModel': 'iPhone SE',
  'screen': <String, Object?>{'width': 375, 'height': 667},
  'devicePixelRatio': 2,
  'safeInsets': <String, Object?>{
    'top': 20,
    'left': 0,
    'right': 0,
    'bottom': 0,
  },
  'isSupported': true,
  'cutouts': <Object?>[],
};
