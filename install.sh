#!/usr/bin/env bash

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

bash "$DOTFILES_DIR/packages/install.sh"
bash "$DOTFILES_DIR/zsh/install.sh" --packages-installed
bash "$DOTFILES_DIR/tools/install.sh"
bash "$DOTFILES_DIR/iterm2/install.sh"
bash "$DOTFILES_DIR/vscode/install.sh"

touch "$HOME/.hushlogin"

echo "==> Dotfiles configurados"
