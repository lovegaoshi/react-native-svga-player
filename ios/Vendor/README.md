# Vendored sources (SwiftPM only)

These sources are compiled only by Swift Package Manager (see the root
`Package.swift`). The CocoaPods podspec excludes this directory and depends
on the `SVGAPlayer` pod instead, so both build systems produce the same
SVGAPlayer 2.5.7 stack.

- `ProtobufPrivate/` — the four `*_PackagePrivate.h` headers from
  [protocolbuffers/protobuf](https://github.com/protocolbuffers/protobuf)
  v3.13.0 (BSD-3-Clause, see its `LICENSE`). Not compiled; only on the
  SVGAPlayerProtoFiles target's header search path, because the castlabs
  protobuf-spm xcframework omits them while its
  `GPBProtocolBuffers_RuntimeSupport.h` imports them (see
  `ProtobufPrivate/README.md`).
- `SVGAPlayer/` — [SVGAPlayer-iOS](https://github.com/svga/SVGAPlayer-iOS)
  at tag `2.5.7` (the version resolved by the `SVGAPlayer` pod), Apache-2.0
  (see `LICENSE`; `Source/` contents, flattened — SwiftPM rejects
  subdirectories next to a target's umbrella header, `SVGAPlayer.h`).
  Upstream ships no `Package.swift`. Local patches:
  - `SVGAPlayer.h`: `#pragma once` plus imports of the other public
    headers at the end of the file. SwiftPM uses this header as the module
    umbrella, so without them Swift consumers only see `SVGAPlayer` itself
    (`SVGAParser` etc. would be out of scope); CocoaPods generates its own
    umbrella that includes every public header. The imports sit after
    the `SVGAPlayer` interface so `SVGAImageView.h`'s import of this header
    sees it fully defined.
  - `SVGAParser.m`: `@import ZipArchive;` instead of
    `<SSZipArchive/SSZipArchive.h>` (the official ZipArchive Swift package
    vends SSZipArchive as the `ZipArchive` module, whose umbrella header
    re-exports `SSZipArchive.h`; `<ZipArchive/SSZipArchive.h>` does not
    resolve under SwiftPM's module layout).
- `SVGAPlayerProtoFiles/` — upstream's `Source/pbobjc/` generated protobuf
  sources, as their own target mirroring the podspec's `ProtoFiles` subspec
  (`requires_arc = false` → `-fno-objc-arc`, since the generated code is
  manual-retain/release). Local patch:
  - `Svga.pbobjc.m`: include `<libkern/OSAtomic.h>` explicitly for
    `OSAtomicCompareAndSwapPtrBarrier` (CocoaPods adds it via `-include`).
The Objective-C Protobuf (GPB) runtime is not vendored: `Package.swift`
depends on [castlabs/protobuf-spm](https://github.com/castlabs/protobuf-spm)
`3.13.0` (binary xcframework, checksum-pinned by SwiftPM), the only
published SwiftPM wrapper for the GPB runtime. Note this is older than the
`Protobuf` 3.29.6 pod that CocoaPods resolves today (pod fallback is
unchanged); its version macros (`GOOGLE_PROTOBUF_OBJC_VERSION` 30004 /
`MIN_SUPPORTED` 30001) remain compatible with SVGAPlayer's generated
pbobjc code (generated-code version 30002). Upgrading it means bumping the
`exact:` version here if/when castlabs publishes a newer tag.
