#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-only
# Offline build. Dependencies are supplied by the person building the app.
set -eu
cd "$(dirname "$0")"
source env.sh
clam="${CLAMAV_PREFIX:-/usr/local/clamav}"
db="${CVD_DIR:-$PWD/database}"
ssl="${OPENSSL_INCLUDE:-/opt/homebrew/opt/openssl/include}"
if [[ ! -f "$ssl/openssl/ssl.h" && -f /usr/local/opt/openssl/include/openssl/ssl.h ]]; then
    ssl=/usr/local/opt/openssl/include
fi
require_file() {
    if [[ ! -r "$1" ]]; then echo "Missing input: $1 (see BUILD.md)" >&2; exit 1; fi
}
require_file "$ssl/openssl/ssl.h"
require_file "$clam/include/clamav.h"
require_file "$clam/include/clamav-version.h"
grep -Fq '#define CLAMAV_VERSION "1.4.7"' "$clam/include/clamav-version.h" || {
    echo "Expected ClamAV 1.4.7. See BUILD.md." >&2; exit 1; }
for name in main daily bytecode; do require_file "$db/$name.cvd"; done
libs=(libclamav.12 libclammspack.0 libclamunrar.12 libclamunrar_iface.12)
for lib in "${libs[@]}"; do require_file "$clam/lib/$lib.dylib"; done
stage="$(mktemp -d "$PWD/tmp/wolf.XXXXXXXX")"
app="$stage/银狼999扫描器-v0.2.2.app"
C="$app/Contents"
mkdir -p "$C"/{MacOS,Frameworks,Resources/Database}
cp Info.plist "$C/"
cp -R locales/*.lproj "$C/Resources/"
cp "$db"/{main,daily,bytecode}.cvd "$C/Resources/Database/"
cp LICENSE "$C/Resources/LICENSE"
if [[ -f "$clam/License.txt" ]]; then cp "$clam/License.txt" "$C/Resources/ClamAV-GPL-2.0.txt"; fi
if [[ -d assets ]]; then
    mkdir -p "$C/Resources/Media"
    for file in 'images (4).jpeg' honkai-star-rail-hsr.gif low-cortisol-hsr.gif silver-wolf-silver-wolf-99.gif silver-wolf-star-rail.gif; do
        if [[ -f "assets/$file" ]]; then cp "assets/$file" "$C/Resources/Media/"; fi
    done
fi
if [[ -f 'assets/images (4).jpeg' ]]; then
    swiftc -target "$(uname -m)-apple-macos14.8" icon.swift -o "$stage/asseticon"
    "$stage/asseticon"
    cp Wolf.icns "$C/Resources/"
else
    plutil -remove CFBundleIconFile "$C/Info.plist"
fi
for lib in "${libs[@]}"; do
    f="$C/Frameworks/$lib.dylib"
    cp -L "$clam/lib/$lib.dylib" "$f"
    chmod u+w "$f"
    install_name_tool -rpath /usr/local/clamav/lib @loader_path "$f"
    codesign --force -s - "$f"
done
for arch in arm64 x86_64; do
    swiftc -O -target "$arch-apple-macos14.8" -I "$ssl" -import-objc-header "$clam/include/clamav.h" src/*.swift -o "$stage/Wolf-$arch" -L "$clam/lib" -lclamav -Xlinker -rpath -Xlinker @executable_path/../Frameworks
done
lipo -create "$stage"/Wolf-{arm64,x86_64} -output "$C/MacOS/SilverWolf999"
codesign --force --sign - "$app"
codesign --verify --strict --deep "$app"
out="$PWD/dist/$(basename "$stage")"
mkdir -p "$out"
mv "$app" "$out/"
echo "Built $out/$(basename "$app")"
