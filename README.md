# Omapult

[Русский](README.ru.md)

One key opens a panel with the time, weather, music and your Claude and Codex limits, and launches your apps. For [Omarchy](https://omarchy.org).

<img src="assets/en/pult.webp" width="760" alt="Omapult: workspaces, clock, music, limits and apps">

## What's on it

- **Numbers on the left** are workspaces: press one to go there.
- **On the portrait** are your Claude and Codex chats. An orange one is waiting for you, press it to jump straight in.
- **Clock**, and the weather if you turn it on, with music below: a click pauses it.
- **Limits**: how much of the 5-hour and weekly limits you've used.
- **Twelve apps at the bottom**, which you can replace with your own.
- **Battery** along the top.

Move with the arrows and Tab, open with Enter, close with Esc. The mouse works too.

## On the top bar

A small button with your Claude and Codex limits. Click it to see how much is left and when it resets.

<img src="assets/en/limits.webp" width="480" alt="The Claude and Codex limits popup">

## Install

```sh
omarchy plugin add https://github.com/niteover/omapult.git --enable
```

It needs Omarchy 4 (tested on 4.6), `jq` and `python3`. Fonts and icons are inside the plugin, your system font stays as it is.

Check that it worked: `omarchy-shell omapult toggle`.

Add the key yourself in `~/.config/hypr/bindings.lua`:

```lua
o.rebind("SUPER + SHIFT + P", "Omapult", "omarchy-shell omapult toggle")
```

The language follows Omarchy: English, Russian, German, Spanish, French, Portuguese, Chinese and Japanese. Any other language gets English.

## Your own apps

The list is `~/.config/omapult/apps.json`, up to 12. Without that file you get the set in the picture.

```json
[
  { "n": "foot", "c": "#f1ece0", "r": ["omarchy-launch-terminal"] },
  { "n": "telegram", "c": "#5cc4e8", "r": ["gtk-launch", "org.telegram.desktop"] }
]
```

`n` is an icon name from `icons/marks`, `c` the tile color, `r` the command.

## Seeing your Claude chats

Claude has to report whether it's working or waiting. That takes a `hooks` section in `~/.claude/settings.json`. If the file already has settings, don't replace them, add this section next to the rest. The easiest way is to ask Claude: "add these hooks to my settings and leave everything else alone".

<details>
<summary>Show the hooks</summary>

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

Codex chats open on this computer show up without setup.

## Update and remove

```sh
omarchy plugin update niteover.omapult
omarchy plugin remove niteover.omapult
```

Your app list and settings in `~/.config/omapult` stay. Remove the hooks from `~/.claude/settings.json` and the key from `bindings.lua` yourself.

## If something is wrong

- **The panel doesn't open.** Run `omarchy restart shell`, then try `omarchy-shell omapult toggle`.
- **Limits are empty.** Omarchy itself collects them. Sign in to Claude Code or Codex and open the agents panel in Omarchy.
- **A Claude chat is missing or never seems to wait.** The hooks aren't connected, see above. They only work in chats opened after the change.
- **Anything else.** Open an [issue](https://github.com/niteover/omapult/issues) with your Omarchy version and a screenshot.

## What leaves your computer

The weather is off until you press **Show weather** on the clock and agree. After that your coordinates go to Open-Meteo. They come from Omarchy's weather settings, or, if those are empty, `geo.omarchy.org` works out a rough location from your IP address. To change your mind: `omarchy-shell omapult weather off` (or `on`). The answer is kept in `~/.config/omapult/settings.json`.

To see whether you're online it connects to `1.1.1.1` and, if that fails, `9.9.9.9`; with the weather on, then also `api.open-meteo.com`. Chats and limits are read on your computer and go nowhere.

## Goes well with

- [Omadesks](https://github.com/niteover/omadesks): workspaces shown as app logos
- [Omapult theme](https://github.com/niteover/omarchy-omapult-theme): the same colors across the system
- [Omabrow](https://github.com/niteover/omabrow): a live camera notch for MacBooks
- [Omamari](https://github.com/niteover/omamari): an assistant you can talk to or text

## What it's made of

The code is original, MIT. The Pult font is made from [M PLUS 1p](https://fonts.google.com/specimen/M+PLUS+1p) and the large digits are [Dela Gothic One](https://fonts.google.com/specimen/Dela+Gothic+One), both SIL OFL 1.1. Weather comes from [Open-Meteo](https://open-meteo.com). App logos belong to their owners. Mari's portrait was generated with ChatGPT.
