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

#### Swift Package Manager (React Native >= 0.89)

The library also ships a hand-written `Package.swift` for React Native's
SPM autolinking (`npx react-native spm add` in an SPM-based app). The
podspec above remains the CocoaPods fallback and is unchanged in behavior.

Because SwiftPM cannot compile Swift and ObjC++ in a single target, the iOS
code is split into an ObjC++ Fabric view target (`RNSvgaPlayer`) and a Swift
target (`RNSvgaPlayerImpl`, in `ios/impl/`) that wraps SVGAPlayer.
SVGAPlayer ships no `Package.swift` upstream, so its 2.5.7 sources are
vendored under `ios/Vendor/` for SPM (see `ios/Vendor/README.md`); the
Objective-C Protobuf runtime comes from the `castlabs/protobuf-spm` binary
package (3.13.0) and SSZipArchive from the official ZipArchive Swift
package.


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
- iOS: thin Objective-C++ Fabric component view (`ios/RNSvgaPlayer/RNSvgaPlayer.mm`) + Swift implementation (`ios/impl/RNSvgaPlayerImpl.swift`) containing the SVGA loading/playback logic

> Note: The legacy Paper interop implementation has been removed. Use this package in apps with the New Architecture enabled.
