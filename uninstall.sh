#!/bin/bash
# Убрать «Пульт» и всё, что поставил install.sh.
set -uo pipefail
for id in niteover.pult niteover.spaces niteover.limits; do
  omarchy plugin disable "$id" >/dev/null 2>&1
  rm -rf ~/.config/omarchy/plugins/"$id"
done
rm -rf ~/.local/share/pult/{logos,marks,icons.json,marks.json} ~/.local/share/fonts/pult
rm -f ~/.config/fontconfig/conf.d/75-pult.conf ~/.local/bin/pult-status ~/.local/bin/pult-agent-hook
fc-cache -f
omarchy restart shell
echo "Убрано. Свои настройки в ~/.config/pult не трогала. Хуки pult-agent-hook в ~/.claude/settings.json и клавишу убери сам."
