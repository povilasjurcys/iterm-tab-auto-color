# iterm-tab-color

A tiny zsh plugin that colors your iTerm2 tab based on the project directory you're in.
It picks a color from one of two sources:

1. **VS Code Peacock** — if a `.vscode/settings.json` somewhere up the tree has a
   `"peacock.color"` entry, that color is used and the tab title is set to the
   project folder name.
2. **`.iterm-config`** — a per-project shell file in the current directory that
   can set `ITERM_TAB_COLOR`, `ITERM_TAB_NAME`, and `ITERM_TAB_ICON`.

If neither matches, the tab color resets and the title falls back to the basename
of `$PWD`.

Outside iTerm2 (Terminal.app, plain ssh, VS Code's integrated terminal, …) the
plugin is a no-op, so it's safe to load everywhere.

## Install

Clone the repo somewhere stable, then load it with whichever plugin manager you
use — or just `source` it directly.

### Plain zsh (no plugin manager)

```sh
git clone https://github.com/povilasjurcys/iterm-tab-auto-color.git ~/.zsh/iterm-tab-color
```

Add to `~/.zshrc`:

```sh
source ~/.zsh/iterm-tab-color/iterm-tab-color.plugin.zsh
```

### Oh My Zsh

```sh
git clone https://github.com/povilasjurcys/iterm-tab-auto-color.git \
  ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/iterm-tab-color
```

Then add it to `plugins=(...)` in `~/.zshrc`:

```sh
plugins=(... iterm-tab-color)
```

### zinit

```sh
zinit load povilasjurcys/iterm-tab-auto-color
```

### antidote

Add to your bundle file:

```
povilasjurcys/iterm-tab-auto-color
```

### sheldon

```toml
[plugins.iterm-tab-color]
github = "povilasjurcys/iterm-tab-auto-color"
```

Open a new iTerm2 tab and `cd` into a directory — the tab color should update.

## Usage

### Option 1 — VS Code Peacock

If you already use the [Peacock](https://marketplace.visualstudio.com/items?itemName=johnpapa.vscode-peacock)
VS Code extension, no extra setup is needed. The plugin walks up from `$PWD`
looking for a `.vscode/settings.json` and reads its `peacock.color`. Both
`#rgb` and `#rrggbb` hex are supported, with or without the leading `#`.

Example `.vscode/settings.json`:

```jsonc
{
  "peacock.color": "#42b883"
}
```

### Option 2 — `.iterm-config`

Drop a `.iterm-config` file at the root of any project:

```sh
# .iterm-config
ITERM_TAB_COLOR="#ff8c42"
ITERM_TAB_NAME="api"
ITERM_TAB_ICON="🚀 "    # optional, prepended to the tab name
```

This file is sourced as zsh, so keep it to simple variable assignments.

### Manual use

You can also call the functions directly from your shell or other scripts:

```sh
set_iterm_tab_color "#42b883"
reset_iterm_tab_color
set_tab_color_from_project   # re-runs the project lookup
```

## How it works

- The plugin registers a `chpwd` hook via `add-zsh-hook`, so it composes
  cleanly with other plugins (asdf, nvm, direnv, …) that also react to
  directory changes.
- Colors are sent to iTerm2 via its proprietary
  [OSC 6 sequences](https://iterm2.com/documentation-escape-codes.html)
  (`ESC ] 6 ; 1 ; bg ; <color> ; brightness ; <0-255> BEL`).
- The tab title is set with the standard OSC 1 sequence
  (`ESC ] 1 ; <title> BEL`).

## Uninstall

Remove the plugin from your plugin manager / `~/.zshrc` and delete the cloned
directory. Open a new iTerm2 tab to drop the customized colors.

## Code of Conduct

This project follows the [Contributor Covenant](CODE_OF_CONDUCT.md). Be kind,
be respectful, and assume good faith.

## License

[MIT](LICENSE.txt) © Povilas Jurcys.
