#Requires -Version 7.2
[CmdletBinding(SupportsShouldProcess)]
param([switch]$SkipPackages, [switch]$SkipTools, [switch]$SkipModules, [switch]$SkipFonts, [switch]$SkipVSCode)
$ErrorActionPreference = 'Stop'
if (-not $IsWindows) { throw 'Este atualizador requer Windows.' }
. "$PSScriptRoot/common.ps1"
if (-not $SkipPackages -and $PSCmdlet.ShouldProcess('Pacotes dos dotfiles', 'Instalar/atualizar')) {
    & "$PSScriptRoot/packages/install.ps1"
}
if (-not $SkipTools -and $PSCmdlet.ShouldProcess('Ferramentas pipx', 'Instalar/atualizar')) {
    & "$PSScriptRoot/tools/install.ps1"
}
if (-not $SkipModules -and $PSCmdlet.ShouldProcess('PSReadLine', 'Atualizar modulo')) {
    $available = Get-Module -ListAvailable PSReadLine | Sort-Object Version -Descending | Select-Object -First 1
    $latest = Find-Module PSReadLine -Repository PSGallery
    if (-not $available -or $available.Version -lt $latest.Version) {
        Install-Module PSReadLine -Repository PSGallery -Scope CurrentUser -Force -AllowClobber
    }
}
if (-not $SkipFonts -and $PSCmdlet.ShouldProcess('Hack Nerd Font', 'Instalar/atualizar')) {
    Update-DotfilesPath
    Invoke-DotfilesCommand oh-my-posh @('font', 'install', 'Hack', '--plain')
}
if (-not $SkipVSCode -and $PSCmdlet.ShouldProcess('Extensoes do VS Code', 'Instalar/atualizar')) {
    & "$PSScriptRoot/vscode/install.ps1" -ExtensionsOnly
}
if (-not $WhatIfPreference) { Write-Host '==> Atualizacao concluida. Abra outro terminal para carregar novas versoes do shell/modulos.' }
