#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$HOME/.blood/bin:$HOME/.local/bin:$PATH"
app="${1:-build/PortPulse.app}"
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
mkdir -p "$app/Contents/"{Resources,MacOS}
cp Info.plist "$app/Contents/"
plutil -convert binary1 "$app/Contents/Info.plist"
cp Assets/*.png "$app/Contents/Resources/"
if [[ ! -f "$app/Contents/Resources/PortPulse.icns" || Icon.svg -nt "$app/Contents/Resources/PortPulse.icns" ]]; then
    sips -s format png Icon.svg --out "$temp/icon.png" >/dev/null
    if command -v python3 >/dev/null 2>&1 && command -v rimage >/dev/null 2>&1; then
        for px in 16 32 128 1024; do sips -z "$px" "$px" "$temp/icon.png" --out "$temp/i_$px.png" >/dev/null; done
        rimage oxipng --effort 6 -x --quantization 90 --dithering 20 --quiet -d "$temp/o" "$temp"/i_*.png
        python3 - "$temp/o" "$app/Contents/Resources/PortPulse.icns" <<'PY'
import os, struct, sys
d, out = sys.argv[1], sys.argv[2]
chunks = [t + struct.pack(">I", 8 + len(b)) + b for t, p in ((b"icp4",16),(b"icp5",32),(b"ic07",128),(b"ic10",1024)) for b in (open(os.path.join(d, f"i_{p}.png"), "rb").read(),)]
body = b"".join(chunks)
open(out, "wb").write(b"icns" + struct.pack(">I", 8 + len(body)) + body)
PY
    else
        mkdir "$temp/PortPulse.iconset"
        for n in 16 32 128 256 512; do
            for s in 1 2; do
                suf=""; if [[ $s == 2 ]]; then suf="@2x"; fi
                sips -z "$((n*s))" "$((n*s))" "$temp/icon.png" --out "$temp/PortPulse.iconset/icon_${n}x${n}${suf}.png" >/dev/null
            done
        done
        iconutil -c icns "$temp/PortPulse.iconset" -o "$app/Contents/Resources/PortPulse.icns"
    fi
fi
blood build --opt=z --lto=full -o "$app/Contents/MacOS/PortPulse"
strip -x "$app/Contents/MacOS/PortPulse"
identity="${SIGN_IDENTITY:--}"
flags=()
if [[ "$identity" != "-" ]]; then flags+=(--options runtime --timestamp); fi
codesign --force --sign "$identity" ${flags[@]+"${flags[@]}"} "$app"
codesign --verify --deep --strict "$app"
if [[ -n "${NOTARY_PROFILE:-}" && "$identity" != "-" ]]; then
    ditto -c -k --keepParent "$app" "$temp/app.zip"
    xcrun notarytool submit "$temp/app.zip" --keychain-profile "$NOTARY_PROFILE" --wait
    xcrun stapler staple "$app"
fi
if [[ "${SKIP_DMG:-0}" != "1" ]]; then
    dmg="${DMG_PATH:-${app%.app}.dmg}"
    mkdir -p "$temp/dmg"
    cp -R "$app" "$temp/dmg/PortPulse.app"
    ln -s /Applications "$temp/dmg/Applications"
    hdiutil create -volname "PortPulse" -srcfolder "$temp/dmg" -fs HFS+ -layout NONE -format ULMO -ov "$dmg" >/dev/null
    if [[ "$identity" != "-" ]]; then
        codesign --force --sign "$identity" --timestamp "$dmg"
        if [[ -n "${NOTARY_PROFILE:-}" ]]; then
            xcrun notarytool submit "$dmg" --keychain-profile "$NOTARY_PROFILE" --wait
            xcrun stapler staple "$dmg"
        fi
    fi
fi
