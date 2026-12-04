#!/bin/bash
# Links each package's files into place. Safe to rerun (-R restows). If a real
# file is already where a link should go (e.g. a ~/.zshrc an installer wrote),
# stow refuses: move that file aside and run this again.
set -uo pipefail
cd "$(dirname "$0")"

packages=(
  "bash:$HOME"
  "claude:$HOME"
  "git:$HOME"
  "pi:$HOME"
  "terraform:$HOME"
  "vim:$HOME"
  "zsh:$HOME"
  "starship:$HOME/.config"
  "ghostty:$HOME/.config/ghostty"
  "herdr:$HOME/.config/herdr"
  "nvim:$HOME/.config/nvim"
  "tmux:$HOME/.config/tmux"
  "tuicr:$HOME/.config/tuicr"
  "wezterm:$HOME/.config/wezterm"
  "vscode:$HOME/Library/Application Support/Code/User"
)

# Directories the packages link into, beyond their targets.
mkdir -p ~/.claude/skills ~/.terraform.d/plugin-cache ~/.pi/agent

failed=()
for p in "${packages[@]}"; do
  pkg=${p%%:*} target=${p#*:}
  mkdir -p "$target"
  stow -R -t "$target" "$pkg" || failed+=("$pkg")
done

if ((${#failed[@]})); then
  echo "not linked: ${failed[*]} (see the conflicts above)" >&2
  exit 1
fi
