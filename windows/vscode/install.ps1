#Requires -Version 7.2
param([switch]$ExtensionsOnly)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/../common.ps1"
Update-DotfilesPath
$codeCommand = Get-Command code.cmd -ErrorAction SilentlyContinue
if ($codeCommand) {
    $codeBinary = $codeCommand.Source
} else {
    $codeBinary = @(
        (Join-Path $env:LOCALAPPDATA 'Programs/Microsoft VS Code/bin/code.cmd'),
        (Join-Path $env:ProgramFiles 'Microsoft VS Code/bin/code.cmd')
    ) | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
}
if (-not $codeBinary) { throw 'VS Code nao encontrado.' }
if (-not $ExtensionsOnly) {
$settings = Get-Content "$PSScriptRoot/../../vscode/settings.json" -Raw | ConvertFrom-Json -AsHashtable
$settings.Remove('C_Cpp.default.compilerPath') | Out-Null
$overrides = Get-Content "$PSScriptRoot/settings.json" -Raw | ConvertFrom-Json -AsHashtable
foreach ($key in $overrides.Keys) { $settings[$key] = $overrides[$key] }
$settingsTarget = Join-Path $env:APPDATA 'Code/User/settings.json'
$existing = if (Test-Path -LiteralPath $settingsTarget) { Get-Content -LiteralPath $settingsTarget -Raw | ConvertFrom-Json -AsHashtable } else { @{} }
function Merge-EditorSettings([System.Collections.IDictionary]$Destination, [System.Collections.IDictionary]$Source) {
    foreach ($key in $Source.Keys) {
        if ($Destination[$key] -is [System.Collections.IDictionary] -and $Source[$key] -is [System.Collections.IDictionary]) {
            Merge-EditorSettings $Destination[$key] $Source[$key]
        } else { $Destination[$key] = $Source[$key] }
    }
}
Merge-EditorSettings $existing $settings
Write-DotfilesConfig $settingsTarget (($existing | ConvertTo-Json -Depth 30) + "`n")
}
$extensions = & $codeBinary --list-extensions
if ($LASTEXITCODE -ne 0) { throw 'Falha ao listar extensoes do VS Code.' }
$wanted = @(Get-Content "$PSScriptRoot/../../vscode/extensions.txt") + 'ms-vscode.PowerShell'
foreach ($line in $wanted) {
    $extension = $line.Trim()
    if (-not $extension -or $extension.StartsWith('#') -or $extension -in $extensions) { continue }
    Invoke-DotfilesCommand $codeBinary @('--install-extension', $extension)
}
Invoke-DotfilesCommand $codeBinary @('--update-extensions')
