# react-native-svga-player

## Getting started

`$ npm install react-native-svga-player --save`

### iOS

The iOS implementation is written in Swift and imports `SVGAPlayer`. When
building with static libraries (the CocoaPods default), opt `SVGAPlayer` into
modular headers in your `Podfile` before `use_native_modules!`:

```ruby
pod 'SVGAPlayer', :modular_headers => true
```


## Usage

```javascript
import RNSvgaPlayer from 'react-native-svga-player'

<RNSvgaPlayer
  style={{ width: 200, height: 200 }}
  source={`https://raw.githubusercontent.com/yyued/SVGAPlayer-iOS/master/SVGAPlayer/Samples/Goddess.svga`}
/>
```

## Architecture

This library is implemented as a **Fabric (React Native New Architecture)** component using Codegen.

- JS spec: `src/RNSvgaPlayerNativeComponent.ts`
- Android: Fabric view manager + Codegen-generated delegate/interface
- iOS: thin Objective-C++ Fabric component view (`ios/RNSvgaPlayer.mm`) + Swift implementation (`ios/RNSvgaPlayerImpl.swift`) containing the SVGA loading/playback logic

> Note: The legacy Paper interop implementation has been removed. Use this package in apps with the New Architecture enabled.
