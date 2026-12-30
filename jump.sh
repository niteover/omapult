#!/bin/bash
# jump.sh claude|codex: перейти в чат, который ждёт ответа; уже в нём — в следующий.
# Никто не ждёт — по кругу между открытыми. С ключом --dry только печатает адрес окна.
D=$(dirname "$(readlink -f "$0")")
clients=$(hyprctl clients -j)
declare -A win up
while read -r pid adr; do win[$pid]=$adr; done < <(jq -r '.[]|select(.pid>0)|"\(.pid) \(.address)"' <<<"$clients")
while read -r pid pp; do up[$pid]=$pp; done < <(ps -eo pid=,ppid=)
wait=() open=()
while read -r who pid st; do
  [[ $who == "$1" ]] || continue
  q=$pid; while [[ -n $q && $q -gt 1 && -z ${win[$q]} ]]; do q=${up[$q]}; done
  adr=${win[$q]}; [[ -n $adr ]] || continue
  open+=("$adr"); [[ $st == wait ]] && wait+=("$adr")
done < <(bash "$D/chats.sh" list | sort -k2n)
((${#wait[@]})) && list=("${wait[@]}") || list=("${open[@]}")
((${#list[@]})) || exit 0
now=$(hyprctl activewindow -j | jq -r '.address // ""')
to=${list[0]}
for i in "${!list[@]}"; do [[ ${list[i]} == "$now" ]] && to=${list[(i+1)%${#list[@]}]}; done
[[ $2 == --dry ]] && { echo "$to"; exit; }
hyprctl dispatch "hl.dsp.focus({ window = \"address:$to\" })" >/dev/null
