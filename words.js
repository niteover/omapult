.pragma library
.import qs.Commons as C

// Every word of the interface. The language is the one chosen in Omarchy; a missing one falls back to English.
// To add a language, add its code to each line, for example "it": "Oggi".
var words = {
  "dayHour": {"ru": "%1 д %2 ч", "en": "%1d %2h", "de": "%1 T. %2 Std.", "es": "%1 d %2 h", "fr": "%1 j %2 h", "pt-BR": "%1 d %2 h", "zh-CN": "%1天%2小时", "ja": "%1日%2時間"},
  "hourM": {"ru": "%1 ч %2 м", "en": "%1h %2m", "de": "%1 h %2 m", "es": "%1 h %2 m", "fr": "%1 h %2 m", "pt-BR": "%1 h %2 m", "zh-CN": "%1时%2分", "ja": "%1時間%2分"},
  "m": {"ru": "%1 м", "en": "%1m", "de": "%1 m", "es": "%1 m", "fr": "%1 m", "pt-BR": "%1 m", "zh-CN": "%1分", "ja": "%1分"},
  "used": {"ru": "Израсходовано", "en": "Used", "de": "Verbraucht", "es": "Usado", "fr": "Utilisé", "pt-BR": "Usado", "zh-CN": "已用", "ja": "使用済み"},
  "reset": {"ru": "До сброса", "en": "Resets in", "de": "Reset in", "es": "Reinicio en", "fr": "Reset dans", "pt-BR": "Renova em", "zh-CN": "重置倒计时", "ja": "リセットまで"},
  "hours5": {"ru": "5 часов", "en": "5 hours", "de": "5 Stunden", "es": "5 horas", "fr": "5 heures", "pt-BR": "5 horas", "zh-CN": "5 小时", "ja": "5時間"},
  "weekFull": {"ru": "Неделя", "en": "Week", "de": "Woche", "es": "Semana", "fr": "Semaine", "pt-BR": "Semana", "zh-CN": "一周", "ja": "1週間"},
  "h5": {"ru": "5 ч", "en": "5 h", "de": "5 h", "es": "5 h", "fr": "5 h", "pt-BR": "5 h", "zh-CN": "5时", "ja": "5h"},
  "d7": {"ru": "7 д", "en": "7 d", "de": "7 T.", "es": "7 d", "fr": "7 j", "pt-BR": "7 d", "zh-CN": "7天", "ja": "7日"},
  "silence": {"ru": "Тишина", "en": "Silence", "de": "Stille", "es": "Silencio", "fr": "Silence", "pt-BR": "Silêncio", "zh-CN": "静音", "ja": "静寂"},
  "noNet": {"ru": "Нет интернета", "en": "No internet", "de": "Kein Internet", "es": "Sin internet", "fr": "Pas d'internet", "pt-BR": "Sem internet", "zh-CN": "无网络", "ja": "オフライン"},
  "weatherShow": {"ru": "Показать погоду", "en": "Show weather", "de": "Wetter anzeigen", "es": "Mostrar el tiempo", "fr": "Afficher la météo", "pt-BR": "Mostrar o tempo", "zh-CN": "显示天气", "ja": "天気を表示"},
  "weatherAsk": {"ru": "Показывать погоду?", "en": "Show the weather?", "de": "Wetter anzeigen?", "es": "¿Mostrar el tiempo?", "fr": "Afficher la météo ?", "pt-BR": "Mostrar o tempo?", "zh-CN": "显示天气吗？", "ja": "天気を表示しますか？"},
  "weatherWhy": {"ru": "Твоё место уйдёт в Open-Meteo. Если оно не задано в Omarchy, его примерно определит по IP сайт geo.omarchy.org.", "en": "Your location goes to Open-Meteo. If none is set in Omarchy, geo.omarchy.org works out a rough one from your IP address.", "de": "Dein Standort geht an Open-Meteo. Ist in Omarchy keiner eingestellt, schätzt ihn geo.omarchy.org anhand deiner IP-Adresse.", "es": "Tu ubicación se envía a Open-Meteo. Si no hay ninguna en Omarchy, geo.omarchy.org la estima a partir de tu dirección IP.", "fr": "Ta position est envoyée à Open-Meteo. Si aucune n'est définie dans Omarchy, geo.omarchy.org l'estime à partir de ton adresse IP.", "pt-BR": "Sua localização vai para o Open-Meteo. Se não houver uma no Omarchy, geo.omarchy.org a estima pelo seu endereço IP.", "zh-CN": "你的位置会发送给 Open-Meteo。如果 Omarchy 中没有设置位置，geo.omarchy.org 会根据 IP 地址估算。", "ja": "位置情報は Open-Meteo に送信されます。Omarchy で未設定の場合は、geo.omarchy.org が IP アドレスからおおよその位置を推定します。"},
  "weatherYes": {"ru": "Да, показывать", "en": "Yes, show it", "de": "Ja, anzeigen", "es": "Sí, mostrar", "fr": "Oui, afficher", "pt-BR": "Sim, mostrar", "zh-CN": "是，显示", "ja": "はい、表示する"},
  "no": {"ru": "Нет", "en": "No", "de": "Nein", "es": "No", "fr": "Non", "pt-BR": "Não", "zh-CN": "否", "ja": "いいえ"}
}
var dates = {
  "ru": { full: "dddd, d MMMM", day: "d MMMM", title: "MMMM yyyy" },
  "en": { full: "dddd, MMMM d", day: "MMMM d", title: "MMMM yyyy" },
  "de": { full: "dddd, d. MMMM", day: "d. MMMM", title: "MMMM yyyy" },
  "es": { full: "dddd, d 'de' MMMM", day: "d 'de' MMMM", title: "MMMM yyyy" },
  "fr": { full: "dddd d MMMM", day: "d MMMM", title: "MMMM yyyy" },
  "pt-BR": { full: "dddd, d 'de' MMMM", day: "d 'de' MMMM", title: "MMMM yyyy" },
  "zh-CN": { full: "M月d日 dddd", day: "M月d日", title: "yyyy年M月" },
  "ja": { full: "M月d日 dddd", day: "M月d日", title: "yyyy年M月" }
}
function pick(all) {
  var l = String(C.I18n.language || "en"), b = l.split("-")[0]
  if (all[l]) return all[l]
  if (all[b]) return all[b]
  for (var k in all) if (k.split("-")[0] === b) return all[k]
  return all.en
}
function t(id) { return words[id] ? pick(words[id]) : id }
function f(id, a, b) { return t(id).split("%1").join(String(a)).split("%2").join(String(b)) }
function date(when, kind) {
  var here = Qt.locale(C.I18n.formatLocale), form = pick(dates)[kind]
  if (kind !== "title") return here.toString(when, form)
  // A month on its own: "Декабрь", while in a date it is "30 декабря".
  var text = form.indexOf("MMMM") < 0 ? here.toString(when, form) : here.standaloneMonthName(when.getMonth()) + " " + when.getFullYear()
  return text.charAt(0).toUpperCase() + text.slice(1)
}
function decimal(text) { return String(text).replace(".", C.I18n.decimal || ".") }
function weekday(n) { return Qt.locale(C.I18n.formatLocale).standaloneDayName(n, 1) }
