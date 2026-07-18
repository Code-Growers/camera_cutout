import Flutter
import XCTest

@testable import camera_cutout

final class RunnerTests: XCTestCase {
    func testGetInfoReturnsGeometryEnvelope() {
        let plugin = CameraCutoutPlugin()
        let call = FlutterMethodCall(methodName: "getInfo", arguments: nil)
        let resultExpectation = expectation(description: "getInfo result")

        plugin.handle(call) { result in
            let envelope = result as? [String: Any]
            XCTAssertEqual(envelope?["platform"] as? String, "iOS")
            XCTAssertNotNil(envelope?["deviceIdentifier"] as? String)
            XCTAssertNotNil(envelope?["screen"] as? [String: Any])
            XCTAssertNotNil(envelope?["cutouts"] as? [[String: Any]])
            resultExpectation.fulfill()
        }

        waitForExpectations(timeout: 1)
    }
}
