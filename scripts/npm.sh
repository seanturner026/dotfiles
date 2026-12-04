#!/bin/bash
# Global JS tools. pnpm comes from brew.sh; `pnpm setup` gives it a global bin dir ($PNPM_HOME, in .zshrc).
set -uo pipefail

pnpm add -g prettier             # https://prettier.io
pnpm add -g @devcontainers/cli   # https://github.com/devcontainers/cli
pnpm add -g @mhlabs/evb-cli      # https://github.com/mhlabs/evb-cli
pnpm add -g yarn                 # https://classic.yarnpkg.com
