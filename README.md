# Omapult

[Русский](README.ru.md)

One key opens a panel with the time, weather, music and your Claude and Codex limits, and launches your apps. For [Omarchy](https://omarchy.org).

<img src="assets/en/pult.webp" width="760" alt="Omapult: workspaces, clock, music, limits and apps">

## What's on it

- **Numbers on the left** are workspaces: press one to go there.
- **On the portrait** are your Claude and Codex chats. An orange one is waiting for you, press it to jump straight in.
- **Clock and weather**, with music below: a click pauses it.
- **Limits**: how much of the 5-hour and weekly limits you've used.
- **Twelve apps at the bottom**, which you can replace with your own.
- **Battery** along the top.

Move with the arrows and Tab, open with Enter, close with Esc. The mouse works too.

## What it adds to the top bar

### Spaces

Workspaces show the logos of open apps instead of numbers, so you can see what is where. The orange mark is the workspace you're on, the red one is where something wants you.

<img src="assets/en/spaces.webp" width="480" alt="Workspaces shown as app logos">

### Limits

Click to see how much is left and when it resets.

<img src="assets/en/limits.webp" width="480" alt="The Claude and Codex limits popup">

## Install

```sh
git clone https://github.com/niteover/omapult
cd omapult
./install.sh
```

It needs Omarchy 4 (tested on 4.6), `jq` and `python3`.

The installer adds the panel, spaces and limits, changes the shell font to Pult and restarts the shell. Check that it worked: `omarchy-shell pult toggle`.

Add the key yourself in `~/.config/hypr/bindings.lua`:

```lua
o.rebind("SUPER + SHIFT + P", "Omapult", "omarchy-shell pult toggle")
```

The language follows Omarchy: English, Russian, German, Spanish, French, Portuguese, Chinese and Japanese. Any other language gets English.

## Your own apps

The list is `~/.config/pult/apps.json`, up to 12. Without that file you get the set in the picture.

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
    "UserPromptSubmit": [{ "hooks": [{ "type": "command", "command": "~/.local/bin/pult-agent-hook work" }] }],
    "PreToolUse": [{ "hooks": [{ "type": "command", "command": "~/.local/bin/pult-agent-hook work" }] }],
    "Notification": [{ "hooks": [{ "type": "command", "command": "~/.local/bin/pult-agent-hook wait" }] }],
    "Stop": [{ "hooks": [{ "type": "command", "command": "~/.local/bin/pult-agent-hook wait" }] }],
    "SessionEnd": [{ "hooks": [{ "type": "command", "command": "~/.local/bin/pult-agent-hook end" }] }]
  }
}
```

</details>

Codex chats open on this computer show up without setup.

## Update and remove

In the `omapult` folder:

```sh
git pull && ./install.sh
./uninstall.sh
```

Removing it brings back the previous font.

Your app list in `~/.config/pult` stays. Remove the hooks from `~/.claude/settings.json` and the key from `bindings.lua` yourself.

## If something is wrong

- **The panel doesn't open.** Run `omarchy restart shell`, then try `omarchy-shell pult toggle`.
- **Limits are empty.** Omarchy itself collects them. Sign in to Claude Code or Codex and open the agents panel in Omarchy.
- **A Claude chat is missing or never seems to wait.** The hooks aren't connected, see above. They only work in chats opened after the change.
- **Anything else.** Open an [issue](https://github.com/niteover/omapult/issues) with your Omarchy version and a screenshot.

## What leaves your computer

Coordinates for the weather go to Open-Meteo. They come from Omarchy's weather settings, or, if those are empty, `geo.omarchy.org` works out a rough location. Chats and limits are read on your computer and go nowhere.

## Goes well with

- [Omapult theme](https://github.com/niteover/omarchy-omapult-theme): the same colors across the system
- [Omabrow](https://github.com/niteover/omabrow): a live camera notch for MacBooks
- [Omari](https://github.com/niteover/omarchy-omari): an assistant you can talk to or text

## What it's made of

The code is original, MIT. The Pult font is made from [M PLUS 1p](https://fonts.google.com/specimen/M+PLUS+1p) and the large digits are [Dela Gothic One](https://fonts.google.com/specimen/Dela+Gothic+One), both SIL OFL 1.1. Weather comes from [Open-Meteo](https://open-meteo.com). App logos belong to their owners. Mari's portrait was generated with ChatGPT.
