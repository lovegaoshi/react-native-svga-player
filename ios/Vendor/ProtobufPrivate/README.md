# Vendored Protobuf package-private headers (SwiftPM only)

The `castlabs/protobuf-spm` 3.13.0 binary xcframework used by `Package.swift`
omits the `*_PackagePrivate.h` headers, but its
`GPBProtocolBuffers_RuntimeSupport.h` (required by generated code such as
SVGAPlayer's `Svga.pbobjc.m`) `#import`s them, so generated code cannot
compile against the binary alone.

These four headers are the v3.13.0 files from
[protocolbuffers/protobuf](https://github.com/protocolbuffers/protobuf)
(`objectivec/`, matching the binary's runtime version exactly; BSD-3-Clause,
see `LICENSE`), with one local patch: imports of public GPB headers use
framework style (`<Protobuf/GPBDescriptor.h>` instead of
`"GPBDescriptor.h"`), since the binary runtime's headers live in
`Protobuf.framework` rather than next to these files. They are not compiled
into any target — `Package.swift` only puts this directory on the vendored
SVGAPlayer target's header search path so those quoted imports resolve.
