import Auth0

#if os(iOS)
import Flutter
#else
import FlutterMacOS
#endif

// Includes a future `session_expiry` claim (Unix seconds; 4102444800 =
// 2100-01-01) so the fully-populated credentials fixtures exercise the IPSIE
// session-expiry serialization while keeping the ceiling valid: the native
// CredentialsManager enforces this claim, so a past value would make it treat
// the stored credentials as expired and skip renewal. The value stays below
// the native `(0, 10_000_000_000)` bound, so it is read as a valid seconds
// ceiling rather than rejected as a millisecond value.
let testIdToken = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJmb28iLCJuYW1lIjoiYmFyIiwiZW1haWwiOiJmb29AZXhhbXBsZS5"
    + "jb20iLCJlbWFpbF92ZXJpZmllZCI6dHJ1ZSwicGljdHVyZSI6Imh0dHBzOi8vZXhhbXBsZS5jb20vcGljdHVyZSIsInVwZGF0ZWRfYXQiOiIyMDI"
    + "yLTA0LTE1VDAzOjE1OjUxLjc4N1oiLCJzZXNzaW9uX2V4cGlyeSI6NDEwMjQ0NDgwMH0.sig"

// MARK: - Foundation Mocks

let mockURL = URL(string: "https://example.com")!
let mockURLSession = { () -> URLSession in
    let configuration = URLSessionConfiguration.default
    configuration.protocolClasses?.insert(MockURLProtocol.self, at: 0)
    return URLSession(configuration: configuration)
}()

class MockURLProtocol: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool {
        return true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        return URLRequest(url: mockURL)
    }

    override func startLoading() {
        let response = HTTPURLResponse(url: mockURL, statusCode: 200, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data())
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

// MARK: - Auth0.swift Mocks

struct MockRequest<T: Sendable, E: Auth0APIError>: Requestable {
    let result: Result<T, E>

    func parameters(_ extraParameters: [String: Any]) -> any Requestable<T, E> { self }
    func headers(_ extraHeaders: [String: String]) -> any Requestable<T, E> { self }
    func requestValidators(_ extraValidators: [RequestValidator]) -> any Requestable<T, E> { self }

    func start(_ callback: @escaping @MainActor (Result<T, E>) -> Void) {
        Task { @MainActor in callback(result) }
    }
}

struct MockTokenRequest<T: Sendable, E: Auth0APIError>: TokenRequestable {
    let result: Result<T, E>

    func validateClaims() -> any TokenRequestable<T, E> { self }
    func withLeeway(_ leeway: Int) -> any TokenRequestable<T, E> { self }
    func withIssuer(_ issuer: String) -> any TokenRequestable<T, E> { self }
    func withNonce(_ nonce: String?) -> any TokenRequestable<T, E> { self }
    func withMaxAge(_ maxAge: Int?) -> any TokenRequestable<T, E> { self }
    func withOrganization(_ organization: String?) -> any TokenRequestable<T, E> { self }

    func parameters(_ extraParameters: [String: Any]) -> any Requestable<T, E> { self }
    func headers(_ extraHeaders: [String: String]) -> any Requestable<T, E> { self }
    func requestValidators(_ extraValidators: [RequestValidator]) -> any Requestable<T, E> { self }

    func start(_ callback: @escaping @MainActor (Result<T, E>) -> Void) {
        Task { @MainActor in callback(result) }
    }
}

struct MockError: Error {}

struct MockAuth0Error: Auth0Error {
    var debugDescription: String
    var cause: Error?
}

struct MockAuth0APIError: Auth0APIError, @unchecked Sendable {
    var info: [String: Any]
    var code: String
    var statusCode: Int
    var debugDescription: String
    var cause: Error?

    init(info: [String: Any], statusCode: Int, cause: Error?) {
        self.info = info
        self.code = ""
        self.statusCode = statusCode
        self.debugDescription = ""
        self.cause = cause
    }

    init(info: [String: Any], statusCode: Int) {
        self.init(info: info, statusCode: statusCode, cause: nil)
    }
}

// MARK: - Flutter Mocks

class SpyFlutterPlugin: NSObject, FlutterPlugin {
    static var calledRegister = false

    static func register(with registrar: FlutterPluginRegistrar) {
        calledRegister = true
    }
}

class MockBinaryMessenger: NSObject, FlutterBinaryMessenger {
    func send(onChannel channel: String, message: Data?) {}

    func send(onChannel channel: String, message: Data?, binaryReply: FlutterBinaryReply?) {}

    func setMessageHandlerOnChannel(_ channel: String, binaryMessageHandler: FlutterBinaryMessageHandler?) ->
                                    FlutterBinaryMessengerConnection {
        return 0
    }

    func cleanUpConnection(_ connection: FlutterBinaryMessengerConnection) {}
}

class MockTextureRegistry: NSObject, FlutterTextureRegistry {
    func register(_ texture: FlutterTexture) -> Int64 {
        return 0
    }

    func textureFrameAvailable(_ textureId: Int64) {}

    func unregisterTexture(_ textureId: Int64) {}
}

class SpyPluginRegistrar: NSObject, FlutterPluginRegistrar {
    #if os(iOS)
    var viewController: UIViewController?

    func messenger() -> FlutterBinaryMessenger {
        return MockBinaryMessenger()
    }

    func textures() -> FlutterTextureRegistry {
        return MockTextureRegistry()
    }

    func addApplicationDelegate(_ delegate: FlutterPlugin) {}

    func addSceneDelegate(_ delegate: FlutterSceneLifeCycleDelegate) {}

    func register(_ factory: FlutterPlatformViewFactory,
                  withId: String,
                  gestureRecognizersBlockingPolicy: FlutterPlatformViewGestureRecognizersBlockingPolicy) {}

    #else
    var view: NSView?
    var viewController: NSViewController?

    let messenger: FlutterBinaryMessenger = MockBinaryMessenger()

    let textures: FlutterTextureRegistry = MockTextureRegistry()

    func addApplicationDelegate(_ delegate: FlutterAppLifecycleDelegate) {}
    #endif

    private(set) var delegate: FlutterPlugin?

    let engineIdentifier: Int64 = 0

    func register(_ factory: FlutterPlatformViewFactory, withId: String) {}

    func publish(_ value: NSObject) {}

    func valuePublished(byPlugin pluginKey: String) -> NSObject? {
        return nil
    }

    func lookupKey(forAsset asset: String) -> String {
        return ""
    }

    func lookupKey(forAsset: String, fromPackage: String) -> String {
        return ""
    }

    func addMethodCallDelegate(_ delegate: FlutterPlugin, channel: FlutterMethodChannel) {
        self.delegate = delegate
    }
}
