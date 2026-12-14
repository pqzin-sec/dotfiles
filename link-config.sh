link_config() {
  local source="$1" destination="$2" backup_dir

  if [[ ! -f "$source" ]]; then
    printf 'Arquivo de configuração não encontrado: %s\n' "$source" >&2
    return 1
  fi
  if [[ -L "$destination" && "$source" -ef "$destination" ]]; then
    return 0
  fi
  if [[ -d "$destination" && ! -L "$destination" ]]; then
    printf 'Destino é um diretório: %s\n' "$destination" >&2
    return 1
  fi

  mkdir -p "$(dirname "$destination")" || return 1
  if [[ -e "$destination" || -L "$destination" ]]; then
    backup_dir="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/backups"
    mkdir -p "$backup_dir" || return 1
    backup_dir=$(mktemp -d "$backup_dir/backup.XXXXXXXX") || return 1
    cp -Pp "$destination" "$backup_dir/" || return 1
    printf 'Backup em %s/%s\n' "$backup_dir" "${destination##*/}"
  fi
  ln -sfn "$source" "$destination"
}
