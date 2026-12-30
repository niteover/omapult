#!/bin/bash
# Кто из агентов открыт и чем занят: JSON для пульта.
# Окна и программы даёт agents.sh, состояние Клода пишет pult-agent-hook, состояние Кодекса читаем из его журнала.
D=$(dirname "$(readlink -f "$0")")
clients=$(hyprctl clients -j)
tree=$(ps -eo pid=,ppid=,comm=)
bash "$D/agents.sh" | while read -r adr who; do
  # заголовок окна это название задачи: снимаем значок занятости спереди и папку сзади
  title=$(jq -r --arg a "0x$adr" '.[]|select(.address==$a)|.title' <<<"$clients" | sed -E 's/^[^[:alnum:]]+ //; s/ \| [^|]*$//')
  st=idle at=0
  if [[ $who == claude ]]; then
    rec=$(cat "$HOME"/.local/state/omapult/agents/*.json 2>/dev/null | jq -cs --arg w "0x$adr" '[.[]|select(.window==$w)]|sort_by(-.at)|.[0]//empty')
    [[ -n $rec ]] && { st=$(jq -r .state <<<"$rec"); at=$(jq -r .at <<<"$rec"); }
    [[ $st == idle && $title == "Claude Code" ]] && continue      # открыт, но задачи ещё не было
  else
    w=$(jq -r --arg a "0x$adr" '.[]|select(.address==$a)|.pid' <<<"$clients")
    for p in $(awk -v w="$w" '{pp[$1]=$2; if($3~/^codex/)c[$1]} END{for(p in c){q=p;for(d=0;q>1&&d<30;d++){if(q==w){print p;break};q=pp[q]}}}' <<<"$tree"); do
      f=$(find "/proc/$p/fd" -lname '*rollout-*.jsonl' -printf '%l\n' 2>/dev/null | head -1); [[ -n $f ]] || continue
      at=$(stat -c %Y "$f"); case $(tail -c 3000000 "$f" | grep -oE '"type":"(task_started|task_complete|turn_aborted)"' | tail -1) in *started*) st=work ;; *complete*|*aborted*) st=wait ;; esac; break
    done
  fi
  jq -cn --arg k "$who" --arg w "0x$adr" --arg n "$title" --arg s "$st" --argjson at "${at:-0}" '{kind:$k,window:$w,name:$n,state:$s,at:$at}'
done | jq -cs 'sort_by({wait:0,work:1}[.state]//2,-.at)'
