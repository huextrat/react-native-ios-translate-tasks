// Objective-C declaration of the Swift class in swift/IOSTranslateTasksProvider.swift,
// for Swift Package Manager builds only.
//
// With SwiftPM the Swift code is its own target (Swift and Objective-C++ can't
// share one), and this Objective-C++ target can't import the Swift target's
// generated -Swift.h header. CocoaPods builds use that header instead, so this
// file is empty for them. Keep it in sync with IOSTranslateTasksProvider.swift.
#pragma once

#if SWIFT_PACKAGE
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface IOSTranslateTasksProvider : UIView
@property (nonatomic, copy) NSArray<NSString *> *texts;
@property (nonatomic, copy, nullable) NSString *sourceLanguage;
@property (nonatomic, copy, nullable) NSString *targetLanguage;
@property (nonatomic, copy, nullable) void (^onSuccess)(NSDictionary<NSString *, id> *body);
@property (nonatomic, copy, nullable) void (^onError)(NSDictionary<NSString *, id> *body);
@property (nonatomic) BOOL shouldTranslate;
@end

NS_ASSUME_NONNULL_END
#endif // SWIFT_PACKAGE
