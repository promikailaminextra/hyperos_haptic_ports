#!/usr/bin/env bash
#
# Verify the HyperOS 3.0.316.0 CN fonts.xml / font_fallback.xml outputs
# (issue #36). Optionally pass a directory containing the files.
#
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DIR="${1:-$HERE/../outputs/hyperos-3.0.316.0-CN-fonts}"

FONTS_SHA256="388b8a96e1616cedfaf210afc5338edf93c0b7f362c4e7ecc5ff16269d76f852"
FALLBACK_SHA256="4ba6dfb136d64aeefb6c88721a85ff3220223408918fd68189c0f223e24622d8"

die() { echo "error: $*" >&2; exit 1; }

cd "$DIR"
[ -f fonts.xml ] || die "missing fonts.xml"
[ -f font_fallback.xml ] || die "missing font_fallback.xml"

echo "$FONTS_SHA256  fonts.xml" | sha256sum -c -
echo "$FALLBACK_SHA256  font_fallback.xml" | sha256sum -c -

python3 - <<'EOF'
import sys
import xml.etree.ElementTree as ET

for name, min_families, min_fonts in [
    ("fonts.xml", 100, 400),
    ("font_fallback.xml", 100, 300),
]:
    root = ET.parse(name).getroot()
    assert root.tag == "familyset", f"{name}: unexpected root {root.tag}"
    families = len(root.findall("family"))
    fonts = len(root.findall(".//font"))
    assert families >= min_families, f"{name}: only {families} families"
    assert fonts >= min_fonts, f"{name}: only {fonts} fonts"
    print(f"{name}: OK ({families} families, {fonts} fonts)")
EOF

echo "ALL CHECKS PASSED"
