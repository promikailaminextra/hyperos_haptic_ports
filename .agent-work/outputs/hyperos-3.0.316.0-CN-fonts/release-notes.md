# HyperOS 3.0.316.0 CN — `fonts.xml` + `font_fallback.xml`

Extracted from the `UltraDebloatedPlus-3.0.316.0-CN.zip` ROM linked in issue #36.

- Device: Redmi Note 11 Pro 5G / Poco X4 Pro 5G (`veux` / `peux`)
- Source Google Drive file: `1GYKYmQcAtReEY99MbkkflPXs0cD3Dv5G`
- ZIP SHA-256: `a638f24c2632ff53bc238c0c96b4afead5419038d6a704f0ac154ca74dd59df4`
- `imgs/super.img` SHA-256: `e8f5f1edeff820012920680e4bf2586fe77f3feaa01ef5a2969bf5ba1f28ca3b`
- `system_ext.img` SHA-256: `8ca00fa1842e8549579590ebf075cda8779cf3dc030d81dc8558f2fb00b22cad`

## Assets

| Asset | ROM source | Size | SHA-256 |
| --- | --- | ---: | --- |
| `fonts.xml` | `/system_ext/etc/hyper_fonts.xml` | 119428 | `388b8a96e1616cedfaf210afc5338edf93c0b7f362c4e7ecc5ff16269d76f852` |
| `font_fallback.xml` | `/system_ext/etc/hyper_font_fallback.xml` | 82091 | `4ba6dfb136d64aeefb6c88721a85ff3220223408918fd68189c0f223e24622d8` |

## Notes

- `/system/etc/fonts.xml` and `/system/etc/font_fallback.xml` in the ROM are
  symlinks to `/data/system/fonts/theme_webview/`, which is populated at boot.
  HyperOS 3 stores the actual configs as `hyper_fonts.xml` /
  `hyper_font_fallback.xml` (used for the default MiSans font) and legacy
  `miui_fonts.xml` / `miui_font_fallback.xml` under `/system_ext/etc/`.
- Both XML files are well-formed `familyset` documents (`fonts.xml`: 183
  families / 660 font entries; `font_fallback.xml`: 182 families / 460 font
  entries).

## Verify

```bash
sha256sum -c SHA256SUMS.txt
```
