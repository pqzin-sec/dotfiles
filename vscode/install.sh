#!/usr/bin/env bash

set -euo pipefail

VSCODE_DIR="$(cd "$(dirname "$0")" && pwd)"
VSCODE_CONFIG_DIR="$HOME/Library/Application Support/Code/User"
source "$VSCODE_DIR/../link-config.sh"

echo "==> Configurando VS Code"

# Localiza o comando do VS Code
if command -v code >/dev/null 2>&1; then
  CODE_BIN="$(command -v code)"
elif [[ -x "/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code" ]]; then
  CODE_BIN="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
else
  echo "Erro: VS Code não encontrado." >&2
  exit 1
fi

installed_extensions=$("$CODE_BIN" --list-extensions)
if [[ "${1:-}" != --extensions-only ]]; then
  link_config "$VSCODE_DIR/settings.json" "$VSCODE_CONFIG_DIR/settings.json"
fi

echo "==> Instalando extensões"

while IFS= read -r extension || [[ -n "$extension" ]]; do
  [[ -z "$extension" ]] && continue
  [[ "$extension" == \#* ]] && continue

  if grep -Fixq -- "$extension" <<< "$installed_extensions"; then
    echo "==> $extension já está instalada"
  else
    echo "==> Instalando $extension"
    "$CODE_BIN" --install-extension "$extension"
  fi
done < "$VSCODE_DIR/extensions.txt"

"$CODE_BIN" --update-extensions

echo "==> VS Code configurado"
