#!/bin/bash
# macOS settings, matching my setup. Safe to rerun. Log out and back in for the
# keyboard and trackpad ones to apply.
set -euo pipefail

# Keyboard: fast repeat (https://apple.stackexchange.com/questions/10467)
defaults write -g InitialKeyRepeat -int 8 # 120 ms before repeating; UI minimum is 15 (225 ms), lower double-types
defaults write -g KeyRepeat -int 1        # 15 ms between repeats; UI minimum is 2 (30 ms)
defaults write -g ApplePressAndHoldEnabled -bool false # holding a key repeats it instead of showing accents

# Pointer: fastest tracking the System Settings slider allows
defaults write -g com.apple.trackpad.scaling -float 3
defaults write -g com.apple.mouse.scaling -float 3

# Appearance
defaults write -g AppleInterfaceStyle -string Dark

# Finder: path and status bars, list view, search the current folder
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder FXPreferredViewStyle -string Nlsv
defaults write com.apple.finder FXDefaultSearchScope -string SCcf

# Dock: small, on the left, hidden, no recent apps
defaults write com.apple.dock tilesize -int 16
defaults write com.apple.dock orientation -string left
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock show-recents -bool false

killall Dock Finder 2>/dev/null || true
echo "done: log out and back in for keyboard and trackpad settings to apply"
