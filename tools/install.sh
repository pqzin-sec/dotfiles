#!/usr/bin/env bash

set -euo pipefail

TOOLS_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "==> Instalando ferramentas"

if ! PIPX_BIN=$(command -v pipx); then
  for candidate in /opt/homebrew/bin/pipx /usr/local/bin/pipx; do
    if [[ -x "$candidate" ]]; then
      PIPX_BIN="$candidate"
      break
    fi
  done
fi

if [[ -z "$PIPX_BIN" ]]; then
  echo "Erro: pipx não encontrado. Instale os pacotes primeiro." >&2
  exit 1
fi

installed_packages=$("$PIPX_BIN" list --short)
while IFS= read -r package || [[ -n "$package" ]]; do
  [[ -z "$package" || "$package" == \#* ]] && continue

  if [[ "$package" == frida-tools ]] && frida_bin=$(type -P frida); then
    pipx_venvs=$("$PIPX_BIN" environment --value PIPX_LOCAL_VENVS)
    if [[ ! "$frida_bin" -ef "$pipx_venvs/$package/bin/frida" ]]; then
      printf '==> Usando o Frida já disponível em %s\n' "$frida_bin"
      continue
    fi
  fi

  if [[ $'\n'"$installed_packages" == *$'\n'"$package "* ]]; then
    echo "==> Atualizando $package"
    "$PIPX_BIN" upgrade "$package"
  else
    echo "==> Instalando $package"
    "$PIPX_BIN" install "$package"
  fi
done < "$TOOLS_DIR/tools.txt"

install_blutter() {
  local tools_dir="${DOTFILES_TOOLS_DIR:-$HOME/Documents/Hacking/Tools}"
  local checkout="${BLUTTER_DIR:-${tools_dir%/}/Mobile/blutter}"
  local venv_dir="$HOME/.local/share/blutter/venv"
  local python_bin="${BLUTTER_PYTHON:-$venv_dir/bin/python}"
  local bootstrap_python candidate

  if [[ ! -r "$checkout/blutter.py" ]]; then
    mkdir -p "$(dirname "$checkout")"
    git clone https://github.com/worawit/blutter.git "$checkout"
  elif [[ -d "$checkout/.git" && -z "$(git -C "$checkout" status --porcelain)" ]]; then
    git -C "$checkout" pull --ff-only
  else
    echo "==> Preservando checkout local do Blutter (sem atualizar código)"
  fi

  if [[ -n "${BLUTTER_PYTHON:-}" ]]; then
    if [[ ! -x "$python_bin" ]]; then
      printf 'Erro: Python do Blutter não encontrado em %s\n' "$python_bin" >&2
      return 1
    fi
    return 0
  fi

  if [[ ! -x "$python_bin" ]]; then
    bootstrap_python=$(command -v python3 || true)
    if [[ -z "$bootstrap_python" || "$bootstrap_python" == /usr/bin/python3 ]]; then
      for candidate in "${HOMEBREW_PREFIX:-/opt/homebrew}/bin/python3" /usr/local/bin/python3; do
        if [[ -x "$candidate" ]]; then
          bootstrap_python="$candidate"
          break
        fi
      done
    fi
    if [[ -z "$bootstrap_python" ]]; then
      echo "Erro: Python 3 não encontrado. Instale os pacotes primeiro." >&2
      return 1
    fi
    "$bootstrap_python" -m venv "$venv_dir"
  fi

  "$python_bin" -m pip install --upgrade pyelftools requests
}

echo "==> Configurando Blutter"
install_blutter

echo "==> Ferramentas configuradas"
