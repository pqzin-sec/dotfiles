# Preserve ls/cat nativos: Get-ChildItem/Get-Content retornam objetos.
# Use l/ll/la para eza e bcat para bat.
if (Get-Command eza -ErrorAction SilentlyContinue) {
    function global:l { & eza --color=always --long --git --icons=always --no-filesize --group-directories-first @args }
    function global:la { & eza --color=always --long --git --icons=always --no-filesize --group-directories-first --all @args }
    Set-Alias -Name ll -Value l -Scope Global -Force
    Set-Alias -Name lsa -Value la -Scope Global -Force
}
if (Get-Command bat -ErrorAction SilentlyContinue) {
    function global:bcat { & bat --paging=never @args }
}
function global:home { Set-Location $HOME }
foreach ($name in @('cl', 'clera', 'ckear', 'clea', 'cear', 'cea', 'ceat', 'celat', 'cleaer', 'claer', 'cldear')) {
    Set-Alias -Name $name -Value Clear-Host -Scope Global -Force
}
