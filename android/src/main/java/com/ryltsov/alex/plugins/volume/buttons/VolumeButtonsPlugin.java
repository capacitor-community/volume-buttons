/*
 * @capacitor-community/volume-buttons plugin
 *
 * This software contains code derived from or inspired by the following sources:
 *
 * 1. Original code from the CapacitorVolumeButtonsPlugin.java
 *    - Original code URL: https://github.com/thiagobrez/capacitor-volume-buttons
 *    - Original code authors: Thiago Brezinski
 *
 * 2. Modifications made by Alex Ryltsov to the original code:
 *    - changed to use watchVolume/clearWatch plugin methods instead of the load method to setup/tear down the hardware volume buttons events listener
 *
 */

package com.ryltsov.alex.plugins.volume.buttons;

import android.view.KeyEvent;
import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;

@CapacitorPlugin(name = "VolumeButtons")
public class VolumeButtonsPlugin extends Plugin {

    private PluginCall savedCall;

    @PluginMethod(returnType = PluginMethod.RETURN_PROMISE)
    public void isWatching(final PluginCall call) {
        getBridge().executeOnMainThread(() -> {
            JSObject result = new JSObject();
            result.put("value", savedCall != null);
            call.resolve(result);
        });
    }

    @PluginMethod(returnType = PluginMethod.RETURN_CALLBACK)
    public void watchVolume(final PluginCall call) {
        getBridge().executeOnMainThread(() -> {
            if (savedCall != null) {
                call.reject("Volume buttons has already been watched");
                return;
            }

            boolean suppressVolumeIndicator = Boolean.TRUE.equals(call.getBoolean("suppressVolumeIndicator", true));
            call.setKeepAlive(true);
            savedCall = call;

            getBridge()
                .getWebView()
                .setOnKeyListener((view, keyCode, event) -> {
                    if (keyCode != KeyEvent.KEYCODE_VOLUME_UP && keyCode != KeyEvent.KEYCODE_VOLUME_DOWN) {
                        return false;
                    }
                    if (event.getAction() == KeyEvent.ACTION_UP && !event.isCanceled()) {
                        JSObject result = new JSObject();
                        result.put("direction", keyCode == KeyEvent.KEYCODE_VOLUME_UP ? "up" : "down");
                        call.resolve(result);
                    }
                    return suppressVolumeIndicator;
                });
        });
    }

    @PluginMethod(returnType = PluginMethod.RETURN_PROMISE)
    public void clearWatch(final PluginCall call) {
        getBridge().executeOnMainThread(() -> {
            if (savedCall == null) {
                call.reject("Volume buttons has not been watched");
                return;
            }

            getBridge().getWebView().setOnKeyListener(null);
            PluginCall watch = savedCall;
            savedCall = null;
            watch.setKeepAlive(false);
            watch.resolve();
            call.resolve();
        });
    }
}
