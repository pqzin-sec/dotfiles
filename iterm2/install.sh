#!/usr/bin/env bash

set -euo pipefail

ITERM2_DIR="$(cd "$(dirname "$0")" && pwd)"
DYNAMIC_PROFILES_DIR="$HOME/Library/Application Support/iTerm2/DynamicProfiles"
WALLPAPER_NAME="wallpaper.jpg"
WALLPAPER_DIR="$HOME/.config/iterm2/wallpaper"
WALLPAPER_PATH="$WALLPAPER_DIR/$WALLPAPER_NAME"
source "$ITERM2_DIR/../link-config.sh"

echo "==> Configurando iTerm2"

if [[ ! -e "$WALLPAPER_PATH" && ! -L "$WALLPAPER_PATH" ]]; then
  mkdir -p "$WALLPAPER_DIR"
  cp -n "$ITERM2_DIR/../assets/$WALLPAPER_NAME" "$WALLPAPER_PATH"
fi

link_config \
  "$ITERM2_DIR/Profiles.json" \
  "$DYNAMIC_PROFILES_DIR/Profiles.json"

echo "==> iTerm2 configurado"
