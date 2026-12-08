import Foundation
import UIKit
import SVGAPlayer

@objc public protocol RNSvgaPlayerImplDelegate: AnyObject {
    func rnSvgaPlayerDidFinish()
    func rnSvgaPlayerDidFrame(_ frame: Int)
    func rnSvgaPlayerDidPercentage(_ percentage: Double)
}

@objcMembers
public class RNSvgaPlayerImpl: NSObject, SVGAPlayerDelegate {
    public let player = SVGAPlayer()
    public weak var delegate: RNSvgaPlayerImplDelegate?

    private var source: String?

    public override init() {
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
                DispatchQueue.main.async {
                    guard let self = self, let entity = entity else { return }
                    self.player.videoItem = entity
                    self.player.startAnimation()
                }
            }, failureBlock: { _ in })
            return
        }

        // Local bundle resource name (without .svga extension), matching previous behavior.
        guard let localPath = Bundle.main.path(forResource: source, ofType: "svga") else { return }
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: localPath)) else { return }
        parser.parse(with: data, cacheKey: source, completionBlock: { [weak self] entity in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.player.videoItem = entity
                self.player.startAnimation()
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
