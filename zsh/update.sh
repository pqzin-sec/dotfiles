#!/usr/bin/env bash
set -euo pipefail
ZSH_DIR="${ZSH:-$HOME/.oh-my-zsh}"
ZSH_CUSTOM_DIR="${ZSH_CUSTOM:-$ZSH_DIR/custom}"
for checkout in "$ZSH_DIR" \
  "$ZSH_CUSTOM_DIR/plugins/zsh-autosuggestions" \
  "$ZSH_CUSTOM_DIR/plugins/fast-syntax-highlighting" \
  "$ZSH_CUSTOM_DIR/plugins/you-should-use"; do
  [[ -d "$checkout/.git" ]] || continue
  if [[ -n "$(git -C "$checkout" status --porcelain)" ]]; then
    printf '==> Preservando alterações locais: %s\n' "$checkout"
    continue
  fi
  git -C "$checkout" pull --ff-only
done
