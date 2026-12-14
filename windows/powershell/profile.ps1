#Requires -Version 7.2
. "$PSScriptRoot/../common.ps1"
Update-DotfilesPath
# Variaveis pessoais sao aplicadas antes de calcular caminhos.
$localProfile = Join-Path $HOME '.config/dotfiles/local.ps1'
if (Test-Path -LiteralPath $localProfile) { . $localProfile }
. "$PSScriptRoot/paths.ps1"
. "$PSScriptRoot/functions.ps1"
. "$PSScriptRoot/aliases.ps1"

if ($Host.Name -eq 'ConsoleHost' -and -not [Console]::IsInputRedirected) {
    Import-Module PSReadLine
    Set-PSReadLineOption -EditMode Windows
    if ((Get-Module PSReadLine).Version -ge [version]'2.2.0') {
        Set-PSReadLineOption -PredictionSource History -PredictionViewStyle InlineView
    }
    Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
    Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
    Write-Host "Welcome back, $env:USERNAME on $env:COMPUTERNAME! Happy hacking" -ForegroundColor Cyan
    if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
        oh-my-posh init pwsh --config "$PSScriptRoot/theme.omp.json" | Invoke-Expression
    }
}
