#!/usr/bin/env bash

set -euo pipefail

ZSH_DIR="$(cd "$(dirname "$0")" && pwd)"
ZSH_CONFIG_DIR="$HOME/.config/zsh"
ZSH_CUSTOM_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
source "$ZSH_DIR/../link-config.sh"

echo "==> Configurando Zsh"

export PATH="$PATH:/usr/bin:/bin:/usr/sbin:/sbin"
if [[ ${1:-} != --packages-installed ]]; then
  bash "$ZSH_DIR/../packages/install.sh" --zsh
fi

for tool in zsh git curl; do
  command -v "$tool" >/dev/null || {
    echo "Erro: $tool não encontrado no macOS." >&2
    exit 1
  }
done

# Instala Oh My Zsh se ainda não existir
if [[ ! -f "$HOME/.oh-my-zsh/oh-my-zsh.sh" ]]; then
  echo "==> Instalando Oh My Zsh"

  installer=$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)
  ZSH="$HOME/.oh-my-zsh" RUNZSH=no KEEP_ZSHRC=yes sh -c "$installer"
fi

# Diretório dos plugins customizados
mkdir -p "$ZSH_CUSTOM_DIR/plugins"

# Plugins externos
[[ -d "$ZSH_CUSTOM_DIR/plugins/zsh-autosuggestions" ]] || \
  git clone https://github.com/zsh-users/zsh-autosuggestions \
  "$ZSH_CUSTOM_DIR/plugins/zsh-autosuggestions"

[[ -d "$ZSH_CUSTOM_DIR/plugins/fast-syntax-highlighting" ]] || \
  git clone https://github.com/zdharma-continuum/fast-syntax-highlighting.git \
  "$ZSH_CUSTOM_DIR/plugins/fast-syntax-highlighting"

[[ -d "$ZSH_CUSTOM_DIR/plugins/you-should-use" ]] || \
  git clone https://github.com/MichaelAquilina/zsh-you-should-use.git \
  "$ZSH_CUSTOM_DIR/plugins/you-should-use"

bash "$ZSH_DIR/update.sh"

link_config "$ZSH_DIR/.zshrc" "$HOME/.zshrc"
link_config "$ZSH_DIR/aliases.zsh" "$ZSH_CONFIG_DIR/aliases.zsh"
link_config "$ZSH_DIR/functions.zsh" "$ZSH_CONFIG_DIR/functions.zsh"
link_config "$ZSH_DIR/paths.zsh" "$ZSH_CONFIG_DIR/paths.zsh"

echo "==> Zsh configurado"
echo "Execute: source ~/.zshrc"
