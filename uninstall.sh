#!/bin/bash
# Removes Omapult and everything install.sh put in place.
set -uo pipefail
for id in niteover.pult niteover.spaces niteover.limits; do
  omarchy plugin disable "$id" >/dev/null 2>&1
  rm -rf ~/.config/omarchy/plugins/"$id"
done
rm -rf ~/.local/share/pult/{logos,marks,icons.json,marks.json} ~/.local/share/fonts/pult
rm -f ~/.config/fontconfig/conf.d/75-pult.conf ~/.local/bin/pult-status ~/.local/bin/pult-agent-hook
fc-cache -f
omarchy restart shell
echo "Removed. Your settings in ~/.config/pult are kept. Remove the pult-agent-hook lines from ~/.claude/settings.json and the key yourself."
