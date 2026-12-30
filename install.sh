#!/bin/bash
# Installs Omapult. Safe to run again. Remove with ./uninstall.sh
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
plugins=~/.config/omarchy/plugins; share=~/.local/share/pult; fonts=~/.local/share/fonts/pult
for need in omarchy jq python3; do command -v "$need" >/dev/null || { echo "Missing program: $need"; exit 1; }; done
mkdir -p "$plugins" "$share" "$fonts" ~/.local/bin ~/.config/fontconfig/conf.d
for dir in "$here"/plugins/*/; do
  id=$(basename "$dir"); rm -rf "${plugins:?}/$id"; cp -r "$dir" "$plugins/$id"
done
cp -r "$here"/icons/logos "$here"/icons/marks "$share/"
for name in icons marks; do sed "s#@SHARE@#$share#g" "$here/icons/$name.json" > "$share/$name.json"; done
cp "$here"/fonts/*.ttf "$fonts/"; cp "$here/fonts/75-pult.conf" ~/.config/fontconfig/conf.d/
fc-cache -f
install -m755 -t ~/.local/bin "$here/bin/pult-status" "$here/bin/pult-agent-hook"
[[ ${1:-} == --files ]] && { echo "Files are in place, plugins were not enabled."; exit; }
omarchy-shell shell rescanPlugins >/dev/null 2>&1 || true
omarchy plugin enable niteover.pult
omarchy bar put niteover.spaces --section left
omarchy bar put niteover.limits --section right
omarchy restart shell
echo "Done. Open the deck: omarchy-shell pult toggle"
