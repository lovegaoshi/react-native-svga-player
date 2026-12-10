#import "RNSvgaPlayer.h"

#import <react/renderer/components/RNSvgaPlayerSpec/ComponentDescriptors.h>
#import <react/renderer/components/RNSvgaPlayerSpec/EventEmitters.h>
#import <react/renderer/components/RNSvgaPlayerSpec/Props.h>
#import <react/renderer/components/RNSvgaPlayerSpec/RCTComponentViewHelpers.h>

// SVGAPlayer is a framework-style module under CocoaPods but a plain
// source module under Swift Package Manager, where the
// <SVGAPlayer/SVGAPlayer.h> path does not resolve (and @import is
// unavailable in ObjC++ without C++ modules).
#if __has_include(<SVGAPlayer/SVGAPlayer.h>)
#import <SVGAPlayer/SVGAPlayer.h>
#elif __has_include("SVGAPlayer.h")
#import "SVGAPlayer.h"
#endif

// Swift-generated header name varies by build system/product/module.
// Support common cases used by CocoaPods/framework/static library builds.
#if __has_include(<react_native_svga_player/react_native_svga_player-Swift.h>)
#import <react_native_svga_player/react_native_svga_player-Swift.h>
#elif __has_include("react_native_svga_player-Swift.h")
#import "react_native_svga_player-Swift.h"
#elif __has_include(<RNSvgaPlayerImpl/RNSvgaPlayerImpl-Swift.h>)
#import <RNSvgaPlayerImpl/RNSvgaPlayerImpl-Swift.h>
#elif __has_include("RNSvgaPlayerImpl-Swift.h")
#import "RNSvgaPlayerImpl-Swift.h"
#elif __has_include(<RNSvgaPlayer/RNSvgaPlayer-Swift.h>)
#import <RNSvgaPlayer/RNSvgaPlayer-Swift.h>
#elif __has_include("RNSvgaPlayer-Swift.h")
#import "RNSvgaPlayer-Swift.h"
#else
// SwiftPM: the generated header is only reachable via a module map, which
// ObjC++ cannot import textually — use the manual declarations instead.
#import "RNSvgaPlayerImplDecls.h"
#endif

using namespace facebook::react;

@interface RNSvgaPlayer () <RCTRNSvgaPlayerViewProtocol, RNSvgaPlayerImplDelegate>
@end

@implementation RNSvgaPlayer {
  RNSvgaPlayerImpl *_impl;
}

+ (ComponentDescriptorProvider)componentDescriptorProvider
{
  return concreteComponentDescriptorProvider<RNSvgaPlayerComponentDescriptor>();
}

- (instancetype)initWithFrame:(CGRect)frame
{
  if (self = [super initWithFrame:frame]) {
    static const auto defaultProps = std::make_shared<const RNSvgaPlayerProps>();
    _props = defaultProps;

    _impl = [RNSvgaPlayerImpl new];
    _impl.delegate = self;
    self.contentView = _impl.player;
  }
  return self;
}

- (void)updateProps:(Props::Shared const &)props oldProps:(Props::Shared const &)oldProps
{
  const auto &oldViewProps = *std::static_pointer_cast<RNSvgaPlayerProps const>(_props);
  const auto &newViewProps = *std::static_pointer_cast<RNSvgaPlayerProps const>(props);

  if (oldViewProps.source != newViewProps.source) {
    [_impl setSource:[NSString stringWithUTF8String:newViewProps.source.c_str()]];
  }
  if (oldViewProps.loops != newViewProps.loops) {
    [_impl setLoops:newViewProps.loops];
  }
  if (oldViewProps.clearsAfterStop != newViewProps.clearsAfterStop) {
    [_impl setClearsAfterStop:newViewProps.clearsAfterStop];
  }

  [super updateProps:props oldProps:oldProps];
}

// MARK: - Commands (Fabric)

- (void)startAnimation
{
  [_impl startAnimation];
}

- (void)pauseAnimation
{
  [_impl pauseAnimation];
}

- (void)stopAnimation
{
  [_impl stopAnimation];
}

- (void)stepToFrame:(NSInteger)toFrame andPlay:(BOOL)andPlay
{
  [_impl stepToFrame:toFrame andPlay:andPlay];
}

- (void)stepToPercentage:(double)toPercentage andPlay:(BOOL)andPlay
{
  [_impl stepToPercentage:toPercentage andPlay:andPlay];
}

// MARK: - Swift impl delegate -> Fabric events

- (void)rnSvgaPlayerDidFinish
{
  if (_eventEmitter != nullptr) {
    std::static_pointer_cast<RNSvgaPlayerEventEmitter const>(_eventEmitter)
        ->onFinished(RNSvgaPlayerEventEmitter::OnFinished{});
  }
}

- (void)rnSvgaPlayerDidFrame:(NSInteger)frame
{
  if (_eventEmitter != nullptr) {
    RNSvgaPlayerEventEmitter::OnFrame event = {.value = static_cast<int>(frame)};
    std::static_pointer_cast<RNSvgaPlayerEventEmitter const>(_eventEmitter)->onFrame(event);
  }
}

- (void)rnSvgaPlayerDidPercentage:(double)percentage
{
  if (_eventEmitter != nullptr) {
    RNSvgaPlayerEventEmitter::OnPercentage event = {.value = percentage};
    std::static_pointer_cast<RNSvgaPlayerEventEmitter const>(_eventEmitter)->onPercentage(event);
  }
}

@end

Class<RCTComponentViewProtocol> RNSvgaPlayerCls(void)
{
  return RNSvgaPlayer.class;
}
