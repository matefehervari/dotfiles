#!/usr/bin/env bash
# Clone the Neovim config if this machine doesn't have one yet. Never pulls:
# ~/.config/nvim is a normal repo you edit, commit, pull and push yourself.
set -euo pipefail
if [[ ! -e $HOME/.config/nvim ]]; then
    git clone https://github.com/matefehervari/myNvim.git "$HOME/.config/nvim"
fi
