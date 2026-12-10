# Vendored sources (SwiftPM only)

These sources are compiled only by Swift Package Manager (see the root
`Package.swift`). The CocoaPods podspec excludes this directory and depends
on the `SVGAPlayer` pod instead, so both build systems produce the same
SVGAPlayer 2.5.7 stack.

- `SVGAPlayer/` — [SVGAPlayer-iOS](https://github.com/svga/SVGAPlayer-iOS)
  at tag `2.5.7` (the version resolved by the `SVGAPlayer` pod), Apache-2.0
  (see `LICENSE`). Upstream ships no `Package.swift`. Two local patches:
  - `SVGAParser.m`: import `<ZipArchive/SSZipArchive.h>` instead of
    `<SSZipArchive/SSZipArchive.h>` (the official ZipArchive Swift package
    vends SSZipArchive under the `ZipArchive` module).
  - `pbobjc/Svga.pbobjc.m`: include `<libkern/OSAtomic.h>` explicitly for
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
