import Foundation
@_spi(FSIntegration) import FullstoryGuidesAndSurveys
#if SWIFT_PACKAGE
// Under Swift Package Manager the Objective-C++ bridge is a separate target.
// Under CocoaPods it is part of this module, so no import is needed.
import GuidesAndSurveysBridge
#endif

/// Swift wrapper around the native SDK, used by RNGuidesAndSurveys.mm via RNGuidesAndSurveysImplementing
@objc @MainActor public class RNGuidesAndSurveysImpl: NSObject, RNGuidesAndSurveysImplementing {

  @objc public static let shared = RNGuidesAndSurveysImpl()
  private override init() {}

  // ObjC callers always dispatch to the main queue before reaching these
  // methods, which is what makes @MainActor isolation here sound.

  @objc public func initialize(
    orgId: String,
    environment: String,
    config: [AnyHashable: Any]?
  ) {
    let env = SurveysEnvironment.from(string: environment)
    let language = config?["language"] as? String
    let surveysConfig = language.map { SurveysConfig(language: $0) } ?? SurveysConfig()

    SurveysSDK.shared.initialize(
      orgId: orgId,
      environment: env,
      config: surveysConfig
    )

    SurveyHostInstaller.install()
  }

  @objc public func identify(userId: String) {
    SurveysSDK.shared.identify(userId: userId)
  }

  @objc public func anonymize() {
    SurveysSDK.shared.anonymize()
  }

  @objc public func showSurvey(surveyId: String?) {
    SurveysSDK.shared.showSurvey(surveyId: surveyId)
  }

  @objc public var areSurveysDisabled: Bool {
    SurveysSDK.shared.areSurveysDisabled
  }

  @objc public func setSessionId(_ sessionId: String) {
    SurveysSDK.shared.setSessionId(sessionId)
  }

  @objc public func setCurrentScreen(_ screenName: String?) {
    SurveysSDK.shared.setCurrentScreen(screenName)
  }
}

// MARK: - Factory for the Objective-C++ side

/// Exposes the shared instance to RNGuidesAndSurveys.mm as a plain C function.
/// Referencing it from the .mm also stops the linker from dropping this file.
/// The Swift name differs from the C name so it does not clash with the
/// declaration in RNGuidesAndSurveysBridging.h when both share a module (CocoaPods).
@_cdecl("RNGuidesAndSurveysSharedImpl")
public func rnGuidesAndSurveysMakeSharedImpl() -> AnyObject {
  MainActor.assumeIsolated { RNGuidesAndSurveysImpl.shared }
}

// MARK: - SurveysEnvironment string parsing

private extension SurveysEnvironment {
  static func from(string: String) -> SurveysEnvironment {
    switch string.lowercased() {
    case "staging":    return .staging
    case "production": return .production
    case "playpen":    return .playpen
    default:           return .production
    }
  }
}
