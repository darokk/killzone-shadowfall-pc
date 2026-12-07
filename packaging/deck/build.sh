#!/usr/bin/env bash
# Builds dist/KillzoneShadowFall-Deck-<version>.tar.gz: a folder for SteamOS (Steam Deck) and other
# Linux systems with glibc 2.38+ and a libstdc++ at least as new as the build machine's.
#   bash packaging/deck/build.sh            (after GOW3_CPU=deck bash build.sh, on Ubuntu 24.04)
# The launcher runs on the system's Python 3 and Tk (SteamOS has both), not a frozen copy, and the
# game finds its bundled libraries through RUNPATH ($ORIGIN), never LD_LIBRARY_PATH, so neither
# Python nor the Vulkan driver loads them. libstdc++/libgcc_s/glibc and the graphics, sound and
# window-system libraries come from the system.
set -euo pipefail
cd -- "$(dirname -- "$0")/../.."
[[ -f out/gow3-probe && -f out/gpu/libgow3gpu.so ]] || { echo 'Build first: GOW3_CPU=deck bash build.sh' >&2; exit 1; }
command -v patchelf >/dev/null || { echo 'Need patchelf' >&2; exit 1; }
version=$(sed -n "s/^VERSION = '\(.*\)'/\1/p" launcher/kzsf_launcher.py)-deck
name=KillzoneShadowFall-Deck-$version
root=out/deck-package/$name
rm -rf out/deck-package && mkdir -p "$root/bin/gpu" "$root/lib" "$root/launcher"

install -m755 out/gow3-probe out/gow3-gpu-capabilities "$root/bin/"
install -m755 out/gpu/libgow3gpu.so "$root/bin/gpu/"
cp run.py LICENSE "$root/"
cp -r scripts patches "$root/"
cp -r launcher/. "$root/launcher/"
install -m755 packaging/deck/kzsf.sh packaging/deck/kzsf-pgo.sh "$root/"
install -m644 packaging/deck/README-Deck.md "$root/"
find "$root" -name __pycache__ -prune -exec rm -r {} +

# Libraries the system provides: bundling them breaks drivers, the display or sound, or (libstdc++)
# makes an older copy shadow the newer one Mesa needs.
excluded='^(ld-linux.*|libc|libm|libdl|librt|libpthread|libresolv|libutil|libnsl|libanl|libvulkan|libGL|libGLX|libGLdispatch|libEGL|libOpenGL|libgbm|libdrm.*|libX11|libX11-xcb|libxcb.*|libXau|libXdmcp|libXext|libXfixes|libXrender|libXi|libXcursor|libXrandr|libwayland-.*|libasound|libudev|libpulse.*|libfontconfig|libfreetype|libOpenCL|libva.*|libvdpau|libvpl|libnvidia-.*|libcuda|libz|libstdc\+\+|libgcc_s|libdbus-1|libsystemd)\.so'
declare -A seen
bundle() {
    local line lib name
    while read -r line; do
        lib=$(awk '/=> \//{print $3}' <<<"$line"); [[ -n $lib ]] || continue
        name=$(basename -- "$lib"); [[ ${seen[$name]:-} ]] && continue; seen[$name]=1
        [[ $name =~ $excluded ]] && continue
        install -m755 "$lib" "$root/lib/$name"
        bundle "$lib"
    done < <(ldd "$1")
}
bundle out/gpu/libgow3gpu.so
bundle out/gow3-probe
for lib in "$root"/lib/*.so*; do patchelf --set-rpath '$ORIGIN' "$lib"; done
patchelf --set-rpath '$ORIGIN/gpu:$ORIGIN/../lib' "$root/bin/gow3-probe"
patchelf --set-rpath '$ORIGIN/../lib' "$root/bin/gow3-gpu-capabilities"
patchelf --set-rpath '$ORIGIN/../../lib' "$root/bin/gpu/libgow3gpu.so"
# Debug info stays out of the package (out/ keeps it for symbolising crash logs).
strip --strip-debug "$root/bin/gow3-probe" "$root/bin/gpu/libgow3gpu.so"
find "$root/lib" -name '*.so*' -exec strip --strip-unneeded {} + 2>/dev/null || true

max_glibc=${GOW3_MAX_GLIBC:-2.39}
need=$(find "$root/bin" "$root/lib" -type f -exec objdump -T {} + 2>/dev/null |
       grep -o 'GLIBC_2\.[0-9.]*' | sed 's/GLIBC_//' | sort -uV | tail -1 || true)
if [[ $(printf '%s\n' "$need" "$max_glibc" | sort -V | tail -1) != "$max_glibc" ]]; then
    echo "The package needs glibc $need, newer than $max_glibc: build on Ubuntu 24.04" >&2; exit 1
fi
cpu=$(grep -o 'GOW3_CPU:STRING=[a-z0-9-]*' out/gpu/CMakeCache.txt | cut -d= -f2 || true)
echo "Minimum glibc $need; libraries bundled: $(ls "$root/lib" | wc -l); CPU target: ${cpu:-generic}"
mkdir -p dist
tar -C out/deck-package -czf "dist/$name.tar.gz" "$name"
ls -lh "dist/$name.tar.gz"
