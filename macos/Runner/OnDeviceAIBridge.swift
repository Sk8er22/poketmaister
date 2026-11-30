import Foundation
import FirebaseCore
import FirebaseAILogic
import FirebaseAppCheck
#if os(iOS)
import Flutter
#elseif os(macOS)
import FlutterMacOS
#endif

private final class PoketAppCheckFactory: NSObject, AppCheckProviderFactory {
  func createProvider(with app: FirebaseApp) -> AppCheckProvider? {
    if #available(iOS 14.0, macOS 14.0, *) {
      return AppAttestProvider(app: app)
    }
    return nil
  }
}

/// Single-provider, on-device Firebase AI Logic bridge. No cloud model is created.
final class OnDeviceAIBridge {
  private let channel: FlutterMethodChannel
  private let appName = "poketmaister-on-device"
  private var configured = false
  private var configuredIdentity: String?
  private var generations: [String: Task<Void, Never>] = [:]

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "org.example.poketmaister/on_device_ai", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { result(FlutterError(code: "unavailable", message: "Adapter unavailable", details: nil)); return }
      self.handle(call, result: result)
    }
  }

  private func options(_ args: [String: Any]) -> FirebaseOptions? {
    #if os(iOS)
    let platformKey = "iosAppId"
    #else
    let platformKey = "macosAppId"
    #endif
    guard let apiKey = args["apiKey"] as? String, !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
          let projectId = args["projectId"] as? String, !projectId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
          let appId = args[platformKey] as? String, appId.hasPrefix("1:"), appId.contains(":ios:"),
          let sender = args["messagingSenderId"] as? String, !sender.isEmpty,
          appId.hasPrefix("1:\(sender):ios:") else { return nil }
    let options = FirebaseOptions(googleAppID: appId, gcmSenderID: sender)
    options.apiKey = apiKey
    options.projectID = projectId
    if let bundle = Bundle.main.bundleIdentifier { options.bundleID = bundle }
    return options
  }

  private func status() -> String {
    if #available(iOS 26.0, macOS 26.0, *) {
      switch FirebaseAI.SystemLanguageModel.default.availability {
      case .available: return "ready"
      case .unavailable(.modelNotReady): return "downloadable"
      case .unavailable(.appleIntelligenceNotEnabled): return "disabled"
      case .unavailable: return "unavailable"
      @unknown default: return "unavailable"
      }
    }
    return "unavailable"
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "status", "prepare":
      guard let args = call.arguments as? [String: Any], let options = options(args) else { result("configurationRequired"); return }
      let identity = "\(options.googleAppID)|\(options.projectID ?? "")|\(options.gcmSenderID)|\(options.apiKey ?? "")"
      if let previous = configuredIdentity, previous != identity { result("configurationRequired"); return }
      #if !DEBUG
      if args["appCheckDebug"] as? Bool == true { result("configurationRequired"); return }
      #endif
      let state = status()
      guard call.method == "prepare", state == "ready" else { result(state); return }
      if !configured {
        // Install the factory before configuring this named Firebase app.
        #if DEBUG
        if args["appCheckDebug"] as? Bool == true {
          AppCheck.setAppCheckProviderFactory(AppCheckDebugProviderFactory())
        } else {
          AppCheck.setAppCheckProviderFactory(PoketAppCheckFactory())
        }
        #else
        AppCheck.setAppCheckProviderFactory(PoketAppCheckFactory())
        #endif
        if FirebaseApp.app(name: appName) == nil { FirebaseApp.configure(name: appName, options: options) }
        configuredIdentity = identity
        configured = true
      }
      result(state)
    case "cancel":
      if let requestId = call.arguments as? String {
        generations[requestId]?.cancel()
      }
      result(nil)
    case "generate":
      guard configured, let app = FirebaseApp.app(name: appName), status() == "ready" else {
        result(FlutterError(code: "unavailable", message: "On-device model is not prepared or available.", details: nil)); return
      }
      guard let args = call.arguments as? [String: Any],
            let requestId = args["requestId"] as? String, !requestId.isEmpty,
            generations[requestId] == nil, let prompt = args["prompt"] as? String,
            let schema = args["schema"] as? String, !schema.isEmpty else {
        result(FlutterError(code: "invalidArguments", message: "A unique request ID, prompt, and JSON schema are required.", details: nil)); return
      }
      if #available(iOS 26.0, macOS 26.0, *) {
        generations[requestId] = Task { @MainActor in
          defer { self.generations.removeValue(forKey: requestId) }
          do {
            try Task.checkCancellation()
            let ai = FirebaseAI.firebaseAI(app: app, backend: .googleAI())
            let model = FirebaseAI.SystemLanguageModel.default
            let session = ai.generativeModelSession(model: model)
            let response = try await AppleCoachOutput.generate(using: session, prompt: prompt, schema: schema)
            try Task.checkCancellation()
            result(response)
          } catch {
            let cancelled = Task.isCancelled
            result(FlutterError(
              code: cancelled ? "cancelled" : "generationFailed",
              message: cancelled ? "The on-device request was cancelled." : "On-device generation failed.",
              details: nil
            ))
          }
        }
      } else {
        result(FlutterError(code: "unavailable", message: "On-device model requires OS version 26 or later.", details: nil))
      }
    default: result(FlutterMethodNotImplemented)
    }
  }
}
