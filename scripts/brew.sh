#!/bin/bash
# Homebrew packages. Safe to rerun: installed ones are skipped. Each is
# installed on its own, so one that's gone (renamed, tap removed) is reported
# instead of stopping the rest.
set -uo pipefail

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
  autojump
  aws-sam-cli
  awscli
  c-blosc
  cilium-cli
  circleci
  coreutils
  ctop
  depot/tap/depot
  dive
  ffmpeg
  flyctl
  fzf
  gcc
  gdal
  gh
  git-lfs
  gnu-sed
  go
  graphviz
  hadolint
  hdf5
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
  kubeshop/monokle/monokle-cli
  mysql
  mysql-client
  neovim
  netlify-cli
  nmap
  openjdk
  pgformatter
  php
  pipx
  pnpm
  postgresql
  pre-commit
  rbenv
  ripgrep
  starship
  stow
  tailwindcss
  telnet
  terraform-docs
  tfenv
  tflint
  tfmigrate
  tfsec
  tmux
  tree
  tuicr
  hashicorp/tap/vault
  watch
  wget
  wireshark
  ykman
  yq
  zizmor
  stefanprodan/tap/timoni
)

failed=()
for c in "${casks[@]}"; do brew install --cask "$c" || failed+=("$c"); done
for f in "${formulae[@]}"; do brew install "$f" || failed+=("$f"); done

if ((${#failed[@]})); then
  echo "failed: ${failed[*]}" >&2
  exit 1
fi
