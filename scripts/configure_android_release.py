#!/usr/bin/env python3
"""Configure generated Android project for Myket & Cafe Bazaar release signing,
custom app label, and adaptive + legacy launcher icons."""

import base64
import os
import re
import shutil
import sys
from pathlib import Path

ROOT = Path.cwd()
ANDROID_DIR = ROOT / "android"
APP_DIR = ANDROID_DIR / "app"
RES_DIR = APP_DIR / "src" / "main" / "res"
MANIFEST_PATH = APP_DIR / "src" / "main" / "AndroidManifest.xml"
ICON_SRC_DIR = ROOT / "assets" / "icon" / "android_res"

APP_LABEL = "تفسیر آیات دین و زندگی"


def setup_icons():
    if not ICON_SRC_DIR.exists():
        raise FileNotFoundError(f"Missing icon directory: {ICON_SRC_DIR}")

    # Remove default Flutter launcher icons to prevent duplicate resource conflicts
    for mipmap_dir in RES_DIR.glob("mipmap-*"):
        for f in mipmap_dir.glob("ic_launcher*"):
            f.unlink()

    for src_sub in ICON_SRC_DIR.iterdir():
        if src_sub.is_dir():
            dst_sub = RES_DIR / src_sub.name
            dst_sub.mkdir(parents=True, exist_ok=True)
            for item in src_sub.iterdir():
                if item.is_file():
                    shutil.copy2(item, dst_sub / item.name)
    print("Configured Android launcher & adaptive icons.")


def setup_manifest():
    text = MANIFEST_PATH.read_text(encoding="utf-8")
    text = re.sub(r'android:label="[^"]*"', f'android:label="{APP_LABEL}"', text)
    if "android.permission.INTERNET" not in text:
        text = text.replace(
            "<application",
            '<uses-permission android:name="android.permission.INTERNET"/>\n    <application',
            1,
        )
    MANIFEST_PATH.write_text(text, encoding="utf-8")
    print(f"Configured AndroidManifest.xml with label: {APP_LABEL}")


def setup_signing():
    ks_b64 = os.environ.get("ANDROID_RELEASE_KEYSTORE_B64", "").strip()
    store_pass = os.environ.get("ANDROID_RELEASE_STORE_PASS", "").strip()
    key_alias = os.environ.get("ANDROID_RELEASE_KEY_ALIAS", "").strip()
    key_pass = os.environ.get("ANDROID_RELEASE_KEY_PASS", "").strip()

    if not all([ks_b64, store_pass, key_alias, key_pass]):
        raise RuntimeError(
            "Missing required release signing secrets! "
            "Refusing to build debug-signed APK for Myket/Cafe Bazaar."
        )

    ks_file = APP_DIR / "tafsir-release.jks"
    ks_file.write_bytes(base64.b64decode(ks_b64))

    key_props = ANDROID_DIR / "key.properties"
    key_props.write_text(
        f"storePassword={store_pass}\n"
        f"keyPassword={key_pass}\n"
        f"keyAlias={key_alias}\n"
        f"storeFile=tafsir-release.jks\n",
        encoding="utf-8",
    )

    kts_path = APP_DIR / "build.gradle.kts"
    groovy_path = APP_DIR / "build.gradle"

    if kts_path.exists():
        patch_gradle_kts(kts_path)
    elif groovy_path.exists():
        patch_gradle_groovy(groovy_path)
    else:
        raise FileNotFoundError("Neither build.gradle.kts nor build.gradle found!")


def patch_gradle_kts(path: Path):
    text = path.read_text(encoding="utf-8")

    imports = (
        "import java.util.Properties\n"
        "import java.io.FileInputStream\n\n"
        "val keystoreProperties = Properties()\n"
        'val keystorePropertiesFile = rootProject.file("key.properties")\n'
        "if (keystorePropertiesFile.exists()) {\n"
        "    keystoreProperties.load(FileInputStream(keystorePropertiesFile))\n"
        "}\n\n"
    )

    if "keystoreProperties" not in text:
        text = imports + text

    signing_block = """    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = file(keystoreProperties.getProperty("storeFile"))
            storePassword = keystoreProperties.getProperty("storePassword")
            enableV1Signing = true
            enableV2Signing = true
        }
    }

    buildTypes {"""

    if 'create("release")' not in text:
        if "buildTypes {" not in text:
            raise RuntimeError("Could not find buildTypes block in build.gradle.kts")
        text = text.replace("buildTypes {", signing_block, 1)

    if 'signingConfigs.getByName("debug")' not in text:
        raise RuntimeError("Could not find debug signingConfig reference in build.gradle.kts")

    text = text.replace(
        'signingConfigs.getByName("debug")',
        'signingConfigs.getByName("release")',
        1,
    )
    path.write_text(text, encoding="utf-8")
    print("Patched android/app/build.gradle.kts for permanent release signing (v1+v2).")


def patch_gradle_groovy(path: Path):
    text = path.read_text(encoding="utf-8")

    header = (
        "def keystoreProperties = new Properties()\n"
        "def keystorePropertiesFile = rootProject.file('key.properties')\n"
        "if (keystorePropertiesFile.exists()) {\n"
        "    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))\n"
        "}\n\n"
    )
    if "keystoreProperties" not in text:
        text = header + text

    signing_block = """    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile file(keystoreProperties['storeFile'])
            storePassword keystoreProperties['storePassword']
            v1SigningEnabled true
            v2SigningEnabled true
        }
    }

    buildTypes {"""

    if "signingConfigs {" not in text:
        text = text.replace("buildTypes {", signing_block, 1)

    text = text.replace("signingConfigs.debug", "signingConfigs.release", 1)
    path.write_text(text, encoding="utf-8")
    print("Patched android/app/build.gradle for permanent release signing (v1+v2).")


def main():
    setup_icons()
    setup_manifest()
    setup_signing()


if __name__ == "__main__":
    main()
