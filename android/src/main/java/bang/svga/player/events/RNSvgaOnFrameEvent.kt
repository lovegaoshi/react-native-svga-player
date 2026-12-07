package bang.svga.player.events

import com.facebook.react.bridge.Arguments
import com.facebook.react.bridge.WritableMap
import com.facebook.react.uimanager.events.Event

class RNSvgaOnFrameEvent(
    surfaceId: Int,
    viewTag: Int,
    private val value: Int
) : Event<RNSvgaOnFrameEvent>(surfaceId, viewTag) {

    override fun getEventName(): String = "onFrame"

    override fun getEventData(): WritableMap = Arguments.createMap().apply {
        putInt("value", value)
    }
}
