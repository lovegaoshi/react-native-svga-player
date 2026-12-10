// Manual declarations of the Swift `RNSvgaPlayerImpl` (ios/impl/) for use
// when its generated header cannot be included textually: under SwiftPM
// the generated header is only exposed through a module map, and
// `@import RNSvgaPlayerImpl;` is unavailable in ObjC++ translation units
// without C++ modules enabled. RNSvgaPlayer.mm therefore prefers the
// generated header (CocoaPods) and falls back to this file (SwiftPM).
// Keep these declarations in sync with ios/impl/RNSvgaPlayerImpl.swift.

#import <Foundation/Foundation.h>

@class SVGAPlayer;

@protocol RNSvgaPlayerImplDelegate;

@interface RNSvgaPlayerImpl : NSObject
@property (nonatomic, readonly, strong) SVGAPlayer *player;
@property (nonatomic, weak) id<RNSvgaPlayerImplDelegate> delegate;
- (void)setSource:(NSString *)source;
- (void)setLoops:(NSInteger)loops;
- (void)setClearsAfterStop:(BOOL)clearsAfterStop;
- (void)startAnimation;
- (void)pauseAnimation;
- (void)stopAnimation;
- (void)stepToFrame:(NSInteger)frame andPlay:(BOOL)andPlay;
- (void)stepToPercentage:(double)percentage andPlay:(BOOL)andPlay;
@end

@protocol RNSvgaPlayerImplDelegate
- (void)rnSvgaPlayerDidFinish;
- (void)rnSvgaPlayerDidFrame:(NSInteger)frame;
- (void)rnSvgaPlayerDidPercentage:(double)percentage;
@end
