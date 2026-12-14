alias ip='ifconfig | awk '\''/^[a-z0-9]+:/{iface=$1; sub(":","",iface)} /inet /{print iface, $2}'\'''

alias cat='bat --paging=never'

eza_command='eza --color=always --long --git --icons=always --no-filesize --group-directories-first'
for list_alias in ls sl; do
  alias "$list_alias=$eza_command"
done

for list_alias in lsa la; do
  alias "$list_alias=$eza_command --all"
done
unset eza_command list_alias

alias home='cd ~'

for clear_alias in cls cl clera ckear clea cear cea ceat celat cleaer claer cldear; do
  alias "$clear_alias=clear"
done
unset clear_alias

alias ds-clear='find . -type f -name "*.DS_Store" -delete'
