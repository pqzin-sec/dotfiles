#Requires -Version 7.2
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/../common.ps1"
$wallpaper = Join-Path $env:LOCALAPPDATA 'dotfiles/terminal/wallpaper.gif'
if (-not (Test-Path -LiteralPath $wallpaper)) {
    New-Item -ItemType Directory -Path (Split-Path $wallpaper -Parent) -Force | Out-Null
    Copy-Item -LiteralPath "$PSScriptRoot/../assets/wallpaper.gif" -Destination $wallpaper
}
$fragment = Join-Path $env:LOCALAPPDATA 'Microsoft/Windows Terminal/Fragments/Dotfiles/profile.json'
Write-DotfilesConfig $fragment ([IO.File]::ReadAllText("$PSScriptRoot/profile.json"))
