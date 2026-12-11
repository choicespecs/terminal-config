#!/usr/bin/env bash
set -euo pipefail

if [[ $(uname -s) != Darwin ]]; then
  printf 'This installer is for macOS.\n' >&2
  exit 1
fi

repo_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
zshrc="${ZDOTDIR:-$HOME}/.zshrc"
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/terminal-config"
marker='# terminal-config Starship prompt'
input_marker='# terminal-config command input styling'

if ! command -v brew >/dev/null; then
  for brew_dir in /opt/homebrew/bin /usr/local/bin; do
    if [[ -x "$brew_dir/brew" ]]; then
      export PATH="$brew_dir:$PATH"
      break
    fi
  done
fi
if ! command -v starship >/dev/null; then
  if ! command -v brew >/dev/null; then
    printf 'Install Homebrew from https://brew.sh/ and rerun this script.\n' >&2
    exit 1
  fi
  brew install starship
fi

mkdir -p "$config_dir" "$(dirname "$zshrc")"
install -m 644 "$repo_dir/starship.toml" "$config_dir/starship.toml"

if [[ -f "$zshrc" ]] && { ! grep -Fxq "$marker" "$zshrc" || ! grep -Fxq "$input_marker" "$zshrc"; }; then
  backup=$(mktemp "${zshrc}.backup.XXXXXX")
  cp -p "$zshrc" "$backup"
  printf 'Backed up shell settings to %s\n' "$backup"
fi

if [[ ! -f "$zshrc" ]] || ! grep -Fxq "$marker" "$zshrc"; then
  cat >> "$zshrc" <<'ZSH'

# terminal-config Starship prompt
if [[ -o interactive && ${TERM:-dumb} != dumb ]]; then
  if ! command -v starship >/dev/null; then
    for terminal_brew_bin in /opt/homebrew/bin /usr/local/bin; do
      if [[ -x "$terminal_brew_bin/starship" ]]; then
        export PATH="$terminal_brew_bin:$PATH"
        break
      fi
    done
    unset terminal_brew_bin
  fi
  if command -v starship >/dev/null; then
    export STARSHIP_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/terminal-config/starship.toml"
    eval "$(starship init zsh)"
  fi
fi
ZSH
fi

if ! grep -Fxq "$input_marker" "$zshrc"; then
  cat >> "$zshrc" <<'ZSH'

# terminal-config command input styling
if [[ -o interactive && ${TERM:-dumb} != dumb && -n ${STARSHIP_CONFIG:-} ]]; then
  zle_highlight=( "${(@)zle_highlight:#default:*}" 'default:bold,fg=cyan' )
fi
ZSH
fi

printf 'Open a new zsh tab to load the prompt.\n'
printf 'Import the Terminal profile with: open "%s"\n' "$repo_dir/Catppuccin-Mocha.terminal"
