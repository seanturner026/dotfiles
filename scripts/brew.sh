#!/bin/bash
# Homebrew packages. Safe to rerun: installed ones are skipped. Each is
# installed on its own, so one that's gone (renamed, tap removed) is reported
# instead of stopping the rest.
set -uo pipefail
export NONINTERACTIVE=1 HOMEBREW_NO_ENV_HINTS=1 # no prompts

casks=(
  1password/tap/1password-cli
  font-jetbrains-mono-nerd-font
  font-roboto-mono-nerd-font
  libreoffice
  postman
  rectangle
  stats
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
  tflint
  tmux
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

if ((${#failed[@]})); then
  echo "failed: ${failed[*]}" >&2
  exit 1
fi
