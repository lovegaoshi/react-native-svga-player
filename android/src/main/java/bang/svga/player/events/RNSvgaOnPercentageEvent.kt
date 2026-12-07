package bang.svga.player.events

import com.facebook.react.bridge.Arguments
import com.facebook.react.bridge.WritableMap
import com.facebook.react.uimanager.events.Event

class RNSvgaOnPercentageEvent(
    surfaceId: Int,
    viewTag: Int,
    private val value: Double
) : Event<RNSvgaOnPercentageEvent>(surfaceId, viewTag) {

    override fun getEventName(): String = "onPercentage"

    override fun getEventData(): WritableMap = Arguments.createMap().apply {
        putDouble("value", value)
    }
}
