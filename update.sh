#!/usr/bin/env bash
set -euo pipefail
DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
failed=0

run_step() {
  local label="$1"
  shift
  if ! bash "$@"; then
    printf '==> Falha na etapa %s.\n' "$label" >&2
    failed=1
  fi
}

run_step "Homebrew" "$DOTFILES_DIR/packages/install.sh"
run_step "Ferramentas" "$DOTFILES_DIR/tools/install.sh"
run_step "Zsh" "$DOTFILES_DIR/zsh/update.sh"
run_step "Extensões do VS Code" "$DOTFILES_DIR/vscode/install.sh" --extensions-only

if (( failed )); then
  echo "==> Atualização incompleta. Confira as etapas com falha acima." >&2
  exit 1
fi

echo "==> Atualização concluída. Abra outro terminal para carregar as novas versões."
