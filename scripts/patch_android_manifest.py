#!/usr/bin/env python3
"""Configura AndroidManifest.xml e Splash Screen escuro (#0B1120) para o Atlas Clínico 3D."""
from pathlib import Path

# 1. AndroidManifest: nome da app + cleartext localhost para model_viewer_plus offline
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

# 2. Dark Clinical Splash Screen (#0B1120) para evitar flash branco no arranque
dark_splash = """<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item>
        <shape android:shape="rectangle">
            <solid android:color="#0B1120" />
        </shape>
    </item>
</layer-list>
"""
for rel in [
    "android/app/src/main/res/drawable/launch_background.xml",
    "android/app/src/main/res/drawable-v21/launch_background.xml",
]:
    p = Path(rel)
    if p.parent.exists():
        p.write_text(dark_splash, encoding="utf-8")
        print("Patched dark splash:", p)
