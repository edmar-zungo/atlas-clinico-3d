#!/usr/bin/env python3
"""Configura AndroidManifest.xml (INTERNET para servidor loopback 127.0.0.1 do
model_viewer_plus em Release + usesCleartextTraffic + networkSecurityConfig),
minSdk 24, Splash Screen escuro (#0B1120) e gradle.properties para CI."""
import re
from pathlib import Path

# 1. network_security_config.xml (permite HTTP apenas em localhost / 127.0.0.1)
net_sec_path = Path("android/app/src/main/res/xml/network_security_config.xml")
net_sec_path.parent.mkdir(parents=True, exist_ok=True)
net_sec_path.write_text(
    """<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
    <domain-config cleartextTrafficPermitted="true">
        <domain includeSubdomains="true">localhost</domain>
        <domain includeSubdomains="true">127.0.0.1</domain>
    </domain-config>
</network-security-config>
""",
    encoding="utf-8",
)
print("Created", net_sec_path)

# 2. AndroidManifest.xml: INTERNET permission (obrigatório em Release para bind 127.0.0.1!)
manifest = Path("android/app/src/main/AndroidManifest.xml")
xml = manifest.read_text(encoding="utf-8")

if "android.permission.INTERNET" not in xml:
    xml = xml.replace(
        "<application",
        '    <uses-permission android:name="android.permission.INTERNET" />\n\n    <application',
        1,
    )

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

if "android:networkSecurityConfig" not in xml:
    xml = xml.replace(
        "<application",
        '<application android:networkSecurityConfig="@xml/network_security_config"',
        1,
    )

manifest.write_text(xml, encoding="utf-8")
print("Patched", manifest)

# 3. Garantir minSdk = 24 (exigido por model_viewer_plus / webview_flutter_android)
for gradle_rel in [
    "android/app/build.gradle.kts",
    "android/app/build.gradle",
]:
    gp = Path(gradle_rel)
    if gp.exists():
        text = gp.read_text(encoding="utf-8")
        new_text = re.sub(
            r"minSdk\s*=\s*flutter\.minSdkVersion",
            "minSdk = 24",
            text,
        )
        new_text = re.sub(
            r"minSdkVersion\s+flutter\.minSdkVersion",
            "minSdkVersion 24",
            new_text,
        )
        if new_text != text:
            gp.write_text(new_text, encoding="utf-8")
            print("Patched minSdk=24 in", gp)

# 4. Dark Clinical Splash Screen (#0B1120)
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

# 5. Gradle memory caps para evitar crash OOM do Gradle daemon no CircleCI
gradle_props = Path("android/gradle.properties")
gradle_props.write_text(
    """org.gradle.jvmargs=-Xmx2048m -XX:MaxMetaspaceSize=512m -XX:+HeapDumpOnOutOfMemoryError
org.gradle.daemon=false
org.gradle.parallel=false
org.gradle.workers.max=2
kotlin.daemon.jvmargs=-Xmx1024m
android.useAndroidX=true
android.enableJetifier=false
""",
    encoding="utf-8",
)
print("Patched low-RAM gradle.properties:", gradle_props)
