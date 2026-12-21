package com.radit.hkaux;

import android.content.Context;
import android.os.Build;
import android.os.CombinedVibration;
import android.os.SystemClock;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.os.VibratorManager;
import android.util.Log;
import android.view.InputDevice;
import java.util.Arrays;

/** Source-level equivalent of V2; the exact tested APK patch lives in tools/. */
public final class HKRumbleRouter {
    private final Vibrator body;
    private Vibrator active;
    private VibratorManager manager;
    private int[] ids;
    private int activeId = -2, checkedId = -2;
    private int lastLarge = -1, lastSmall = -1;
    private long lastAt;

    public HKRumbleRouter(Vibrator body) {
        this.body = body;
        selectTarget();
        ensureDual();
    }

    public static HKRumbleRouter create(Context context) {
        return new HKRumbleRouter((Vibrator) context.getSystemService(Context.VIBRATOR_SERVICE));
    }
    public boolean hasAmplitudeControl() { return true; }

    @SuppressWarnings("deprecation")
    private Vibrator selectTarget() {
        for (int id : InputDevice.getDeviceIds()) {
            InputDevice d = InputDevice.getDevice(id);
            if (d == null || d.isVirtual()) continue;
            int sources = d.getSources();
            if ((sources & InputDevice.SOURCE_GAMEPAD) != InputDevice.SOURCE_GAMEPAD
                    && (sources & InputDevice.SOURCE_JOYSTICK) != InputDevice.SOURCE_JOYSTICK) continue;
            Vibrator candidate = d.getVibrator();
            if (candidate != null && candidate.hasVibrator()) return switchTarget(id, candidate);
        }
        return switchTarget(-1, body);
    }

    private Vibrator switchTarget(int id, Vibrator device) {
        if (activeId == id) return active;
        cancel();
        activeId = id; active = device; manager = null; ids = null; checkedId = -2;
        return active;
    }

    private boolean ensureDual() {
        if (activeId < 0 || Build.VERSION.SDK_INT < 31) return false;
        if (checkedId == activeId) return manager != null;
        checkedId = activeId;
        try {
            InputDevice d = InputDevice.getDevice(activeId);
            if (d == null) return false;
            VibratorManager m = d.getVibratorManager();
            int[] candidates = m.getVibratorIds();
            Log.i("HKRumbleMotorIds", Arrays.toString(candidates));
            if (candidates.length < 2) return false;
            manager = m; ids = candidates; return true;
        } catch (RuntimeException exception) {
            Log.w("HKRumbleRouter", "Dual manager unavailable", exception);
            return false;
        }
    }

    private static VibrationEffect effect(long ms, int amp) {
        return amp > 0 ? VibrationEffect.createOneShot(ms, amp)
                : VibrationEffect.createWaveform(new long[]{ms}, new int[]{0}, -1);
    }

    public void vibratePair(long ms, int large, int small) {
        Vibrator selected = selectTarget();
        if (selected == null) return;
        ms = Math.min(250L, Math.max(1L, ms));
        large = Math.min(255, Math.max(0, large));
        small = Math.min(255, Math.max(0, small));
        if (large == 0 && small == 0) { cancel(); return; }
        long now = SystemClock.uptimeMillis();
        if (large == lastLarge && small == lastSmall && now - lastAt < 120) return;
        lastLarge = large; lastSmall = small; lastAt = now;
        if (ensureDual()) {
            try {
                manager.vibrate(CombinedVibration.startParallel()
                    .addVibrator(ids[0], effect(ms, large))
                    .addVibrator(ids[1], effect(ms, small)).combine());
                return;
            } catch (RuntimeException e) {
                Log.w("HKRumbleRouter", "Dual vibration failed; using V1 route", e);
                manager = null;
            }
        }
        selected.vibrate(VibrationEffect.createOneShot(ms, Math.max(large, small)));
    }
    public void vibrate(long ms) { vibratePair(ms, 255, 255); }
    public void vibrate(VibrationEffect effect) {
        Vibrator v = selectTarget();
        if (v != null) v.vibrate(effect);
    }
    public void cancel() {
        lastLarge = lastSmall = -1;
        if (manager != null) manager.cancel();
        else if (active != null) active.cancel();
    }
}
