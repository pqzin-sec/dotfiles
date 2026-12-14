#Requires -Version 7.2
[CmdletBinding(SupportsShouldProcess)]
param(
    [switch]$SkipPackages,
    [switch]$SkipTools,
    [switch]$SkipModules,
    [switch]$SkipFonts,
    [switch]$SkipVSCode
)

$ErrorActionPreference = 'Stop'
if (-not $IsWindows) { throw 'Este instalador requer Windows.' }

$steps = [ordered]@{
    packages = -not $SkipPackages
    tools = -not $SkipTools
    powershell = $true
    terminal = $true
    vscode = -not $SkipVSCode
}
foreach ($step in $steps.Keys) {
    if ($steps[$step] -and $PSCmdlet.ShouldProcess($step, 'Instalar/configurar dotfiles')) {
        $arguments = @{}
        if ($step -eq 'powershell') {
            $arguments.SkipModules = $SkipModules
            $arguments.SkipFonts = $SkipFonts
        }
        & (Join-Path $PSScriptRoot "$step/install.ps1") @arguments
    }
}
if (-not $WhatIfPreference) {
    Write-Host '==> Dotfiles configurados. Abra o perfil Dotfiles no Windows Terminal.'
}
