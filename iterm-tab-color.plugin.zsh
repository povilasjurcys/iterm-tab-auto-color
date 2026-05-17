# iterm-tab-color.plugin.zsh
#
# Colors the iTerm2 tab based on the project you're cd'd into.
# Source order of precedence:
#   1. .vscode/settings.json "peacock.color" (walks up from $PWD)
#   2. .iterm-config in $PWD with ITERM_TAB_COLOR / ITERM_TAB_NAME / ITERM_TAB_ICON
#   3. Reset to default; tab title = basename of $PWD
#
# No-op outside iTerm2 so it's safe to load everywhere.

# Only run inside iTerm2. Skip on Terminal.app, tmux/screen passthrough,
# plain ssh sessions, VS Code's integrated terminal, etc.
[[ "$TERM_PROGRAM" != "iTerm.app" ]] && return

set_iterm_tab_color() {
  local hex="${1#\#}"

  if [[ "$hex" =~ ^[0-9A-Fa-f]{3}$ ]]; then
    hex="${hex:0:1}${hex:0:1}${hex:1:1}${hex:1:1}${hex:2:1}${hex:2:1}"
  fi

  [[ "$hex" =~ ^[0-9A-Fa-f]{6}$ ]] || return 1

  local r=$((16#${hex:0:2}))
  local g=$((16#${hex:2:2}))
  local b=$((16#${hex:4:2}))

  echo -ne "\033]6;1;bg;red;brightness;${r}\007"
  echo -ne "\033]6;1;bg;green;brightness;${g}\007"
  echo -ne "\033]6;1;bg;blue;brightness;${b}\007"
}

reset_iterm_tab_color() {
  echo -ne "\033]6;1;bg;*;default\007"
}

_itc_find_vscode_settings_file() {
  local dir="$PWD"

  while [[ "$dir" != "/" ]]; do
    if [[ -f "$dir/.vscode/settings.json" ]]; then
      echo "$dir/.vscode/settings.json"
      return 0
    fi
    dir="${dir:h}"
  done

  return 1
}

_itc_extract_peacock_color() {
  local settings_file="$1"

  # Supports JSONC-style files by searching the raw text for peacock.color hex value (3 or 6 hex chars).
  sed -nE 's/.*"peacock\.color"[[:space:]]*:[[:space:]]*"(#?[0-9A-Fa-f]{3}([0-9A-Fa-f]{3})?)".*/\1/p' "$settings_file" | head -n 1
}

set_tab_color_from_project() {
  local settings_file
  local peacock_color
  local config_file=".iterm-config"

  settings_file="$(_itc_find_vscode_settings_file)"
  if [[ -n "$settings_file" ]]; then
    peacock_color="$(_itc_extract_peacock_color "$settings_file")"
    if [[ -n "$peacock_color" ]]; then
      set_iterm_tab_color "$peacock_color"
      echo -ne "\e]1;$(basename "${settings_file:h:h}")\a"
      return
    fi
  fi

  if [[ -f "$config_file" ]]; then
    source "$config_file"
    if [[ -n "$ITERM_TAB_NAME" ]]; then
      echo -ne "\e]1;${ITERM_TAB_ICON}${ITERM_TAB_NAME}\a"
    fi
    if [[ -n "$ITERM_TAB_COLOR" ]]; then
      set_iterm_tab_color "$ITERM_TAB_COLOR"
      return
    fi
  fi

  reset_iterm_tab_color
  echo -ne "\e]1;$(basename "$PWD")\a"
}

# Register as a chpwd hook (composes with other plugins instead of clobbering chpwd).
autoload -U add-zsh-hook
add-zsh-hook chpwd set_tab_color_from_project

# Apply once for the initial shell directory.
set_tab_color_from_project
