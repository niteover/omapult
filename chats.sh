#!/bin/bash
# Сколько чатов открыто в терминалах и сколько ждут ответа.
# Строка на каждого: «claude 2 1 1» = открыто 2, ждёт 1, работает 1.
# Чат в кармане не считаем: карман открыт почти всегда.
# Но «работает» считаем и с карманом: от этого крутится логотип (30.12).
# С ключом list: по строке на чат, «claude 1234 wait».
# Клод отмечается сам (pult-agent-hook), у Кодекса смотрим последнюю отметку в его журнале.
A=$HOME/.local/state/omapult/agents
ps -eo pid=,ppid=,tty=,comm=,args= | awk '
  {c[$1]=$4; p[$1]=$2; t[$1]=$3; if ($5 ~ /\/karman$/ || ($5 ~ /python[0-9.]*$/ && $6 ~ /\/karman$/)) k[$1]=1}
  function pocket(i, n) { for (n=0; i>1 && n<20; n++) { if (i in k) return 1; i=p[i] } return 0 }
  END{for(i in c) if((c[i]=="claude"||c[i]=="codex") && t[i]!="?" && c[p[i]]!=c[i]) print c[i], i, pocket(i)}' | {
  co=0 cw=0 cb=0 xo=0 xw=0 xb=0
  while read -r who pid pocket; do
    st=open
    if [[ $who == claude ]]; then
      said=$(grep -hsE "\"pid\": $pid," "$A"/*.json)
      if [[ $said == *'"state": "wait"'* ]]; then st=wait
      elif [[ $said == *'"state": "work"'* ]]; then cb=$((cb+1)); fi
      ((pocket)) && continue
      co=$((co+1)); [[ $st == wait ]] && cw=$((cw+1))
    else
      f=$(find "/proc/$pid/fd" -lname '*rollout-*.jsonl' -printf '%l\n' 2>/dev/null | head -1)
      last=$([[ -n $f ]] && tail -c 400000 "$f" | grep -aoE '"type":"(task_started|task_complete|turn_aborted)"' | tail -1)
      case $last in *complete*|*aborted*) st=wait ;; *started*) xb=$((xb+1)) ;; esac
      ((pocket)) && continue
      xo=$((xo+1)); [[ $st == wait ]] && xw=$((xw+1))
    fi
    [[ $1 == list ]] && echo "$who $pid $st"
  done
  [[ $1 == list ]] || { echo "claude $co $cw $cb"; echo "codex $xo $xw $xb"; }
}
