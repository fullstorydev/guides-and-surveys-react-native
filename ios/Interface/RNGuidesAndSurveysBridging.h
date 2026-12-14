#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Surface of the Swift SDK wrapper (RNGuidesAndSurveysImpl.swift) called from the
/// Objective-C++ React module.
///
/// Plain Foundation only: Swift Package Manager doesn't expose the generated
/// `*-Swift.h` to C-family targets, so the dependency points the other way. The
/// Swift target imports this header, conforms to the protocol, and returns an
/// instance via RNGuidesAndSurveysSharedImpl().
NS_SWIFT_UI_ACTOR
@protocol RNGuidesAndSurveysImplementing <NSObject>

- (void)initializeWithOrgId:(NSString *)orgId
                environment:(NSString *)environment
                     config:(nullable NSDictionary *)config
    NS_SWIFT_NAME(initialize(orgId:environment:config:));
- (void)identifyWithUserId:(NSString *)userId NS_SWIFT_NAME(identify(userId:));
- (void)anonymize;
- (void)showSurveyWithSurveyId:(nullable NSString *)surveyId NS_SWIFT_NAME(showSurvey(surveyId:));
- (void)setSessionId:(NSString *)sessionId;
- (void)setCurrentScreen:(nullable NSString *)screenName;

@property(nonatomic, readonly) BOOL areSurveysDisabled;

@end

#ifdef __cplusplus
extern "C" {
#endif

/// Returns the shared Swift implementation. Defined in Swift with @_cdecl.
/// Must be called on the main thread.
id<RNGuidesAndSurveysImplementing> RNGuidesAndSurveysSharedImpl(void);

#ifdef __cplusplus
}
#endif

NS_ASSUME_NONNULL_END
