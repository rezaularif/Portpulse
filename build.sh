#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$HOME/.blood/bin:$PATH"
app="${1:-build/PortPulse.app}"
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
mkdir -p "$app/Contents/"{Resources,MacOS}
cp Info.plist "$app/Contents/"
cp Assets/*.png "$app/Contents/Resources/"
if [[ ! -f "$app/Contents/Resources/PortPulse.icns" || Icon.svg -nt "$app/Contents/Resources/PortPulse.icns" ]]; then
    mkdir "$temp/PortPulse.iconset"
    sips -s format png Icon.svg --out "$temp/icon.png" >/dev/null
    for n in 16 32 128 256 512; do
        for scale in 1 2; do
            suffix=""
            if [[ $scale == 2 ]]; then suffix="@2x"; fi
            sips -z "$((n*scale))" "$((n*scale))" "$temp/icon.png" --out "$temp/PortPulse.iconset/icon_${n}x${n}${suffix}.png" >/dev/null
        done
    done
    iconutil -c icns "$temp/PortPulse.iconset" -o "$app/Contents/Resources/PortPulse.icns"
fi
blood build --release -o "$app/Contents/MacOS/PortPulse"
identity="${SIGN_IDENTITY:--}"
flags=()
if [[ "$identity" != "-" ]]; then flags+=(--options runtime --timestamp); fi
codesign --force --sign "$identity" ${flags[@]+"${flags[@]}"} "$app"
codesign --verify --deep --strict "$app"
