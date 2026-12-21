package com.radit.hkaux;

import android.content.Context;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.util.Log;
import android.view.InputDevice;

/**
 * Controller-first routing of the existing HKInputDebug vibration mix.
 * This is the source-level equivalent of the tested v1.0.3 APK patch.
 * The port's C# mixer still provides timing and combined motor amplitude.
 */
public final class HKRumbleRouter {
    private final Vibrator body;
    private Vibrator active;
    private int activeId = -2;

    public HKRumbleRouter(Vibrator body) {
        this.body = body;
    }

    public static HKRumbleRouter create(Context context) {
        return new HKRumbleRouter((Vibrator) context.getSystemService(Context.VIBRATOR_SERVICE));
    }

    // Keep VibrationEffect amplitude information even when no pad is connected at setup.
    public boolean hasAmplitudeControl() {
        return true;
    }

    @SuppressWarnings("deprecation")
    private Vibrator selectTarget() {
        for (int id : InputDevice.getDeviceIds()) {
            InputDevice d = InputDevice.getDevice(id);
            if (d == null || d.isVirtual()) continue;
            int sources = d.getSources();
            if ((sources & InputDevice.SOURCE_GAMEPAD) != InputDevice.SOURCE_GAMEPAD
                    && (sources & InputDevice.SOURCE_JOYSTICK) != InputDevice.SOURCE_JOYSTICK) continue;
            Vibrator candidate = d.getVibrator();
            if (candidate != null && candidate.hasVibrator()) {
                return switchTarget(id, candidate);
            }
        }
        return switchTarget(-1, body);
    }

    private Vibrator switchTarget(int id, Vibrator vibrator) {
        if (activeId == id) return active;
        cancel();
        activeId = id;
        active = vibrator;
        Log.i("HKRumbleRouter", id >= 0
                ? "Routing effects to controller vibrator"
                : "Routing effects to phone vibrator (no compatible controller)");
        return active;
    }

    public void vibrate(VibrationEffect effect) {
        Vibrator target = selectTarget();
        if (target != null) target.vibrate(effect);
    }

    public void vibrate(long millis) {
        vibrate(VibrationEffect.createOneShot(millis, VibrationEffect.DEFAULT_AMPLITUDE));
    }

    public void cancel() {
        if (active != null) active.cancel();
    }
}
