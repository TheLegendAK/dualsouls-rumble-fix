#!/usr/bin/env python3
"""Reproduce the tested HK: Dual Souls 1.0.3 controller-rumble APK patch locally.

Use only with a lawful copy of the exact supported upstream APK.
This tool never downloads game data, signs apps, installs apps, or accesses a phone.
"""
import argparse
import hashlib
import shutil
import struct
import subprocess
import tempfile
import zipfile
from pathlib import Path

EXPECTED_SHA256 = "dfa57c1087f81bb2f8672be84e63bd517be7d2d72eef56982c9d05c859d8536c"
METADATA = "assets/bin/Data/Managed/Metadata/global-metadata.dat"
PATCH_FILES = Path(__file__).resolve().parent / "rumble_patch"


def sha256(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def patch_decoded(root):
    metadata = root / METADATA
    b = bytearray(metadata.read_bytes())
    magic, version, literals, literals_size, data, data_size = struct.unpack_from("<6I", b)
    if magic != 0xFAB11BAF or version != 31:
        raise ValueError("Unsupported IL2CPP metadata format")
    if literals_size % 8 or literals + literals_size > len(b) or data + data_size > len(b):
        raise ValueError("Invalid metadata bounds")
    hits = []
    for size, off in struct.iter_unpack("<II", b[literals:literals + literals_size]):
        if size == 8 and off + size <= data_size and b[data + off:data + off + size] == b"vibrator":
            hits.append(data + off)
    if len(hits) != 1:
        raise ValueError(f"Expected exactly one service string, found {len(hits)}")
    b[hits[0]:hits[0] + 8] = b"hkrumble"
    metadata.write_bytes(b)

    activity = root / "smali/com/unity3d/player/UnityPlayerActivity.smali"
    text = activity.read_text(encoding="utf-8")
    if ".super Landroid/app/Activity;" not in text or "getSystemService(Ljava/lang/String;)Ljava/lang/Object;" in text:
        raise ValueError("Unexpected UnityPlayerActivity implementation")
    fragment = (PATCH_FILES / "activity_service.smali").read_text(encoding="utf-8")
    # The tested fragment was appended with a leading newline.
    activity.write_text(text + "\n" + fragment, encoding="utf-8")
    destination = root / "smali/com/radit/hkaux/HKRumbleRouter.smali"
    if destination.exists():
        raise ValueError("Rumble router already exists")
    shutil.copy2(PATCH_FILES / "HKRumbleRouter.smali", destination)


def verify(original, patched):
    with zipfile.ZipFile(original) as a, zipfile.ZipFile(patched) as b:
        names = set(a.namelist())
        if names != set(b.namelist()):
            raise ValueError("APK contents changed unexpectedly")
        changes = {name for name in names if a.getinfo(name).CRC != b.getinfo(name).CRC}
        if changes != {"classes.dex", METADATA}:
            raise ValueError(f"Unexpected modified entries: {changes}")
        old, new = a.read(METADATA), b.read(METADATA)
        if len(old) != len(new):
            raise ValueError("Metadata size changed")
        if new != old[:715603] + b"hkrumble" + old[715611:]:
            raise ValueError("Metadata differs beyond the validated service string")
        if b.testzip() is not None:
            raise ValueError("Patched APK is corrupt")
    print("Verified: only classes.dex and the 8-byte metadata service literal changed.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apk", required=True, type=Path, help="Original official Dual Souls 1.0.3 APK")
    parser.add_argument("--apktool", required=True, type=Path, help="Apktool JAR (tested with 3.0.3)")
    parser.add_argument("--java", default="java", help="Java executable")
    parser.add_argument("--out", required=True, type=Path, help="New unsigned output APK path")
    options = parser.parse_args()
    original, apktool, output = options.apk.resolve(), options.apktool.resolve(), options.out.resolve()
    if not original.is_file() or not apktool.is_file():
        parser.error("Input APK and Apktool JAR must exist")
    if output.exists():
        parser.error("Refusing to overwrite an existing output")
    actual = sha256(original)
    if actual != EXPECTED_SHA256:
        parser.error(f"Unsupported APK SHA-256: {actual}. This patch is deliberately version-pinned.")
    output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="dualsouls-rumble-") as tmp:
        root = Path(tmp) / "decoded"
        result = Path(tmp) / "patched.apk"
        subprocess.run([options.java, "-jar", str(apktool), "d", "--no-res", "-o", str(root), str(original)], check=True)
        patch_decoded(root)
        subprocess.run([options.java, "-jar", str(apktool), "b", str(root), "-o", str(result)], check=True)
        verify(original, result)
        shutil.copy2(result, output)
    print(f"Unsigned APK: {output}")
    print(f"SHA-256: {sha256(output)}")
    print("Align and sign locally before installing. No device changes were made.")


if __name__ == "__main__":
    main()
