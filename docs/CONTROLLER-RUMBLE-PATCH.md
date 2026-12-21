# Controller rumble fix for HK: Dual Souls 1.0.3

This is an unofficial, local hardware-compatibility patch for the MIT-licensed port
scripts from [igawa6/dualsouls](https://github.com/igawa6/dualsouls), version 1.0.3.
It requires a legitimately obtained game copy and the original port APK. The port
and Hollow Knight's original code/assets remain attributed to their respective authors.

## What was fixed

On the tested Android phone, a GameSir Nova Lite in Home + B (DualShock-compatible)
mode was recognized by Android as vendor 0x054C, product 0x09CC, with a controller
vibrator. Unity's Input System did not see a physical Gamepad and created a virtual
pad instead. The port's normal SetMotorSpeeds route therefore did not reach the
physical device, while its Android fallback vibrated the phone.

The fix retains the existing GamepadVibrationMixer, the port's original polling,
intensity and cancellation logic, and routes its Android fallback to the first
non-virtual gamepad/joystick whose native InputDevice vibrator reports support.
If no compatible controller is present, it retains the original phone/body fallback.
It does not change graphics, input mappings, scenes, game data or game mechanics.

The native rumble was **confirmed by the user** on the above GameSir controller:
controller vibrated and phone did not. The combined fallback uses the existing
max(small, large) intensity; it does not implement separate left/right motor
control or Nintendo HD Rumble. Other models and reconnect edge cases have not
been exhaustively tested.

## Two ways to use the source

### Maintainer / Unity project

- Assets/HKInputDebug.cs: changes the fallback vibrator creation to use the router.
- Assets/Plugins/Android/HKRumbleRouter.java: Java controller-first vibrator bridge.

These are source-level equivalents of the tested patch, intended for the maintainer
to copy into a locally reconstructed Unity project using their legitimately owned
game data. The Java/C# source has **not** been compiled through the complete Unity
build pipeline here. Follow the upstream docs/BUILDING.md rather than assuming
this repository contains the extracted Unity project or copyrighted game assets.

### Patch the exact original APK locally (verified workflow)

No Unity or game assets are needed merely to apply the binary compatibility patch.
Prerequisites: Python 3.11+, Java, and Apktool 3.0.3 (the tested version).
Use an original upstream 1.0.3 APK matching the following SHA-256:

    dfa57c1087f81bb2f8672be84e63bd517be7d2d72eef56982c9d05c859d8536c

Example on Windows PowerShell (replace the paths with your own):

    python tools/patch_rumble_apk.py --apk "C:path	odualsouls.apk" --apktool "C:path	oapktool.jar" --out "local-buildsDualSouls-rumble-unsigned.apk"

The script refuses unknown input builds and existing output paths, decodes the APK
without rebuilding resources, changes only one eight-byte IL2CPP string literal
(vibrator to hkrumble), appends a narrowly scoped activity service alias, and
assembles the original router smali from tools/rumble_patch/. It verifies that the
only changed ZIP entries are classes.dex and global-metadata.dat. The original APK
is not modified. No device commands are executed.

Align and sign the unsigned APK with your own private signing key, for example
using a local Apktool-compatible APK signing utility or the Android SDK's zipalign
and apksigner. Keep the same signing key for subsequent local updates. Do not
publish the key or its password.

**Important:** A newly signed APK cannot update an existing installation signed
with a different key. Export your saves and back up the already-built OBB and its
installation stamp before replacing the app. Prefer restoring through the official
port's hub. The original game data and APK were retained locally during the tested
installation; no other app was changed.

## Local APK and public GitHub repository

The verified test APK is stored in the local checkout under local-builds/
(DualSouls-v1.0.3-ControllerRumble.apk). SHA-256:

    0a53a8deaa4c9e312413cc8aab1898ae9b34e24000183ea4758

The local APK contains upstream compiled game code. Do not include it in a public
Git repository or distribute it without appropriate permission. It is intentionally
excluded from the source ZIP and ignored in Git, along with all APK/OBB files,
signing keys, passwords, and generated game content. Publish the source and
patcher instead, so others can patch their own copy. See REDISTRIBUTION-AUDIT.md
for the upstream audit.

No signing secrets or backed-up phone contents are included in this source tree.

## Possible future improvements

- Android 12+ per-motor VibratorManager routing if the controller exposes two IDs,
  with hardware validation of left/right mapping and the existing small/large mix.
- Explicit route selection and better reconnection validation.
- Frequency-aware haptic effects only on hardware and transport that actually
  support them. Standard grip motors cannot reproduce true HD Rumble.

No further features or untested patches were installed on the phone.
