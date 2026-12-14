#!/usr/bin/env bash
set -euo pipefail
DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
bash "$DOTFILES_DIR/packages/install.sh"
bash "$DOTFILES_DIR/tools/install.sh"
bash "$DOTFILES_DIR/zsh/update.sh"
bash "$DOTFILES_DIR/vscode/install.sh" --extensions-only
echo "==> Atualização concluída. Abra outro terminal para carregar as novas versões."
