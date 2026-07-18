import Flutter
import UIKit

public final class CameraCutoutPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
    private static let methodChannelName = "tech.codegrowers.camera_cutout/methods"
    private static let eventChannelName = "tech.codegrowers.camera_cutout/events"

    private let catalog = IOSDeviceCutoutCatalog()
    private var eventSink: FlutterEventSink?
    private var notificationTokens: [NSObjectProtocol] = []
    private var pendingEmission: DispatchWorkItem?

    public static func register(with registrar: FlutterPluginRegistrar) {
        let instance = CameraCutoutPlugin()
        let methodChannel = FlutterMethodChannel(
            name: methodChannelName,
            binaryMessenger: registrar.messenger()
        )
        let eventChannel = FlutterEventChannel(
            name: eventChannelName,
            binaryMessenger: registrar.messenger()
        )
        registrar.addMethodCallDelegate(instance, channel: methodChannel)
        eventChannel.setStreamHandler(instance)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "getInfo":
            result(catalog.snapshot())
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    public func onListen(
        withArguments arguments: Any?,
        eventSink events: @escaping FlutterEventSink
    ) -> FlutterError? {
        eventSink = events
        startObserving()
        scheduleEmission(delay: 0)
        return nil
    }

    public func onCancel(withArguments arguments: Any?) -> FlutterError? {
        eventSink = nil
        stopObserving()
        return nil
    }

    deinit {
        stopObserving()
    }

    private func startObserving() {
        guard notificationTokens.isEmpty else { return }
        UIDevice.current.beginGeneratingDeviceOrientationNotifications()
        let center = NotificationCenter.default
        let names: [Notification.Name] = [
            UIDevice.orientationDidChangeNotification,
            UIApplication.didBecomeActiveNotification,
            UIApplication.didChangeStatusBarFrameNotification,
            UIWindow.didBecomeKeyNotification,
        ]
        notificationTokens = names.map { name in
            center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                self?.scheduleEmission()
            }
        }
    }

    private func stopObserving() {
        pendingEmission?.cancel()
        pendingEmission = nil
        let center = NotificationCenter.default
        notificationTokens.forEach(center.removeObserver)
        notificationTokens.removeAll()
        UIDevice.current.endGeneratingDeviceOrientationNotifications()
    }

    private func scheduleEmission(delay: TimeInterval = 0.05) {
        pendingEmission?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            guard let self, let eventSink else { return }
            eventSink(catalog.snapshot())
        }
        pendingEmission = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: workItem)
    }
}

private final class IOSDeviceCutoutCatalog {
    private struct CutoutTemplate {
        let kind: String
        let width: CGFloat
        let height: CGFloat
        let top: CGFloat
    }

    private struct DeviceProfile {
        let name: String
        let cutout: CutoutTemplate?
    }

    private struct PathCommand {
        let operation: String
        let points: [CGPoint]

        func map(_ transform: (CGPoint) -> CGPoint) -> PathCommand {
            return PathCommand(operation: operation, points: points.map(transform))
        }

        var dictionary: [String: Any] {
            return [
                "operation": operation,
                "points": points.flatMap { [$0.x, $0.y] },
            ]
        }
    }

    private enum ScreenTransform {
        case portrait
        case portraitUpsideDown
        case landscapeLeft
        case landscapeRight
    }

    private static let classicOLEDNotch = CutoutTemplate(
        kind: "notch",
        width: 223,
        height: 30,
        top: 0
    )
    private static let classicLCDNotch = CutoutTemplate(
        kind: "notch",
        width: 246,
        height: 33,
        top: 0
    )
    private static let twelveMiniNotch = CutoutTemplate(
        kind: "notch",
        width: 242,
        height: 34,
        top: 0
    )
    private static let twelveNotch = CutoutTemplate(
        kind: "notch",
        width: 222,
        height: 32,
        top: 0
    )
    private static let compactMiniNotch = CutoutTemplate(
        kind: "notch",
        width: 189,
        height: 38,
        top: 0
    )
    private static let compactNotch = CutoutTemplate(
        kind: "notch",
        width: 176,
        height: 34,
        top: 0
    )
    private static let dynamicIsland = CutoutTemplate(
        kind: "dynamicIsland",
        width: 126,
        height: 37,
        top: 11
    )

    private static let devices: [String: DeviceProfile] = {
        var devices: [String: DeviceProfile] = [:]

        func add(
            _ identifiers: [String],
            name: String,
            cutout: CutoutTemplate? = nil
        ) {
            identifiers.forEach { devices[$0] = DeviceProfile(name: name, cutout: cutout) }
        }

        add(["iPhone3,1", "iPhone3,2", "iPhone3,3"], name: "iPhone 4")
        add(["iPhone4,1"], name: "iPhone 4s")
        add(["iPhone5,1", "iPhone5,2"], name: "iPhone 5")
        add(["iPhone5,3", "iPhone5,4"], name: "iPhone 5c")
        add(["iPhone6,1", "iPhone6,2"], name: "iPhone 5s")
        add(["iPhone7,2"], name: "iPhone 6")
        add(["iPhone7,1"], name: "iPhone 6 Plus")
        add(["iPhone8,1"], name: "iPhone 6s")
        add(["iPhone8,2"], name: "iPhone 6s Plus")
        add(["iPhone8,4"], name: "iPhone SE")
        add(["iPhone9,1", "iPhone9,3"], name: "iPhone 7")
        add(["iPhone9,2", "iPhone9,4"], name: "iPhone 7 Plus")
        add(["iPhone10,1", "iPhone10,4"], name: "iPhone 8")
        add(["iPhone10,2", "iPhone10,5"], name: "iPhone 8 Plus")
        add(
            ["iPhone10,3", "iPhone10,6"],
            name: "iPhone X",
            cutout: classicOLEDNotch
        )
        add(["iPhone11,2"], name: "iPhone XS", cutout: classicOLEDNotch)
        add(
            ["iPhone11,4", "iPhone11,6"],
            name: "iPhone XS Max",
            cutout: classicOLEDNotch
        )
        add(["iPhone11,8"], name: "iPhone XR", cutout: classicLCDNotch)
        add(["iPhone12,1"], name: "iPhone 11", cutout: classicLCDNotch)
        add(["iPhone12,3"], name: "iPhone 11 Pro", cutout: classicOLEDNotch)
        add(["iPhone12,5"], name: "iPhone 11 Pro Max", cutout: classicOLEDNotch)
        add(["iPhone12,8"], name: "iPhone SE (2nd generation)")
        add(["iPhone13,1"], name: "iPhone 12 mini", cutout: twelveMiniNotch)
        add(["iPhone13,2"], name: "iPhone 12", cutout: twelveNotch)
        add(["iPhone13,3"], name: "iPhone 12 Pro", cutout: twelveNotch)
        add(["iPhone13,4"], name: "iPhone 12 Pro Max", cutout: twelveNotch)
        add(["iPhone14,2"], name: "iPhone 13 Pro", cutout: compactNotch)
        add(["iPhone14,3"], name: "iPhone 13 Pro Max", cutout: compactNotch)
        add(["iPhone14,4"], name: "iPhone 13 mini", cutout: compactMiniNotch)
        add(["iPhone14,5"], name: "iPhone 13", cutout: compactNotch)
        add(["iPhone14,6"], name: "iPhone SE (3rd generation)")
        add(["iPhone14,7"], name: "iPhone 14", cutout: compactNotch)
        add(["iPhone14,8"], name: "iPhone 14 Plus", cutout: compactNotch)
        add(["iPhone15,2"], name: "iPhone 14 Pro", cutout: dynamicIsland)
        add(["iPhone15,3"], name: "iPhone 14 Pro Max", cutout: dynamicIsland)
        add(["iPhone15,4"], name: "iPhone 15", cutout: dynamicIsland)
        add(["iPhone15,5"], name: "iPhone 15 Plus", cutout: dynamicIsland)
        add(["iPhone16,1"], name: "iPhone 15 Pro", cutout: dynamicIsland)
        add(["iPhone16,2"], name: "iPhone 15 Pro Max", cutout: dynamicIsland)
        add(["iPhone17,1"], name: "iPhone 16 Pro", cutout: dynamicIsland)
        add(["iPhone17,2"], name: "iPhone 16 Pro Max", cutout: dynamicIsland)
        add(["iPhone17,3"], name: "iPhone 16", cutout: dynamicIsland)
        add(["iPhone17,4"], name: "iPhone 16 Plus", cutout: dynamicIsland)
        add(["iPhone17,5"], name: "iPhone 16e", cutout: compactNotch)
        add(["iPhone18,1"], name: "iPhone 17 Pro", cutout: dynamicIsland)
        add(["iPhone18,2"], name: "iPhone 17 Pro Max", cutout: dynamicIsland)
        add(["iPhone18,3"], name: "iPhone 17", cutout: dynamicIsland)
        add(["iPhone18,4"], name: "iPhone Air", cutout: dynamicIsland)
        add(["iPhone18,5"], name: "iPhone 17e", cutout: compactNotch)

        return devices
    }()

    func snapshot() -> [String: Any] {
        let window = activeWindow()
        let screenBounds = window?.bounds ?? UIScreen.main.bounds
        let safeInsets = window?.safeAreaInsets ?? .zero
        let scale = window?.screen.scale ?? UIScreen.main.scale
        let identifier = deviceIdentifier()
        let profile = Self.devices[identifier]
        let knownWithoutProfile = identifier.hasPrefix("iPad") || identifier.hasPrefix("iPod")
        let isSupported = profile != nil || knownWithoutProfile
        let deviceModel = profile?.name ?? UIDevice.current.model
        let cutouts = profile?.cutout.map {
            [geometry(
                template: $0,
                screenBounds: screenBounds,
                safeInsets: safeInsets,
                interfaceOrientation: window?.windowScene?.interfaceOrientation
            )]
        } ?? []

        return [
            "platform": "iOS",
            "deviceIdentifier": identifier,
            "deviceModel": deviceModel,
            "screen": [
                "width": screenBounds.width,
                "height": screenBounds.height,
            ],
            "devicePixelRatio": scale,
            "safeInsets": [
                "top": safeInsets.top,
                "left": safeInsets.left,
                "right": safeInsets.right,
                "bottom": safeInsets.bottom,
            ],
            "isSupported": isSupported,
            "cutouts": cutouts,
        ]
    }

    private func geometry(
        template: CutoutTemplate,
        screenBounds: CGRect,
        safeInsets: UIEdgeInsets,
        interfaceOrientation: UIInterfaceOrientation?
    ) -> [String: Any] {
        let portraitWidth = min(screenBounds.width, screenBounds.height)
        let portraitHeight = max(screenBounds.width, screenBounds.height)
        let portraitBounds = CGRect(
            x: (portraitWidth - template.width) / 2,
            y: template.top,
            width: template.width,
            height: template.height
        )
        let transform = screenTransform(
            screenBounds: screenBounds,
            safeInsets: safeInsets,
            interfaceOrientation: interfaceOrientation
        )
        let pointTransform: (CGPoint) -> CGPoint = { point in
            self.transform(
                point,
                using: transform,
                portraitWidth: portraitWidth,
                portraitHeight: portraitHeight
            )
        }
        let bounds = transformedBounds(portraitBounds, transform: pointTransform)
        let commands = pathCommands(template: template, bounds: portraitBounds)
            .map { $0.map(pointTransform).dictionary }

        return [
            "bounds": [
                "left": bounds.minX,
                "top": bounds.minY,
                "width": bounds.width,
                "height": bounds.height,
            ],
            "kind": template.kind,
            "accuracy": "estimated",
            "path": commands,
        ]
    }

    private func pathCommands(
        template: CutoutTemplate,
        bounds: CGRect
    ) -> [PathCommand] {
        if template.kind == "dynamicIsland" {
            return capsulePath(bounds)
        }
        return notchPath(bounds)
    }

    private func notchPath(_ bounds: CGRect) -> [PathCommand] {
        let left = bounds.minX
        let right = bounds.maxX
        let top = bounds.minY
        let bottom = bounds.maxY
        let width = bounds.width
        let height = bounds.height

        return [
            PathCommand(operation: "moveTo", points: [CGPoint(x: left, y: top)]),
            PathCommand(
                operation: "lineTo",
                points: [CGPoint(x: left, y: top + height * 0.18)]
            ),
            PathCommand(
                operation: "cubicTo",
                points: [
                    CGPoint(x: left, y: top + height * 0.72),
                    CGPoint(x: left + width * 0.055, y: bottom),
                    CGPoint(x: left + width * 0.16, y: bottom),
                ]
            ),
            PathCommand(
                operation: "lineTo",
                points: [CGPoint(x: right - width * 0.16, y: bottom)]
            ),
            PathCommand(
                operation: "cubicTo",
                points: [
                    CGPoint(x: right - width * 0.055, y: bottom),
                    CGPoint(x: right, y: top + height * 0.72),
                    CGPoint(x: right, y: top + height * 0.18),
                ]
            ),
            PathCommand(operation: "lineTo", points: [CGPoint(x: right, y: top)]),
            PathCommand(operation: "close", points: []),
        ]
    }

    private func capsulePath(_ bounds: CGRect) -> [PathCommand] {
        let radius = bounds.height / 2
        let control = radius * 0.5522847498
        let left = bounds.minX
        let right = bounds.maxX
        let top = bounds.minY
        let bottom = bounds.maxY
        let centerY = bounds.midY

        return [
            PathCommand(operation: "moveTo", points: [CGPoint(x: left + radius, y: top)]),
            PathCommand(operation: "lineTo", points: [CGPoint(x: right - radius, y: top)]),
            PathCommand(
                operation: "cubicTo",
                points: [
                    CGPoint(x: right - radius + control, y: top),
                    CGPoint(x: right, y: centerY - control),
                    CGPoint(x: right, y: centerY),
                ]
            ),
            PathCommand(
                operation: "cubicTo",
                points: [
                    CGPoint(x: right, y: centerY + control),
                    CGPoint(x: right - radius + control, y: bottom),
                    CGPoint(x: right - radius, y: bottom),
                ]
            ),
            PathCommand(operation: "lineTo", points: [CGPoint(x: left + radius, y: bottom)]),
            PathCommand(
                operation: "cubicTo",
                points: [
                    CGPoint(x: left + radius - control, y: bottom),
                    CGPoint(x: left, y: centerY + control),
                    CGPoint(x: left, y: centerY),
                ]
            ),
            PathCommand(
                operation: "cubicTo",
                points: [
                    CGPoint(x: left, y: centerY - control),
                    CGPoint(x: left + radius - control, y: top),
                    CGPoint(x: left + radius, y: top),
                ]
            ),
            PathCommand(operation: "close", points: []),
        ]
    }

    private func screenTransform(
        screenBounds: CGRect,
        safeInsets: UIEdgeInsets,
        interfaceOrientation: UIInterfaceOrientation?
    ) -> ScreenTransform {
        if screenBounds.width <= screenBounds.height {
            return interfaceOrientation == .portraitUpsideDown ? .portraitUpsideDown : .portrait
        }
        if safeInsets.left > safeInsets.right {
            return .landscapeLeft
        }
        if safeInsets.right > safeInsets.left {
            return .landscapeRight
        }
        return interfaceOrientation == .landscapeRight ? .landscapeRight : .landscapeLeft
    }

    private func transform(
        _ point: CGPoint,
        using transform: ScreenTransform,
        portraitWidth: CGFloat,
        portraitHeight: CGFloat
    ) -> CGPoint {
        switch transform {
        case .portrait:
            return point
        case .portraitUpsideDown:
            return CGPoint(x: portraitWidth - point.x, y: portraitHeight - point.y)
        case .landscapeLeft:
            return CGPoint(x: point.y, y: portraitWidth - point.x)
        case .landscapeRight:
            return CGPoint(x: portraitHeight - point.y, y: point.x)
        }
    }

    private func transformedBounds(
        _ bounds: CGRect,
        transform: (CGPoint) -> CGPoint
    ) -> CGRect {
        let points = [
            CGPoint(x: bounds.minX, y: bounds.minY),
            CGPoint(x: bounds.maxX, y: bounds.minY),
            CGPoint(x: bounds.minX, y: bounds.maxY),
            CGPoint(x: bounds.maxX, y: bounds.maxY),
        ].map(transform)
        let xValues = points.map(\.x)
        let yValues = points.map(\.y)
        guard
            let minX = xValues.min(),
            let maxX = xValues.max(),
            let minY = yValues.min(),
            let maxY = yValues.max()
        else {
            return .zero
        }
        return CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
    }

    private func activeWindow() -> UIWindow? {
        return UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .filter { $0.activationState == .foregroundActive || $0.activationState == .foregroundInactive }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)
    }

    private func deviceIdentifier() -> String {
        if let simulatorIdentifier = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] {
            return simulatorIdentifier
        }
        var systemInfo = utsname()
        uname(&systemInfo)
        return withUnsafePointer(to: &systemInfo.machine) { pointer in
            pointer.withMemoryRebound(to: CChar.self, capacity: 1) {
                String(cString: $0)
            }
        }
    }
}
