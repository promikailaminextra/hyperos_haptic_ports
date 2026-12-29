# HyperOS 3.0.316.0 CN font configuration extraction (issue #36)

`fonts.xml` and `font_fallback.xml` extracted directly from the linked ROM.

## Source

- **Google Drive file id:** `1GYKYmQcAtReEY99MbkkflPXs0cD3Dv5G`
- **File:** `UltraDebloatedPlus-3.0.316.0-CN.zip`
- **Size:** `4,884,383,217` bytes
- **SHA-256:** `a638f24c2632ff53bc238c0c96b4afead5419038d6a704f0ac154ca74dd59df4`
- **`imgs/super.img` SHA-256:** `e8f5f1edeff820012920680e4bf2586fe77f3feaa01ef5a2969bf5ba1f28ca3b`
- **`system_ext.img` SHA-256:** `8ca00fa1842e8549579590ebf075cda8779cf3dc030d81dc8558f2fb00b22cad`

`/system/etc/fonts.xml` and `/system/etc/font_fallback.xml` are symlinks to
`/data/system/fonts/theme_webview/`. `init.miui.ext.rc` populates that directory
from `/system_ext/etc/{miui_fonts.xml,miui_font_fallback.xml}`, and
`miui-framework.jar` (`SymlinkUtils.doProcessSymlink`) swaps the symlinks to
`/system_ext/etc/{hyper_fonts.xml,hyper_font_fallback.xml}` when using the
default MiSans font. The HyperOS 3 default configs are therefore the `hyper_*`
pair.

## Extracted files

| Local file | ROM path | Size | SHA-256 |
| --- | --- | ---: | --- |
| `fonts.xml` | `/system_ext/etc/hyper_fonts.xml` | 119428 | `388b8a96e1616cedfaf210afc5338edf93c0b7f362c4e7ecc5ff16269d76f852` |
| `font_fallback.xml` | `/system_ext/etc/hyper_font_fallback.xml` | 82091 | `4ba6dfb136d64aeefb6c88721a85ff3220223408918fd68189c0f223e24622d8` |

The same `system_ext` image also contains the legacy pair
`/system_ext/etc/miui_fonts.xml` (`545d04e233b3de3593497db7c929501551fd86f01015dcd6640fc9d46735607c`)
and `/system_ext/etc/miui_font_fallback.xml`
(`88d89e0107db6d2963674cc9428be55880d09e0218d1e66051515019cf23f440`),
which match the existing `hyperos-3.0.316.0-CN-system` manifests.

## Reproduce

```bash
# Download the ROM, dump system_ext_a and extract both XML files
.agent-work/tools/extract-hyperos-3.0.316.0-CN-fonts.sh

# Verify the local outputs
.agent-work/tests/verify-hyperos-3.0.316.0-CN-fonts.sh
```

## Release

Assets are published at:

<https://github.com/promikailaminextra/hyperos_haptic_ports/releases/tag/hyperos-3.0.316.0-CN-fonts>
