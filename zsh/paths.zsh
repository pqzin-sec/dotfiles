# Homebrew / pipx
if command -v brew >/dev/null 2>&1; then
  eval "$(brew shellenv zsh)"
elif [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv zsh)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv zsh)"
fi
typeset -U path
path+=("${PIPX_BIN_DIR:-$HOME/.local/bin}")

# VS Code instalado sem o atalho "code"
if ! command -v code >/dev/null 2>&1; then
  for app_dir in /Applications "$HOME/Applications"; do
    if [[ -x "$app_dir/Visual Studio Code.app/Contents/Resources/app/bin/code" ]]; then
      path+=("$app_dir/Visual Studio Code.app/Contents/Resources/app/bin")
      break
    fi
  done
  unset app_dir
fi

# Android SDK / ADB
() {
  local sdk_dir="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}}"
  local -a build_tools
  [[ -d "$sdk_dir/platform-tools" ]] && path=("$sdk_dir/platform-tools" "${path[@]}")
  [[ -d "$sdk_dir/emulator" ]] && path+=("$sdk_dir/emulator")
  build_tools=("$sdk_dir"/build-tools/*(/nN))
  (( ${#build_tools} )) && path+=("${build_tools[-1]}")
}

# Variables
typeset -g DOTFILES_DIR="${${(%):-%x}:A:h:h}"
projects_dir="${DOTFILES_PROJECTS_DIR:-$HOME/Documents/Projects}"
wordlists="${DOTFILES_WORDLISTS_DIR:-$HOME/Documents/Hacking/wordlists}"
wordlists="${wordlists%/}/"
wordlist="$wordlists"
tools="${DOTFILES_TOOLS_DIR:-$HOME/Documents/Hacking/Tools}"
tools="${tools%/}/"
mobile_tools="${tools}Mobile"
