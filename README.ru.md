# Omapult

[English](README.md)

Пульт для [Omarchy](https://omarchy.org). Одна клавиша открывает панель, где сразу видно время, погоду, музыку и лимиты Клода с Кодексом, и откуда запускаются твои программы.

<img src="assets/ru/pult.webp" width="760" alt="Пульт: рабочие столы, часы, музыка, лимиты и программы">

## Что на нём есть

- **Слева номера** рабочих столов: нажал и перешёл.
- **На портрете** твои чаты Клода и Кодекса. Оранжевый ждёт ответа, нажми и попадёшь прямо в него.
- **Часы и погода**, рядом музыка: щелчок ставит на паузу.
- **Лимиты**: сколько израсходовано за 5 часов и за неделю.
- **Внизу двенадцать программ**, набор можно заменить своим.
- **Сверху** заряд батареи.

Ходить можно стрелками и Tab, открывать Enter, закрывать Esc. Мышь тоже работает.

## Что появится на верхней панели

### Столы

Вместо номеров стоят логотипы открытых программ, так что видно, где что лежит. Оранжевая черта под тем столом, где ты сейчас, красная под тем, где тебя зовут.

<img src="assets/ru/spaces.webp" width="480" alt="Рабочие столы с логотипами программ">

### Лимиты

По щелчку показывают, сколько осталось и когда счётчик обнулится.

<img src="assets/ru/limits.webp" width="480" alt="Окошко лимитов Клода и Кодекса">

## Установка

```sh
git clone https://github.com/niteover/omapult
cd omapult
./install.sh
```

Нужна Omarchy 4 (проверялся на 4.6), `jq` и `python3`.

Установщик добавит пульт, столы и лимиты, поменяет шрифт оболочки на «Pult» и перезапустит её. Проверь, что всё встало: `omarchy-shell pult toggle`.

Клавишу добавь сам в `~/.config/hypr/bindings.lua`:

```lua
o.rebind("SUPER + SHIFT + P", "Omapult", "omarchy-shell pult toggle")
```

Язык берётся из Omarchy: русский, английский, немецкий, испанский, французский, португальский, китайский и японский. Для остальных английский.

## Свои программы

Список лежит в `~/.config/pult/apps.json`, до 12 штук. Без этого файла показывается набор с картинки.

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
    "UserPromptSubmit": [{ "hooks": [{ "type": "command", "command": "~/.local/bin/pult-agent-hook work" }] }],
    "PreToolUse": [{ "hooks": [{ "type": "command", "command": "~/.local/bin/pult-agent-hook work" }] }],
    "Notification": [{ "hooks": [{ "type": "command", "command": "~/.local/bin/pult-agent-hook wait" }] }],
    "Stop": [{ "hooks": [{ "type": "command", "command": "~/.local/bin/pult-agent-hook wait" }] }],
    "SessionEnd": [{ "hooks": [{ "type": "command", "command": "~/.local/bin/pult-agent-hook end" }] }]
  }
}
```

</details>

За чатами Кодекса, открытыми на этом компьютере, пульт следит сам.

## Обновление и удаление

В папке `omapult`:

```sh
git pull && ./install.sh
./uninstall.sh
```

После удаления вернётся прежний шрифт.

Список программ в `~/.config/pult` останется. Хуки из `~/.claude/settings.json` и клавишу из `bindings.lua` убери сам.

## Если что-то не так

- **Пульт не открывается.** Выполни `omarchy restart shell` и попробуй `omarchy-shell pult toggle`.
- **Лимиты пустые.** Их собирает сама Omarchy. Войди в Claude Code или Codex и открой в Omarchy панель агентов.
- **Чата Клода нет или он всегда спокоен.** Не подключены хуки, см. выше. Новые хуки видят чаты, открытые после правки.
- **Другое.** Напиши в [Issues](https://github.com/niteover/omapult/issues), приложи версию Omarchy и снимок.

## Что уходит в интернет

Координаты для погоды отправляются в Open-Meteo. Они берутся из настроек погоды Omarchy, а если там пусто, приблизительное место определяет `geo.omarchy.org`. Чаты и лимиты читаются на компьютере и никуда не уходят.

## Подходит к нему

- [Тема Omapult](https://github.com/niteover/omarchy-omapult-theme): те же цвета во всей системе
- [Omabrow](https://github.com/niteover/omabrow): живой вырез камеры на MacBook
- [Омари](https://github.com/niteover/omarchy-omari): помощница, с которой можно говорить и переписываться

## Из чего сделан

Код свой, MIT. Шрифт «Pult» сделан из [M PLUS 1p](https://fonts.google.com/specimen/M+PLUS+1p), крупные цифры набраны [Dela Gothic One](https://fonts.google.com/specimen/Dela+Gothic+One), оба SIL OFL 1.1. Погода с [Open-Meteo](https://open-meteo.com). Логотипы программ принадлежат их владельцам. Портрет Мари нарисован нейросетью (ChatGPT).
