mkdir -p cache tmp
export TMPDIR="$PWD/tmp/"
export CLANG_MODULE_CACHE_PATH="$PWD/cache"
DEV="${DEVELOPER_DIR:-$(xcode-select -p)}"
export SDKROOT="$DEV/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk"
export PATH="$DEV/Toolchains/XcodeDefault.xctoolchain/usr/bin:/usr/bin:/bin:/usr/sbin:/sbin"
if [[ ! -d "$SDKROOT" ]]; then
    echo "Select a full Xcode installation or set DEVELOPER_DIR to its Contents/Developer directory." >&2
    exit 1
fi
