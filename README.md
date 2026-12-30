# Пульт

Одна клавиша, и перед тобой всё нужное: часы, погода, музыка, рабочие столы, программы и лимиты Клода с Кодексом. Для [Omarchy](https://omarchy.org).

![Пульт: часы, музыка, рабочие столы, программы и лимиты](assets/pult.webp)

## Установка

```sh
git clone https://github.com/niteover/omarchy-pult
cd omarchy-pult
./install.sh
```

Затем добавь клавишу в `~/.config/hypr/bindings.lua`, например Super + Shift + P:

```lua
o.rebind("SUPER + SHIFT + P", "Пульт", "omarchy-shell pult toggle")
```

Установщик включает три плагина, перезапускает оболочку и меняет её шрифт на «Pult». Вместе с пультом на верхней панели появятся:

- **Столы**: вместо номеров стоят логотипы открытых программ
- **Лимиты**: сколько израсходовано у Клода и Кодекса и когда сброс

<img src="assets/limits.webp" width="480" alt="Окошко лимитов">

## Управление

| Клавиша | Что делает |
|---|---|
| Стрелки, Tab | перейти к другой плашке |
| Enter | открыть |
| Esc | закрыть |

Мышь тоже работает.

## Свои программы

Список лежит в `~/.config/pult/apps.json`, до 12 штук. Без этого файла показывается набор с картинки.

```json
[
  { "n": "foot", "c": "#f1ece0", "r": ["omarchy-launch-terminal"] },
  { "n": "telegram", "c": "#5cc4e8", "r": ["gtk-launch", "org.telegram.desktop"] }
]
```

`n` имя значка из папки `icons/marks`, `c` цвет плашки, `r` команда.

## Кто из агентов ждёт ответа

Пульт показывает чаты Claude Code: какие работают, а какие ждут тебя. Для этого Клод должен сообщать о себе. Добавь в `~/.claude/settings.json`:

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

За Кодексом пульт следит сам.

## Удаление

```sh
./uninstall.sh
```

Свой список программ в `~/.config/pult` остаётся. Хуки из `~/.claude/settings.json` и клавишу из `bindings.lua` убери сам.

## Подходит к нему

- [Тема «Пульт»](https://github.com/niteover/omarchy-pult-theme): те же цвета во всей системе
- [Бровь](https://github.com/niteover/omarchy-brow): живой вырез камеры на MacBook
- [Омари](https://github.com/niteover/omarchy-omari): голосовая помощница

[English](README.en.md)

## Лицензии

Код: MIT. Шрифты: SIL OFL 1.1, «Pult» сделан из [M PLUS 1p](https://fonts.google.com/specimen/M+PLUS+1p), рядом лежит [Dela Gothic One](https://fonts.google.com/specimen/Dela+Gothic+One). Логотипы программ принадлежат их владельцам.

Портрет Мари нарисован нейросетью (ChatGPT).
