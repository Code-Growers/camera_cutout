import 'package:camera_cutout/camera_cutout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('reads native display geometry', (WidgetTester tester) async {
    final CameraCutoutInfo info = await const CameraCutout().getInfo();

    expect(info.platform, isNot(CameraCutoutPlatformType.unknown));
    expect(info.deviceIdentifier, isNotEmpty);
    expect(info.screenSize.width, greaterThan(0));
    expect(info.screenSize.height, greaterThan(0));
    expect(info.devicePixelRatio, greaterThan(0));
  });
}
