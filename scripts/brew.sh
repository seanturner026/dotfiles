#!/bin/bash
# Homebrew packages. Safe to rerun: installed ones are skipped. Each is
# installed on its own, so one that's gone (renamed, tap removed) is reported
# instead of stopping the rest.
set -uo pipefail
export NONINTERACTIVE=1 HOMEBREW_NO_ENV_HINTS=1 # no prompts

casks=(
  1password/tap/1password-cli
  dropbox
  font-jetbrains-mono-nerd-font
  font-roboto-mono-nerd-font
  ghostty
  libreoffice
  meetingbar
  obsidian
  orbstack
  postman
  rectangle
  spotify
  stats
  wezterm
  zed
)

formulae=(
  argocd
  aws-sam-cli
  awscli
  cilium-cli
  coreutils
  depot/tap/depot
  dive
  ffmpeg
  fzf
  gh
  git-lfs
  gnu-sed
  go
  hadolint
  helm
  herdr
  iam-policy-json-to-terraform
  iann0036/iamlive/iamlive
  jq
  k3d
  derailed/k9s/k9s
  kind
  kubectl
  argoproj/tap/kubectl-argo-rollouts
  kubectx
  kustomize
  mysql-client
  neovim
  openjdk
  pnpm
  postgresql
  prek
  ripgrep
  starship
  stow
  telnet
  terraform-docs
  tfenv
  tree
  tuicr
  hashicorp/tap/vault
  watch
  wget
  ykman
  yq
  zizmor
)

failed=()
for c in "${casks[@]}"; do brew install --cask "$c" || failed+=("$c"); done
for f in "${formulae[@]}"; do brew install "$f" || failed+=("$f"); done

# Apps pinned to the major version my licences cover; the casks are newer.
install_app() { # name url
  [[ -d "/Applications/$1" ]] && return
  local tmp
  tmp=$(mktemp -d)
  if curl -fsSL -o "$tmp/pkg" "$2" && case $2 in
    *.zip) ditto -x -k "$tmp/pkg" /Applications ;;
    *) tar -xzf "$tmp/pkg" -C /Applications ;;
  esac; then
    echo "installed $1"
  else
    failed+=("$1")
  fi
  rm -rf "$tmp"
}
install_app "Alfred 5.app" https://cachefly.alfredapp.com/Alfred_5.8.1_2349.tar.gz
install_app Dash.app https://kapeli.com/downloads/v7/Dash.zip

if ((${#failed[@]})); then
  echo "failed: ${failed[*]}" >&2
  exit 1
fi
