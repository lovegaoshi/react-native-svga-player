package bang.svga.player.events

import com.facebook.react.bridge.Arguments
import com.facebook.react.bridge.WritableMap
import com.facebook.react.uimanager.events.Event

class RNSvgaOnFinishedEvent(
    surfaceId: Int,
    viewTag: Int,
) : Event<RNSvgaOnFinishedEvent>(surfaceId, viewTag) {

    override fun getEventName(): String = "onFinished"

    override fun getEventData(): WritableMap = Arguments.createMap()
}
