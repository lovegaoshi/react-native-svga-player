package bang.svga.player

import com.facebook.react.uimanager.SimpleViewManager
import com.facebook.react.uimanager.ThemedReactContext
import com.facebook.react.uimanager.ViewManagerDelegate
import com.facebook.react.viewmanagers.RNSvgaPlayerManagerDelegate
import com.facebook.react.viewmanagers.RNSvgaPlayerManagerInterface
import com.opensource.svgaplayer.SVGAParser
import com.opensource.svgaplayer.SVGAVideoEntity
import java.net.URL

class RNSvgaPlayerManager :
    SimpleViewManager<RCTSVGAImageView>(),
    RNSvgaPlayerManagerInterface<RCTSVGAImageView> {

    private val delegate: ViewManagerDelegate<RCTSVGAImageView> =
        RNSvgaPlayerManagerDelegate<RCTSVGAImageView, RNSvgaPlayerManager>(this)

    override fun getName(): String = REACT_CLASS

    override fun getDelegate(): ViewManagerDelegate<RCTSVGAImageView> = delegate

    override fun createViewInstance(context: ThemedReactContext): RCTSVGAImageView =
        RCTSVGAImageView(context, null, 0)

    override fun setSource(view: RCTSVGAImageView, source: String?) {
        if (source.isNullOrEmpty()) {
            return
        }

        val parser = SVGAParser(view.context)
        val completion = object : SVGAParser.ParseCompletion {
            override fun onComplete(videoItem: SVGAVideoEntity) {
                view.setVideoItem(videoItem)
                view.startAnimation()
            }

            override fun onError() = Unit
        }

        try {
            if (source.startsWith("http://") || source.startsWith("https://")) {
                parser.parse(URL(source), completion)
            } else {
                parser.parse(source, completion)
            }
        } catch (_: Exception) {
            // Ignore malformed sources, matching the previous Java implementation.
        }
    }

    override fun setLoops(view: RCTSVGAImageView, loops: Int) {
        view.loops = loops
    }

    override fun setClearsAfterStop(view: RCTSVGAImageView, clearsAfterStop: Boolean) {
        view.clearsAfterStop = clearsAfterStop
    }

    override fun startAnimation(view: RCTSVGAImageView) {
        view.startAnimation()
    }

    override fun pauseAnimation(view: RCTSVGAImageView) {
        view.pauseAnimation()
    }

    override fun stopAnimation(view: RCTSVGAImageView) {
        view.stopAnimation()
    }

    override fun stepToFrame(view: RCTSVGAImageView, toFrame: Int, andPlay: Boolean) {
        view.stepToFrame(toFrame, andPlay)
    }

    override fun stepToPercentage(view: RCTSVGAImageView, toPercentage: Double, andPlay: Boolean) {
        view.stepToPercentage(toPercentage, andPlay)
    }

    override fun getExportedCustomBubblingEventTypeConstants(): MutableMap<String, Any> {
        val constants = super.getExportedCustomBubblingEventTypeConstants() ?: HashMap()
        constants.putAll(
            mapOf(
                "onFinished" to mapOf(
                    "phasedRegistrationNames" to mapOf("bubbled" to "onFinished"),
                ),
                "onFrame" to mapOf(
                    "phasedRegistrationNames" to mapOf("bubbled" to "onFrame"),
                ),
                "onPercentage" to mapOf(
                    "phasedRegistrationNames" to mapOf("bubbled" to "onPercentage"),
                ),
            ),
        )
        return constants
    }

    companion object {
        const val REACT_CLASS = "RNSvgaPlayer"
    }
}
