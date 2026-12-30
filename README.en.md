# Pult

One key opens a control deck for [Omarchy](https://omarchy.org): clock, weather, music, workspaces, apps, and your Claude and Codex limits. The interface is in Russian.

![The deck](assets/pult.webp)

```sh
git clone https://github.com/niteover/omarchy-pult
cd omarchy-pult
./install.sh
```

Then bind a key in `~/.config/hypr/bindings.lua`:

```lua
o.rebind("SUPER + SHIFT + P", "Pult", "omarchy-shell pult toggle")
```

The installer enables three plugins (the deck, workspaces shown as app logos, and a limits widget), restarts the shell and changes its font to Pult. `./uninstall.sh` removes them.

Put your own apps in `~/.config/pult/apps.json`, up to 12: `n` is an icon name from `icons/marks`, `c` a color, `r` the command. To see which Claude Code chats are waiting for you, add the hooks shown in the [Russian README](README.md).

Code: MIT. Fonts: SIL OFL 1.1 (Pult is based on M PLUS 1p; Dela Gothic One). App logos belong to their owners.

Mari's portrait was generated with ChatGPT.

[Русский](README.md)
