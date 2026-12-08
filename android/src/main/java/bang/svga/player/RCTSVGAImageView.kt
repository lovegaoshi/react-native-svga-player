package bang.svga.player

import android.content.Context
import android.util.AttributeSet
import com.facebook.react.bridge.ReactContext
import com.facebook.react.uimanager.UIManagerHelper
import com.opensource.svgaplayer.SVGACallback
import com.opensource.svgaplayer.SVGAImageView
import bang.svga.player.events.RNSvgaOnFinishedEvent
import bang.svga.player.events.RNSvgaOnFrameEvent
import bang.svga.player.events.RNSvgaOnPercentageEvent

class RCTSVGAImageView(
    context: Context,
    attrs: AttributeSet?,
    defStyleAttr: Int,
) : SVGAImageView(context, attrs, defStyleAttr) {

    protected var currentState: String? = null

    init {
        callback = object : SVGACallback {
            override fun onStep(frame: Int, percentage: Double) {
                val reactContext = context as ReactContext
                val viewTag = this@RCTSVGAImageView.id
                val dispatcher =
                    UIManagerHelper.getEventDispatcherForReactTag(reactContext, viewTag)
                        ?: return

                val surfaceId = UIManagerHelper.getSurfaceId(reactContext)
                dispatcher.dispatchEvent(RNSvgaOnFrameEvent(surfaceId, viewTag, frame))
                dispatcher.dispatchEvent(RNSvgaOnPercentageEvent(surfaceId, viewTag, percentage))
            }

            override fun onRepeat() = Unit

            override fun onPause() = Unit

            override fun onFinished() {
                val reactContext = context as ReactContext
                val viewTag = this@RCTSVGAImageView.id
                val dispatcher =
                    UIManagerHelper.getEventDispatcherForReactTag(reactContext, viewTag)
                        ?: return

                val surfaceId = UIManagerHelper.getSurfaceId(reactContext)
                dispatcher.dispatchEvent(RNSvgaOnFinishedEvent(surfaceId, viewTag))
            }
        }
    }
}
