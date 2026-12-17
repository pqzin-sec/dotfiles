#!/usr/bin/env bash

set -euo pipefail

PACKAGES_DIR="$(cd "$(dirname "$0")" && pwd)"

export PATH="$PATH:/usr/bin:/bin:/usr/sbin:/sbin"
if ! xcode-select -p >/dev/null 2>&1; then
  xcode-select --install || true
  echo "Conclua a instalação das Command Line Tools e execute o instalador novamente." >&2
  exit 1
fi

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
  if ! installer=$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh) ||
     ! /bin/bash -c "$installer" || ! BREW_BIN=$(find_brew); then
    echo "Instale o Homebrew com uma conta administradora e repita a instalação." >&2
    exit 1
  fi
fi

echo "==> Instalando pacotes"

brewfile="$PACKAGES_DIR/Brewfile"
upgrade=--upgrade
if [[ ${1:-} == --zsh ]]; then
  brewfile="$PACKAGES_DIR/Brewfile.zsh"
  upgrade=--no-upgrade
fi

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

# O próprio Bundle resolve aliases (por exemplo, python → python@3.x)
# e respeita os pacotes ignorados por já estarem disponíveis fora do Homebrew.
check_missing() {
  local report line name
  local pattern='(Formula|Cask) ([a-zA-Z0-9@+._/-]+) needs to be installed'
  local -a missing=()
  if report=$(HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_COLOR=1 \
      "$BREW_BIN" bundle check --no-upgrade --verbose --file="$brewfile" 2>&1); then
    return 0
  fi

  while IFS= read -r line; do
    if [[ "$line" =~ $pattern ]]; then
      name=${BASH_REMATCH[2]}
      if [[ ${BASH_REMATCH[1]} == Cask && "$name" != */* ]]; then
        name="homebrew/cask/$name"
      fi
      missing+=("$name")
    fi
  done <<< "$report"

  if (( ${#missing[@]} == 0 )); then
    printf 'Não foi possível identificar os pacotes pendentes.\n%s\n' "$report" >&2
    return 1
  fi

  {
    echo "Após instalar, rode novamente o instalador na conta original."
    echo "Na conta com permissão no Homebrew, execute"
    printf 'brew install'
    printf ' %q' "${missing[@]}"
    printf '\n'
  } >&2
  return 1
}

prefix=$("$BREW_BIN" --prefix)
if [[ -d "$prefix" && ! -w "$prefix" ]]; then
  echo "Sem permissão de escrita em $prefix. Verificando dependências." >&2
  check_missing
  echo "==> Pacotes já disponíveis. Atualizações ignoradas."
  exit 0
fi

failed=0
if [[ ${1:-} != --zsh ]]; then
  "$BREW_BIN" update || failed=1
fi
"$BREW_BIN" bundle "$upgrade" --file="$brewfile" || failed=1
if (( failed )); then
  check_missing
  echo "Todos os pacotes estão presentes, mas o Homebrew informou um erro. Confira a saída acima." >&2
  exit 1
fi

echo "==> Pacotes configurados"
