#!/bin/bash
# В каком окне терминала сидит Claude, а в каком Codex: строки «адрес claude|codex».
# Заголовку верить нельзя: Codex пишет туда название задачи. Берём ближайшего к окну агента
# (Claude может сам запускать codex внутри себя, это всё ещё окно Клода).
{ hyprctl clients -j | jq -r '.[]|select(.pid>0)|"W \(.address[2:]) \(.pid)"'; ps -eo pid=,ppid=,comm= | sed 's/^/P /'; } | awk '
$1=="W"{n++; addr[n]=$2; win[n]=$3; next}
{pp[$2]=$3; if($4=="claude")a[$2]="claude"; else if($4~/^codex/)a[$2]="codex"}
END{for(p in a){q=p;d=0;while(q>1&&d<30){for(i=1;i<=n;i++)if(win[i]==q&&(!(i in best)||d<best[i])){best[i]=d;who[i]=a[p]};q=pp[q];d++}}
for(i in who)print addr[i],who[i]}'
