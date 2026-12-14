#!/usr/bin/env bash

set -euo pipefail

PACKAGES_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "==> Configurando Homebrew"

find_brew() {
  local brew_path
  if command -v brew; then
    return 0
  fi
  for brew_path in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [[ -x "$brew_path" ]]; then
      printf '%s\n' "$brew_path"
      return 0
    fi
  done
  return 1
}

if ! BREW_BIN=$(find_brew); then
  echo "==> Instalando Homebrew"

  installer=$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)
  /bin/bash -c "$installer"
  BREW_BIN=$(find_brew)
fi

echo "==> Instalando pacotes"

"$BREW_BIN" update
"$BREW_BIN" bundle --upgrade --file="$PACKAGES_DIR/Brewfile"

echo "==> Pacotes configurados"
