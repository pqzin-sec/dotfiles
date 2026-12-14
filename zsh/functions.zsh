apkpull() {
  if [[ -z "$1" ]]; then
    echo "Usage: apkpull <package>"
    return 1
  fi

  adb shell pm path "$1" \
    | cut -d: -f2 \
    | tr -d '\r' \
    | xargs -I {} adb pull {} >/dev/null 2>&1

  echo "[+] Downloaded APK files:"
  eza --color=always --icons=always *.apk
}

update-zshrc() {
  echo "[+] Reloading ~/.zshrc..."
  source ~/.zshrc
  echo "[+] Reloaded ~/.zshrc"
}

coding() {
  if [[ ! -d "$projects_dir" ]]; then
    printf 'Projects directory not found: %s\n' "$projects_dir" >&2
    return 1
  fi

  if [[ -n "${1:-}" ]]; then
    local dir="$projects_dir/$1"

    if [[ ! -d "$dir" ]]; then
      echo "[-] Project not found: $1"
      echo "[+] Available projects:"
      eza --color=always --icons=always --only-dirs "$projects_dir"
      return 1
    fi

    cd "$dir" || return 1
    code . || return
    echo "[+] Opened project: $1"
    eza --color=always --icons=always --long --git --no-permissions --no-user
    return
  fi

  echo "[+] Available projects:"
  eza --color=always --icons=always --only-dirs "$projects_dir"
}

_coding() {
  _arguments '1:project:_files -/ -W "$projects_dir"'
}

compdef _coding coding

ovpn() {
  local config="${DOTFILES_OVPN_CONFIG:-}" openvpn_bin
  if [[ -z "$config" ]]; then
    local -a profiles
    profiles=("$HOME/Documents/Hacking/CTF/HackTheBox/"*.ovpn(.N))
    if (( ${#profiles} != 1 )); then
      echo "Set DOTFILES_OVPN_CONFIG to the path of your OpenVPN profile." >&2
      return 1
    fi
    config="$profiles[1]"
  fi
  if [[ ! -r "$config" ]]; then
    printf 'OpenVPN profile not found: %s\n' "$config" >&2
    return 1
  fi
  if ! openvpn_bin=$(whence -p openvpn); then
    echo "OpenVPN executable not found." >&2
    return 1
  fi
  sudo "$openvpn_bin" --config "$config" "$@"
}

http() {
# adding served files
  local port="${1:-8000}"
  echo "[+] Starting HTTP server on port $port..."
  python3 -m http.server "$port"
}

mkcd() {
  if [[ -z "$1" ]]; then
    echo "Usage: mkcd <directory>"
    return 1
  fi

  command mkdir -p "$1"
  cd "$1" || return
}

my-ip() {
  echo "[+] Fetching external IP address..."
  curl -4 -s https://ifconfig.me
  echo
}

update() {
  bash "$DOTFILES_DIR/update.sh" "$@"
}

brewup() { update "$@"; }

pidcat() {
  if [[ $# -ne 1 || ! "${1:-}" =~ '^[a-zA-Z0-9_.]+$' ]]; then
    echo "Usage: pidcat com.example.package" >&2
    return 1
  fi
  if ! command -v adb >/dev/null 2>&1; then
    echo "Error: adb is required." >&2
    return 1
  fi

  local package="$1" pid
  pid=$(adb shell pidof -s "$package") || {
    printf 'Error: could not find a running process for %s.\n' "$package" >&2
    return 1
  }
  pid=${pid//$'\r'/}
  if [[ "$pid" != <-> ]]; then
    echo "Error: no PID found for '$package'." >&2
    return 1
  fi

  echo "[+] Filtering logs for package: $package (PID: $pid)"
  adb logcat --pid="$pid" -v color -v uid -v usec
}

add-host() {
  if [[ $# -ne 2 || -z "$1" || -z "$2" ]]; then
    echo "Usage: add-host 127.0.0.1 hostname" >&2
    return 1
  fi

  printf '%s\t%s\n' "$1" "$2" | sudo tee -a /etc/hosts >/dev/null || return 1
  echo "[+] Host added!"
}

apktool() {
  if [[ -r "$mobile_tools/apktool.jar" ]]; then
    _dotfiles_run_jar "$mobile_tools/apktool.jar" "$@"
  elif whence -p apktool >/dev/null; then
    command apktool "$@"
  else
    printf 'Error: apktool is missing. Looked for %s and the apktool command.\n' "$mobile_tools/apktool.jar" >&2
    return 1
  fi
}

jdgui() {
  if [[ ! -r "$mobile_tools/jdgui.jar" ]]; then
    printf 'Error: JD-GUI JAR not found at %s\n' "$mobile_tools/jdgui.jar" >&2
    return 1
  fi
  _dotfiles_run_jar "$mobile_tools/jdgui.jar" "$@"
}

_dotfiles_run_jar() {
  local java_bin=java
  if [[ -n "${JAVA_HOME:-}" && -x "$JAVA_HOME/bin/java" ]]; then
    java_bin="$JAVA_HOME/bin/java"
  elif [[ -n "${HOMEBREW_PREFIX:-}" && -x "$HOMEBREW_PREFIX/opt/openjdk/bin/java" ]]; then
    java_bin="$HOMEBREW_PREFIX/opt/openjdk/bin/java"
  fi
  command "$java_bin" -jar "$@"
}

blutter() {
  local checkout="${BLUTTER_DIR:-$mobile_tools/blutter}"
  local python_bin="${BLUTTER_PYTHON:-$HOME/.local/share/blutter/venv/bin/python}"
  if [[ ! -r "$checkout/blutter.py" ]]; then
    printf 'Error: Blutter script not found at %s\n' "$checkout/blutter.py" >&2
    return 1
  fi
  if [[ ! -x "$python_bin" ]]; then
    printf 'Error: Blutter Python executable not found at %s\n' "$python_bin" >&2
    return 1
  fi
  "$python_bin" "$checkout/blutter.py" "$@"
}

frida-init() {
  emulate -L zsh
  setopt noclobber

  if ! command -v npm >/dev/null 2>&1; then
    printf '%s\n' 'npm is required.' >&2
    return 1
  fi

  if [[ ! -f package.json ]]; then
    command npm --prefix "$PWD" init -y || return 1
  fi

  command npm --prefix "$PWD" install --save-dev --ignore-scripts @types/frida-gum frida-java-bridge || return 1

  if [[ ! -e frida-globals.d.ts ]]; then
    cat > frida-globals.d.ts <<'EOF' || return 1
/// <reference types="frida-gum" />

declare const Java: typeof import("frida-java-bridge").default;
EOF
  fi

  if [[ ! -e jsconfig.json && ! -e tsconfig.json ]]; then
    cat > jsconfig.json <<'EOF' || return 1
{
  "compilerOptions": {
    "types": ["frida-gum"]
  }
}
EOF
  fi

  printf '[+] Frida IntelliSense configured in %s\n' "$PWD"
}
