package bang.svga.player;

import android.content.Context;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;

import com.facebook.react.common.MapBuilder;
import com.facebook.react.uimanager.SimpleViewManager;
import com.facebook.react.uimanager.ThemedReactContext;
import com.facebook.react.uimanager.ViewManagerDelegate;
import com.facebook.react.viewmanagers.RNSvgaPlayerManagerDelegate;
import com.facebook.react.viewmanagers.RNSvgaPlayerManagerInterface;
import com.opensource.svgaplayer.SVGAParser;
import com.opensource.svgaplayer.SVGAVideoEntity;

import java.net.URL;
import java.util.HashMap;
import java.util.Map;

public class RNSvgaPlayerManager extends SimpleViewManager<RCTSVGAImageView>
        implements RNSvgaPlayerManagerInterface<RCTSVGAImageView> {

    public static final String REACT_CLASS = "RNSvgaPlayer";
    private final ViewManagerDelegate<RCTSVGAImageView> mDelegate = new RNSvgaPlayerManagerDelegate<>(this);

    @Override
    @NonNull
    public String getName() {
        return REACT_CLASS;
    }

    @Override
    protected ViewManagerDelegate<RCTSVGAImageView> getDelegate() {
        return mDelegate;
    }

    @Override
    @NonNull
    public RCTSVGAImageView createViewInstance(@NonNull ThemedReactContext context) {
        return new RCTSVGAImageView(context, null, 0);
    }

    @Override
    public void setSource(final RCTSVGAImageView view, @Nullable String source) {
        if (source == null || source.isEmpty()) {
            return;
        }
        Context context = view.getContext();
        if (source.startsWith("http") || source.startsWith("https")) {
            try {
                new SVGAParser(context).parse(new URL(source), new SVGAParser.ParseCompletion() {
                    @Override
                    public void onError() {
                    }

                    @Override
                    public void onComplete(@NonNull SVGAVideoEntity videoItem) {
                        view.setVideoItem(videoItem);
                        view.startAnimation();
                    }
                });
            } catch (Exception ignored) {
            }
        } else {
            try {
                new SVGAParser(context).parse(source, new SVGAParser.ParseCompletion() {
                    @Override
                    public void onError() {
                    }

                    @Override
                    public void onComplete(@NonNull SVGAVideoEntity videoItem) {
                        view.setVideoItem(videoItem);
                        view.startAnimation();
                    }
                });
            } catch (Exception ignored) {
            }
        }
    }

    @Override
    public void setLoops(RCTSVGAImageView view, int loops) {
        view.setLoops(loops);
    }

    @Override
    public void setClearsAfterStop(RCTSVGAImageView view, boolean clearsAfterStop) {
        view.setClearsAfterStop(clearsAfterStop);
    }

    @Override
    public void startAnimation(RCTSVGAImageView view) {
        view.startAnimation();
    }

    @Override
    public void pauseAnimation(RCTSVGAImageView view) {
        view.pauseAnimation();
    }

    @Override
    public void stopAnimation(RCTSVGAImageView view) {
        view.stopAnimation();
    }

    @Override
    public void stepToFrame(RCTSVGAImageView view, int toFrame, boolean andPlay) {
        view.stepToFrame(toFrame, andPlay);
    }

    @Override
    public void stepToPercentage(RCTSVGAImageView view, double toPercentage, boolean andPlay) {
        view.stepToPercentage(toPercentage, andPlay);
    }

    @Override
    public Map<String, Object> getExportedCustomBubblingEventTypeConstants() {
        Map<String, Object> constants = new HashMap<>();
        constants.put("onFinished", MapBuilder.of(
                "phasedRegistrationNames",
                MapBuilder.of("bubbled", "onFinished")));
        constants.put("onFrame", MapBuilder.of(
                "phasedRegistrationNames",
                MapBuilder.of("bubbled", "onFrame")));
        constants.put("onPercentage", MapBuilder.of(
                "phasedRegistrationNames",
                MapBuilder.of("bubbled", "onPercentage")));
        Map<String, Object> base = super.getExportedCustomBubblingEventTypeConstants();
        if (base != null) {
            constants.putAll(base);
        }
        return constants;
    }
}
