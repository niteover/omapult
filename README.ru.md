# Omapult

[English](README.md)

Пульт для [Omarchy](https://omarchy.org). Одна клавиша открывает панель, где сразу видно время, погоду, музыку и лимиты Клода с Кодексом, и откуда запускаются твои программы.

<img src="assets/ru/pult.webp" width="760" alt="Пульт: рабочие столы, часы, музыка, лимиты и программы">

## Что на нём есть

- **Слева номера** рабочих столов: нажал и перешёл.
- **На портрете** твои чаты Клода и Кодекса. Оранжевый ждёт ответа, нажми и попадёшь прямо в него.
- **Часы** и погода, если её включить, рядом музыка: щелчок ставит на паузу.
- **Лимиты**: сколько израсходовано за 5 часов и за неделю.
- **Внизу двенадцать программ**, набор можно заменить своим.
- **Сверху** заряд батареи.

Ходить можно стрелками и Tab, открывать Enter, закрывать Esc. Мышь тоже работает.

## На верхней панели

Маленькая кнопка с лимитами Клода и Кодекса. По щелчку видно, сколько осталось и когда счётчик обнулится.

<img src="assets/ru/limits.webp" width="480" alt="Окошко лимитов Клода и Кодекса">

## Установка

```sh
omarchy plugin add https://github.com/niteover/omapult.git --enable
```

Нужна Omarchy 4 (проверялся на 4.6), `jq` и `python3`. Шрифты и значки лежат внутри плагина, системный шрифт не меняется.

Проверь, что всё встало: `omarchy-shell omapult toggle`.

Клавишу добавь сам в `~/.config/hypr/bindings.lua`:

```lua
o.rebind("SUPER + SHIFT + P", "Omapult", "omarchy-shell omapult toggle")
```

Язык берётся из Omarchy: русский, английский, немецкий, испанский, французский, португальский, китайский и японский. Для остальных английский.

## Свои программы

Список лежит в `~/.config/omapult/apps.json`, до 12 штук. Без этого файла показывается набор с картинки.

```json
[
  { "n": "foot", "c": "#f1ece0", "r": ["omarchy-launch-terminal"] },
  { "n": "telegram", "c": "#5cc4e8", "r": ["gtk-launch", "org.telegram.desktop"] }
]
```

`n` имя значка из папки `icons/marks`, `c` цвет плашки, `r` команда.

## Чтобы видеть чаты Клода

Клод должен сообщать, работает он или ждёт. Для этого в `~/.claude/settings.json` нужен раздел `hooks`. Если в файле уже что-то есть, не заменяй его целиком, а допиши этот раздел рядом с остальными. Проще всего попросить самого Клода: «добавь эти хуки в мои настройки, остальное не трогай».

<details>
<summary>Показать хуки</summary>

```json
{
  "hooks": {
    "UserPromptSubmit": [{ "hooks": [{ "type": "command", "command": "~/.config/omarchy/plugins/niteover.omapult/bin/agent-hook work" }] }],
    "PreToolUse": [{ "hooks": [{ "type": "command", "command": "~/.config/omarchy/plugins/niteover.omapult/bin/agent-hook work" }] }],
    "Notification": [{ "hooks": [{ "type": "command", "command": "~/.config/omarchy/plugins/niteover.omapult/bin/agent-hook wait" }] }],
    "Stop": [{ "hooks": [{ "type": "command", "command": "~/.config/omarchy/plugins/niteover.omapult/bin/agent-hook wait" }] }],
    "SessionEnd": [{ "hooks": [{ "type": "command", "command": "~/.config/omarchy/plugins/niteover.omapult/bin/agent-hook end" }] }]
  }
}
```

</details>

За чатами Кодекса, открытыми на этом компьютере, пульт следит сам.

## Обновление и удаление

```sh
omarchy plugin update niteover.omapult
omarchy plugin remove niteover.omapult
```

Список программ и настройки в `~/.config/omapult` останутся. Хуки из `~/.claude/settings.json` и клавишу из `bindings.lua` убери сам.

## Если что-то не так

- **Пульт не открывается.** Выполни `omarchy restart shell` и попробуй `omarchy-shell omapult toggle`.
- **Лимиты пустые.** Их собирает сама Omarchy. Войди в Claude Code или Codex и открой в Omarchy панель агентов.
- **Чата Клода нет или он всегда спокоен.** Не подключены хуки, см. выше. Новые хуки видят чаты, открытые после правки.
- **Другое.** Напиши в [Issues](https://github.com/niteover/omapult/issues), приложи версию Omarchy и снимок.

## Что уходит в интернет

Погода выключена, пока ты не нажмёшь на часах **«Показать погоду»** и не согласишься. После этого координаты отправляются в Open-Meteo. Они берутся из настроек погоды Omarchy, а если там пусто, приблизительное место по IP-адресу определяет `geo.omarchy.org`. Передумать можно командой `omarchy-shell omapult weather off` (или `on`). Ответ лежит в `~/.config/omapult/settings.json`.

Чтобы понять, есть ли интернет, пульт подключается к `1.1.1.1`, а если не вышло, к `9.9.9.9`; при включённой погоде ещё и к `api.open-meteo.com`. Чаты и лимиты читаются на компьютере и никуда не уходят.

## Подходит к нему

- [Omadesks](https://github.com/niteover/omadesks): рабочие столы логотипами программ
- [Тема Omapult](https://github.com/niteover/omarchy-omapult-theme): те же цвета во всей системе
- [Omabrow](https://github.com/niteover/omabrow): живой вырез камеры на MacBook
- [Omamari](https://github.com/niteover/omamari): помощница, с которой можно говорить и переписываться

## Из чего сделан

Код свой, MIT. Шрифт «Pult» сделан из [M PLUS 1p](https://fonts.google.com/specimen/M+PLUS+1p), крупные цифры набраны [Dela Gothic One](https://fonts.google.com/specimen/Dela+Gothic+One), оба SIL OFL 1.1. Погода с [Open-Meteo](https://open-meteo.com). Логотипы программ принадлежат их владельцам. Портрет Мари нарисован нейросетью (ChatGPT).
