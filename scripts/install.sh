#!/bin/bash
# Tools installed by their own installers. Safe to rerun: each is skipped if present.
set -uo pipefail

[ -d ~/.oh-my-zsh ] || RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" # oh-my-zsh: ↑ searches history by what you've typed
command -v atlas >/dev/null || curl -sSf https://atlasgo.sh | sh # atlas
[ -d ~/.atuin ] || curl --proto '=https' --tlsv1.2 -LsSf https://setup.atuin.sh | sh # atuin
command -v rustup >/dev/null || curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y # rustup
command -v claude >/dev/null || curl -fsSL https://claude.ai/install.sh | bash # claude code
command -v kubent >/dev/null || sh -c "$(curl -sSL https://git.io/install-kubent)" # kubent
