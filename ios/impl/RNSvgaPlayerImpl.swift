import Foundation
import UIKit
import SVGAPlayer

/// Hand-off box for SVGAParser completions. The parser calls its completion
/// off the main thread with non-Sendable values (this wrapper and the parsed
/// entity); Swift 6 region isolation rejects sending those into the
/// main-queue closure directly. The completion fires exactly once per load
/// and the entity is immutable until it is handed to the player on the main
/// queue, so the unchecked conformance is sound here.
private final class SvgaLoadBox: @unchecked Sendable {
    weak var impl: RNSvgaPlayerImpl?
    let entity: SVGAVideoEntity?

    init(impl: RNSvgaPlayerImpl?, entity: SVGAVideoEntity?) {
        self.impl = impl
        self.entity = entity
    }
}

// Explicit ObjC names (instead of Swift's default mangled runtime names)
// so the manual declarations in ../RNSvgaPlayer/RNSvgaPlayerImplDecls.h,
// used when the generated header is unreachable under SwiftPM, refer to
// the same runtime class/protocol symbols.
@objc(RNSvgaPlayerImplDelegate) public protocol RNSvgaPlayerImplDelegate: AnyObject {
    func rnSvgaPlayerDidFinish()
    func rnSvgaPlayerDidFrame(_ frame: Int)
    func rnSvgaPlayerDidPercentage(_ percentage: Double)
}

@objc(RNSvgaPlayerImpl)
@objcMembers
public class RNSvgaPlayerImpl: NSObject, SVGAPlayerDelegate {
    // SVGAPlayer is a UIView (main-actor isolated in Swift 6), but this
    // wrapper is created and driven from ObjC on the main thread (Fabric
    // mounts component views there). Create the player under assumeIsolated
    // in init instead of isolating the whole @objc class (which would break
    // its nonisolated SVGAPlayerDelegate conformance).
    public let player: SVGAPlayer
    public weak var delegate: RNSvgaPlayerImplDelegate?

    private var source: String?

    public override init() {
        player = MainActor.assumeIsolated { SVGAPlayer() }
        super.init()
        player.delegate = self
        player.clearsAfterStop = true
        player.contentMode = .scaleAspectFit
        player.clipsToBounds = false
    }

    public func setSource(_ source: String?) {
        guard let source = source, !source.isEmpty else { return }
        if self.source == source { return }
        self.source = source
        load(source: source)
    }

    public func setLoops(_ loops: Int) {
        player.loops = Int32(loops)
    }

    public func setClearsAfterStop(_ clearsAfterStop: Bool) {
        player.clearsAfterStop = clearsAfterStop
    }

    public func startAnimation() {
        player.startAnimation()
    }

    public func pauseAnimation() {
        player.pauseAnimation()
    }

    public func stopAnimation() {
        player.stopAnimation()
    }

    public func stepToFrame(_ frame: Int, andPlay: Bool) {
        player.step(toFrame: frame, andPlay: andPlay)
    }

    public func stepToPercentage(_ percentage: Double, andPlay: Bool) {
        player.step(toPercentage: CGFloat(percentage), andPlay: andPlay)
    }

    private func load(source: String) {
        let parser = SVGAParser()

        if source.hasPrefix("http://") || source.hasPrefix("https://") {
            guard let url = URL(string: source) else { return }
            parser.parse(with: url, completionBlock: { [weak self] entity in
                let box = SvgaLoadBox(impl: self, entity: entity)
                DispatchQueue.main.async {
                    MainActor.assumeIsolated {
                        guard let impl = box.impl, let entity = box.entity else { return }
                        impl.player.videoItem = entity
                        impl.player.startAnimation()
                    }
                }
            }, failureBlock: { _ in })
            return
        }

        // Local bundle resource name (without .svga extension), matching previous behavior.
        guard let localPath = Bundle.main.path(forResource: source, ofType: "svga") else { return }
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: localPath)) else { return }
        parser.parse(with: data, cacheKey: source, completionBlock: { [weak self] entity in
            let box = SvgaLoadBox(impl: self, entity: entity)
            DispatchQueue.main.async {
                MainActor.assumeIsolated {
                    guard let impl = box.impl, let entity = box.entity else { return }
                    impl.player.videoItem = entity
                    impl.player.startAnimation()
                }
            }
        }, failureBlock: { _ in })
    }

    // MARK: - SVGAPlayerDelegate

    public func svgaPlayerDidFinishedAnimation(_ player: SVGAPlayer!) {
        delegate?.rnSvgaPlayerDidFinish()
    }

    public func svgaPlayer(_ player: SVGAPlayer!, didAnimatedToFrame frame: Int) {
        delegate?.rnSvgaPlayerDidFrame(frame)
    }

    public func svgaPlayer(_ player: SVGAPlayer!, didAnimatedToPercentage percentage: CGFloat) {
        delegate?.rnSvgaPlayerDidPercentage(Double(percentage))
    }
}
