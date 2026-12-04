#!/bin/bash
# macOS settings. Log out and back in for keyboard changes to apply.
set -euo pipefail

# Fast key repeat: https://apple.stackexchange.com/questions/10467
defaults write -g InitialKeyRepeat -int 10 # delay before repeating; UI minimum is 15 (225 ms)
defaults write -g KeyRepeat -int 2         # repeat interval; UI minimum is 2 (30 ms)
defaults write -g ApplePressAndHoldEnabled -bool false # holding a key repeats it instead of showing accents

echo "done: log out and back in for key repeat to apply"
