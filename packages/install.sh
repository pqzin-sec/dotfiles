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

skip_cask() {
  printf '==> %s já disponível em %s\n' "$1" "$2"
  export HOMEBREW_BUNDLE_CASK_SKIP="${HOMEBREW_BUNDLE_CASK_SKIP:+$HOMEBREW_BUNDLE_CASK_SKIP }$1"
}

ANDROID_SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}}"
if [[ -x "$ANDROID_SDK/platform-tools/adb" && -x "$ANDROID_SDK/platform-tools/fastboot" ]]; then
  skip_cask android-platform-tools "$ANDROID_SDK/platform-tools"
fi

ITERM_APP="$HOME/Applications/iTerm.app"
if [[ -x "$ITERM_APP/Contents/MacOS/iTerm2" ]]; then
  skip_cask iterm2 "$ITERM_APP"
fi

for app_dir in /Applications "$HOME/Applications"; do
  VSCODE_APP="$app_dir/Visual Studio Code.app"
  if [[ -x "$VSCODE_APP/Contents/MacOS/Code" && -x "$VSCODE_APP/Contents/Resources/app/bin/code" ]]; then
    skip_cask visual-studio-code "$VSCODE_APP"
    break
  fi
done

DOCKER_CLI="/Applications/Docker.app/Contents/Resources/bin/docker"
if docker_bin=$(type -P docker) && [[ "$docker_bin" -ef "$DOCKER_CLI" ]]; then
  installed_formulae=$("$BREW_BIN" list --formula)
  if [[ $'\n'"$installed_formulae"$'\n' != *$'\ndocker\n'* ]]; then
    printf '==> Docker CLI já disponível em %s\n' "$DOCKER_CLI"
    export HOMEBREW_BUNDLE_BREW_SKIP="${HOMEBREW_BUNDLE_BREW_SKIP:+$HOMEBREW_BUNDLE_BREW_SKIP }docker"
  fi
fi

"$BREW_BIN" bundle --upgrade --file="$PACKAGES_DIR/Brewfile"

echo "==> Pacotes configurados"
