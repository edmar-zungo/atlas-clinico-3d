#!/usr/bin/env python3
"""Configura o AndroidManifest.xml gerado para o Atlas Clinico 3D offline."""
from pathlib import Path

manifest = Path("android/app/src/main/AndroidManifest.xml")
xml = manifest.read_text(encoding="utf-8")
xml = xml.replace(
    'android:label="atlas_clinico_3d"',
    'android:label="Atlas Clínico 3D"',
)
if "android:usesCleartextTraffic" not in xml:
    xml = xml.replace(
        "<application",
        '<application android:usesCleartextTraffic="true"',
        1,
    )
manifest.write_text(xml, encoding="utf-8")
print("Patched", manifest)
