# V2: independent controller motors

V1 routed the maximum of the game's small/large rumble intensities to the
controller's aggregate vibrator. V2 preserves the game's two requested
amplitudes using Android's InputDevice VibratorManager (API 31+), targeting
its first two reported motor IDs. The existing phone/aggregate fallback is
retained if separate controller motors are unavailable.

Tested: GameSir Nova Lite, Home+B mode, HK: Dual Souls 1.0.3. Android
reported IDs [0, 1]. Gameplay logs captured pairs (large=51, small=178)
and (large=51, small=153) on the 0-255 scale. The player confirmed physical
rumble. The left/right order is assumed from the device's reported ID order;
the motor assignment has not been independently isolated in-game.
A standard two-motor vibration signal is not Nintendo HD Rumble.

## Reproduce the tested local APK

Use Python 3.11+, Java and Apktool 3.0.3. The patcher accepts only the
original 1.0.3 APK matching SHA-256
dfa57c1087f81bb2f8672be84e63bd517be7d2d72eef56982c9d05c859d8536c.

    python tools/patch_rumble_v2.py --apk "C:/path/dualsouls.apk" --apktool "C:/path/apktool.jar" --out "local-builds/DualSouls-v2-unsigned.apk"

Align and sign locally with your own key. Do not publish the signed APK,
signing keys, or copyrighted game data. The original APK is not changed.
No device installation is performed by the patcher.

The patcher changes the existing service string, adds the activity service
alias and original router smali, and applies two checked ARM64 instruction
patches. It preserves the original max-amplitude VibrationEffect factory,
encoding the smaller amplitude and channel ordering in its duration
(300 + 2*min + ordering bit). The router reads that envelope immediately,
reconstructs a normal 180-ms vibration with two separately addressed
amplitudes, and does not send the encoded duration to the hardware.
This is a version-pinned compatibility workaround relying on Android's
VibrationEffect string representation, not a general-purpose format.

The three changed APK entries (classes.dex, global-metadata.dat,
libil2cpp.so) and all other entry contents match the physically tested
V2 APK when the patch is reproduced. ZIP timestamps and signing may differ.

The C#/Java files under Assets provide a source-level implementation using
a direct vibratePair method in a rebuilt Unity project; this cleaner route
does not need duration encoding. The complete Unity rebuild has not been
tested. The executable patcher and smali files are the verified workflow.

## Local working builds

- V1: combined intensity, user-tested.
- V2: separate intensities, user-tested.
- Both signed builds remain on the original laptop under local-builds/
  (ignored by Git, intentionally omitted from the public source ZIP).
- V2 signed APK SHA-256:
  b9808989485b151b6f786901f1509ccee953eb53dbdd5549fa292697ece9799b

See CONTROLLER-RUMBLE-PATCH.md for the historical V1 workflow.
