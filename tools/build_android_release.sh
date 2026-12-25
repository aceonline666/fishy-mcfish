#!/usr/bin/env bash
# Build the signed Play Store bundle (build/fishy-mcfish.aab). It only builds: uploading to
# Play Console is done by hand.
#
# The upload keystore and its password live in 1Password (personal account, vault "Gaming",
# item "Fishy McFish Key"). The item is read with one op call (one authorization prompt); the
# keystore comes from its base64 field and is written to a temp folder deleted on exit.
#
# Usage: tools/build_android_release.sh [--bump]
#   --bump   raise version/code in the "Android Play Store" preset by one before exporting
#            (Play rejects an upload whose version code was already used)
#
# Overrides: GODOT (path to the Godot exe), OP_ACCOUNT, OP_VAULT, OP_ITEM, ANDROID_HOME, JAVA_HOME.
set -euo pipefail

cd "$(dirname "$0")/.."

GODOT="${GODOT:-C:/Program Files/Godot/Godot_v4.7.2-stable_win64.exe}"
PRESET="Android Play Store"
OUT="build/fishy-mcfish.aab"
OP_ACCOUNT="${OP_ACCOUNT:-my.1password.eu}"
OP_VAULT="${OP_VAULT:-Gaming}"
OP_ITEM="${OP_ITEM:-Fishy McFish Key}"
export ANDROID_HOME="${ANDROID_HOME:-C:/Program Files/Android/Sdk}"
export JAVA_HOME="${JAVA_HOME:-C:/Program Files/Microsoft/jdk-17.0.20.101-hotspot}"

die() { echo "error: $*" >&2; exit 1; }

# 1Password CLI: on PATH, or where winget puts it
OP="$(command -v op || true)"
[ -n "$OP" ] || OP="$(ls "$LOCALAPPDATA"/Microsoft/WinGet/Packages/AgileBits.1Password.CLI_*/op.exe 2>/dev/null | head -n1 || true)"
[ -n "$OP" ] || die "1Password CLI (op) not found; install it with: winget install AgileBits.1Password.CLI"
[ -f "$GODOT" ] || die "Godot not found at $GODOT (set GODOT=...)"
[ -d "$ANDROID_HOME/platforms/android-35" ] || die "Android SDK platform 35 missing in $ANDROID_HOME"

if [ "${1:-}" = "--bump" ]; then
    # The preset's second block ([preset.1.options]) is the Play Store one
    code="$(awk '/^\[preset\.1\.options\]/{f=1} f&&/^version\/code=/{sub(/.*=/,"");print;exit}' export_presets.cfg | tr -d '\r')"
    [ -n "$code" ] || die "could not find version/code in preset.1"
    sed -i "/^\[preset\.1\.options\]/,\$ s/^version\/code=.*/version\/code=$((code + 1))/" export_presets.cfg
    echo "version/code: $code -> $((code + 1))"
fi

WORK="$(mktemp -d)"
trap 'rm -rf "${WORK:?}"' EXIT
KEYSTORE="$WORK/release.keystore"

echo "Reading the upload key from 1Password..."
ITEM_JSON="$("$OP" --account "$OP_ACCOUNT" item get "$OP_ITEM" --vault "$OP_VAULT" --format json)"     || die "could not read the 1Password item (is 1Password unlocked?)"
field() { python -c 'import sys,json; f={x.get("label"):x.get("value","") for x in json.load(sys.stdin)["fields"]}; sys.stdout.write(f.get(sys.argv[1],""))' "$1" <<<"$ITEM_JSON"; }
field keystore_b64 | base64 -d > "$KEYSTORE"
[ -s "$KEYSTORE" ] || die "item has no keystore_b64 field"
GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="$(field password)"
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$(cygpath -m "$KEYSTORE")"
export GODOT_ANDROID_KEYSTORE_RELEASE_USER="$(field "Key alias")"
: "${GODOT_ANDROID_KEYSTORE_RELEASE_USER:=fishy}"
ITEM_JSON=""

# Our own Godot build (tools/godot_template/build.sh): 2D only, smaller, and patched so it starts
# on Adreno 3xx GPUs. The preset's gradle_build/android_source_template points to it, and
# --install-android-build-template reinstalls android/build from it on every export, so the
# bundle never gets the official engine (which crashes on those devices).
SOURCE_ZIP="build/godot_templates/android_source.zip"
[ -s "$SOURCE_ZIP" ] || die "$SOURCE_ZIP missing: build it with tools/godot_template/build.sh"

# The mapping file of an earlier export must not be taken for this one's.
rm -f "$OUT" android/build/build/outputs/mapping/standardRelease/mapping.txt
echo "Exporting \"$PRESET\"..."
"$GODOT" --headless --path . --install-android-build-template --export-release "$PRESET" 2>&1 | grep -viE "pass:|password" | tail -n "${LOG_LINES:-8}" || true
[ -s "$OUT" ] || die "export produced no $OUT"
# Listed once and checked without a pipe: with pipefail, `unzip -l | grep -q` fails at random, as
# grep quits at the first match and unzip, still listing, dies of the closed pipe.
LISTING="$(unzip -l "$OUT")"
grep -q "base/lib/armeabi-v7a/libgodot_android.so" <<<"$LISTING" || die "$OUT has no 32-bit engine library"
[ "$(awk '/base\/lib\/arm64-v8a\/libgodot_android.so/{print $1}' <<<"$LISTING")" -lt 60000000 ] \
    || die "$OUT contains the official (large) engine library, not our own build"

verify="$("$JAVA_HOME/bin/jarsigner.exe" -verify "$OUT" 2>&1 || true)"
grep -q "jar verified" <<<"$verify" || die "$OUT is not validly signed"
MANIFEST="$(unzip -p "$OUT" base/manifest/AndroidManifest.xml | tr -d '\0')"
grep -q "com.aceonline666.fishymcfish" <<<"$MANIFEST" || die "unexpected package name in $OUT"

# The R8 mapping file ("Offenlegungsdatei" / deobfuscation file) for Play Console, which turns
# the shrunk Java/Kotlin names in crash reports back into the real ones. The template's release
# build runs R8 (tools/godot_template/0002-android-release-r8-mapping.patch).
MAPPING_SRC="android/build/build/outputs/mapping/standardRelease/mapping.txt"
MAPPING="build/fishy-mcfish-mapping.txt"
rm -f "$MAPPING"
[ -s "$MAPPING_SRC" ] || die "no R8 mapping file at $MAPPING_SRC: is the template's release build shrunk (patch 0002)?"
cp "$MAPPING_SRC" "$MAPPING"

# Native debug symbols for Play Console, which turn the addresses in native crash reports into
# function names. Our own engine build writes them next to its templates
# (tools/godot_template/build.sh, debug_symbols=yes separate_debug_symbols=yes). They only fit
# the libraries of that very build, so each ABI's GNU build ID must match the bundle's.
SYMBOLS="build/native-debug-symbols.zip"
SYMBOLS_SRC="build/godot_templates/android-template-release-native-symbols.zip"
READELF="$ANDROID_HOME/ndk/29.0.14206865/toolchains/llvm/prebuilt/windows-x86_64/bin/llvm-readelf.exe"
rm -f "$SYMBOLS"
SYMBOLS_NOTE="No native debug symbols: $SYMBOLS_SRC is missing (rebuild the templates with tools/godot_template/build.sh)."
if [ -s "$SYMBOLS_SRC" ]; then
    python - "$OUT" "$SYMBOLS_SRC" "$READELF" "$(cygpath -m "$WORK")" <<'PY' || die "the native debug symbols do not match the engine in $OUT: rebuild the templates and export again"
import re, subprocess, sys, zipfile
bundle, symbols, readelf, work = sys.argv[1:]
def build_id(data: bytes, name: str) -> str:
    path = f"{work}/{name}.so"
    open(path, "wb").write(data)
    found = re.search(r"Build ID:\s*([0-9a-f]+)", subprocess.run([readelf, "-n", path], capture_output=True, text=True).stdout)
    return found.group(1) if found else ""
with zipfile.ZipFile(bundle) as b, zipfile.ZipFile(symbols) as s:
    abis = sorted(n.split("/")[2] for n in b.namelist() if n.endswith("/libgodot_android.so"))
    for abi in abis:
        shipped = build_id(b.read(f"base/lib/{abi}/libgodot_android.so"), f"shipped_{abi}")
        symbol = build_id(s.read(f"{abi}/libgodot_android.so"), f"symbols_{abi}")
        print(f"{abi}: build ID {shipped or '?'} (symbols {symbol or '?'})")
        if not shipped or shipped != symbol:
            sys.exit(1)
PY
    cp "$SYMBOLS_SRC" "$SYMBOLS"
    SYMBOLS_NOTE="Native debug symbols: $SYMBOLS ($(du -h "$SYMBOLS" | cut -f1)). Upload it with the release (App bundle
explorer > the version > Downloads > Native debug symbols)."
fi

code="$(awk '/^\[preset\.1\.options\]/{f=1} f&&/^version\/code=/{sub(/.*=/,"");print;exit}' export_presets.cfg | tr -d '\r')"
name="$(awk '/^\[preset\.1\.options\]/{f=1} f&&/^version\/name=/{sub(/.*=/,"");print;exit}' export_presets.cfg | tr -d '\r')"
echo
echo "Signed bundle ready: $OUT ($(du -h "$OUT" | cut -f1)), version code $code, name $name"
echo "R8 mapping file: $MAPPING. Upload it with the release (App bundle explorer > the version >"
echo "Downloads > ReTrace mapping file / Offenlegungsdatei), or Play Console keeps warning."
echo "$SYMBOLS_NOTE"
echo "Not uploaded. To release: Play Console > Release > Testing > Internal testing > Create new release."
