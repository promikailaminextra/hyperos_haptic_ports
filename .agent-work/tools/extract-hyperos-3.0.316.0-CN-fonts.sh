#!/usr/bin/env bash
#
# Extract HyperOS 3.0.316.0 CN fonts.xml and font_fallback.xml (issue #36)
#
# Source: public Google Drive flashable ZIP
#   https://drive.google.com/file/d/1GYKYmQcAtReEY99MbkkflPXs0cD3Dv5G/view
#   UltraDebloatedPlus-3.0.316.0-CN.zip
#
# In this HyperOS 3 ROM, /system/etc/fonts.xml and /system/etc/font_fallback.xml
# are symlinks to /data/system/fonts/theme_webview/, which is populated at boot
# from /system_ext/etc/{miui_fonts.xml,miui_font_fallback.xml} and swapped by
# miui-framework to /system_ext/etc/{hyper_fonts.xml,hyper_font_fallback.xml}
# for the default MiSans font. The HyperOS 3 default configs are therefore
# hyper_fonts.xml and hyper_font_fallback.xml.
#
# This script downloads the ROM, extracts imgs/super.img, dumps system_ext_a and
# pulls:
#   /etc/hyper_fonts.xml          -> fonts.xml
#   /etc/hyper_font_fallback.xml  -> font_fallback.xml
#
# Usage:
#   ./extract-hyperos-3.0.316.0-CN-fonts.sh [WORK_DIR] [OUT_DIR]
#
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$HERE/../.." && pwd)"

WORK="${1:-$REPO_ROOT/.agent-work/tmp/hyperos-3.0.316.0-CN-fonts-work}"
OUT="${2:-$REPO_ROOT/.agent-work/outputs/hyperos-3.0.316.0-CN-fonts}"

DRIVE_ID="1GYKYmQcAtReEY99MbkkflPXs0cD3Dv5G"
ZIP_BYTES="4884383217"
ZIP_SHA256="a638f24c2632ff53bc238c0c96b4afead5419038d6a704f0ac154ca74dd59df4"
SUPER_BYTES="9126805504"
SUPER_SHA256="e8f5f1edeff820012920680e4bf2586fe77f3feaa01ef5a2969bf5ba1f28ca3b"
SYSTEM_EXT_SHA256="8ca00fa1842e8549579590ebf075cda8779cf3dc030d81dc8558f2fb00b22cad"
FONTS_SHA256="388b8a96e1616cedfaf210afc5338edf93c0b7f362c4e7ecc5ff16269d76f852"
FALLBACK_SHA256="4ba6dfb136d64aeefb6c88721a85ff3220223408918fd68189c0f223e24622d8"

die() { echo "error: $*" >&2; exit 1; }

command -v curl >/dev/null || die "curl is required"
command -v unzip >/dev/null || die "unzip is required"
command -v debugfs >/dev/null || die "debugfs (e2fsprogs) is required"
command -v python3 >/dev/null || die "python3 is required"

mkdir -p "$WORK" "$OUT"
WORK="$(cd "$WORK" && pwd)"
OUT="$(cd "$OUT" && pwd)"
cd "$WORK"

if [ ! -f source.zip ]; then
    echo "==> Downloading source ZIP from Google Drive"
    "$HERE/download-gdrive-chunked.sh" "$DRIVE_ID" "$ZIP_BYTES" "$WORK/source.zip" "$ZIP_SHA256"
else
    echo "==> Verifying existing source.zip"
    echo "$ZIP_SHA256  source.zip" | sha256sum -c -
fi

if [ ! -f super.img ]; then
    echo "==> Extracting imgs/super.img from source.zip"
    rm -rf unpacked
    unzip -o source.zip imgs/super.img -d unpacked
    mv unpacked/imgs/super.img super.img
    rm -rf unpacked
fi

echo "==> Verifying super.img"
[ "$(stat -c %s super.img)" = "$SUPER_BYTES" ] || die "super.img size mismatch"
echo "$SUPER_SHA256  super.img" | sha256sum -c -

echo "==> Dumping system_ext_a"
rm -rf images
mkdir -p images
python3 "$HERE/extract-super-partitions.py" --super super.img --out images --partitions system_ext_a
echo "$SYSTEM_EXT_SHA256  images/system_ext.img" | sha256sum -c -

echo "==> Extracting font XMLs"
rm -f "$OUT/fonts.xml" "$OUT/font_fallback.xml"
debugfs -R "dump /etc/hyper_fonts.xml $OUT/fonts.xml" images/system_ext.img >/dev/null 2>&1
debugfs -R "dump /etc/hyper_font_fallback.xml $OUT/font_fallback.xml" images/system_ext.img >/dev/null 2>&1

(cd "$OUT" && echo "$FONTS_SHA256  fonts.xml" | sha256sum -c -)
(cd "$OUT" && echo "$FALLBACK_SHA256  font_fallback.xml" | sha256sum -c -)

echo "==> Done: $OUT/fonts.xml and $OUT/font_fallback.xml"
