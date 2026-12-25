#!/bin/bash
# Builds Fishy McFish's own Godot 4.7.2 Android export templates: 2D only, without unused
# modules, optimised for size, with the patches in this folder (see README, "Custom Godot
# build"). Run from Git Bash:
#
#   tools/godot_template/build.sh [release|debug|both]   (default: release)
#
# Needs Python with SCons (`python -m pip install --user scons`), JDK 17 and the Android SDK
# with NDK 29.0.14206865 (`sdkmanager "ndk;29.0.14206865"`). The Godot source is cloned to
# GODOT_SRC (default: next to this repo, ../godot-4.7.2-src). The templates end up in
# build/godot_templates/ (android_release.apk, android_debug.apk, android_source.zip).
set -euo pipefail

TARGETS="${1:-release}"
REPO="$(cd "$(dirname "$0")/../.." && pwd)"
SRC="${GODOT_SRC:-$REPO/../godot-4.7.2-src}"
OUT="$REPO/build/godot_templates"
TAG="4.7.2-stable"
# The NDK path must not contain spaces (the compiler path breaks), hence the 8.3 short name of
# "C:/Program Files/Android/Sdk".
export ANDROID_HOME="${ANDROID_HOME:-C:/PROGRA~1/Android/Sdk}"
# Gradle (which packs the templates) calls `scons`: put pip's user Scripts folder on the PATH.
PATH="$(cygpath -u "$(python -c "import sysconfig; print(sysconfig.get_path('scripts', 'nt_user'))")"):$PATH"
export PATH

if [ ! -d "$SRC/.git" ]; then
	git clone --depth 1 --branch "$TAG" https://github.com/godotengine/godot.git "$SRC"
fi
# Swappy frame pacing, which the official templates contain; without it the game stutters.
if [ ! -d "$SRC/thirdparty/swappy-frame-pacing/arm64-v8a" ]; then
	(cd "$SRC" && python misc/scripts/install_swappy_android.py)
fi

# Start from the clean tag and apply our patches (removing the files they add first, which
# checkout leaves behind).
git -C "$SRC" checkout -q -- .
for f in $(awk '/^--- \/dev\/null/{getline; sub(/^\+\+\+ b\//, ""); print}' "$REPO"/tools/godot_template/*.patch); do
	rm -f "${SRC:?}/${f:?}"
done
for p in "$REPO"/tools/godot_template/*.patch; do
	git -C "$SRC" apply "$p"
done

# Features the game does not use. It is 2D only: no 3D, physics, navigation or XR, and uses
# Ogg/WAV audio, imported textures (WebP inside lossy .ctex, so webp stays), TTF fonts and
# SVG (the default theme's icons).
FLAGS=(
	platform=android
	optimize=size
	lto=full
	# Symbols for readable native crash reports in Play Console: the libraries in the templates
	# stay stripped, the unstripped ones go into bin/android-template-<target>-native-symbols.zip
	# (one folder per ABI), which tools/build_android_release.sh hands on with each release.
	debug_symbols=yes
	separate_debug_symbols=yes
	disable_3d=yes
	disable_physics_2d=yes
	disable_physics_3d=yes
	disable_navigation_2d=yes
	disable_navigation_3d=yes
	disable_xr=yes
	module_basis_universal_enabled=no
	module_bmp_enabled=no
	module_camera_enabled=no
	module_csg_enabled=no
	module_dds_enabled=no
	module_enet_enabled=no
	module_fbx_enabled=no
	module_gltf_enabled=no
	module_godot_physics_2d_enabled=no
	module_godot_physics_3d_enabled=no
	module_gridmap_enabled=no
	module_hdr_enabled=no
	module_interactive_music_enabled=no
	module_jolt_physics_enabled=no
	module_jpg_enabled=no
	module_jsonrpc_enabled=no
	module_ktx_enabled=no
	module_lightmapper_rd_enabled=no
	module_meshoptimizer_enabled=no
	module_mobile_vr_enabled=no
	module_mp3_enabled=no
	module_msdfgen_enabled=no
	module_multiplayer_enabled=no
	module_navigation_2d_enabled=no
	module_navigation_3d_enabled=no
	module_noise_enabled=no
	module_objectdb_profiler_enabled=no
	module_openxr_enabled=no
	module_raycast_enabled=no
	module_tga_enabled=no
	module_theora_enabled=no
	module_upnp_enabled=no
	module_vhacd_enabled=no
	module_visual_shader_enabled=no
	module_webrtc_enabled=no
	module_websocket_enabled=no
	module_webxr_enabled=no
	module_xatlas_unwrap_enabled=no
)

build() { # build <template_release|template_debug>
	(cd "$SRC" && python -m SCons "${FLAGS[@]}" target="$1" arch=arm32 -j"$(nproc)")
	(cd "$SRC" && python -m SCons "${FLAGS[@]}" target="$1" arch=arm64 -j"$(nproc)")
}

# Packs the libraries into android_<target>.apk and android_source.zip (SCons'
# generate_android_binaries fails to find gradlew.bat on Windows, so run it here; Git Bash runs
# the .bat itself, `cmd //c gradlew.bat` did not find it).
package() {
	(cd "$SRC/platform/android/java" && ./gradlew.bat generateGodotTemplates --quiet)
}

case "$TARGETS" in
	release) build template_release ;;
	debug) build template_debug ;;
	both) build template_release; build template_debug ;;
	*) echo "usage: $0 [release|debug|both]"; exit 1 ;;
esac
package

mkdir -p "$OUT"
cp -v "$SRC"/bin/android_*.apk "$SRC"/bin/android_source.zip "$SRC"/bin/godot-lib.template_*.aar \
	"$SRC"/bin/android-template-*-native-symbols.zip "$OUT"/
ls -la "$OUT"
