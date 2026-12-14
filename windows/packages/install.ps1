#Requires -Version 7.2
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/../common.ps1"
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    throw 'Instale/atualize o Instalador de Aplicativo pela Microsoft Store para obter o WinGet.'
}
$alternatives = @{
    'OpenJS.NodeJS' = @('OpenJS.NodeJS', 'OpenJS.NodeJS.LTS')
    'PortSwigger.BurpSuite' = @('PortSwigger.BurpSuite', 'PortSwigger.BurpSuite.Community')
}
Invoke-DotfilesCommand winget @('source', 'update', '--name', 'winget', '--disable-interactivity')
foreach ($line in Get-Content "$PSScriptRoot/packages.txt") {
    $id = $line.Trim()
    if (-not $id -or $id.StartsWith('#')) { continue }
    if ($id -eq 'PHP.PHP') { $id = Get-DotfilesLatestWingetPackage -Family PHP }
    if ($id -eq 'EclipseAdoptium.Temurin') { $id = Get-DotfilesLatestWingetPackage -Family Java }
    if ($alternatives.ContainsKey($id)) {
        $alreadyInstalled = $false
        foreach ($alternative in $alternatives[$id]) {
            & winget list --id $alternative --exact --source winget --accept-source-agreements --disable-interactivity *> $null
            if ($LASTEXITCODE -eq 0) { $alreadyInstalled = $true; break }
        }
        if ($alreadyInstalled) {
            $id = $alternative
        }
    }
    Write-Host "==> $id"
    & winget install --id $id --exact --source winget --silent --accept-source-agreements --accept-package-agreements --disable-interactivity
    # APPINSTALLER_CLI_ERROR_UPDATE_NOT_APPLICABLE: ja instalado.
    if ($LASTEXITCODE -notin @(0, -1978335189, 3010)) {
        throw "WinGet falhou para $id (exit code $LASTEXITCODE). Execute novamente apos corrigir."
    }
    if ($id -in @('OpenJS.NodeJS', 'OpenJS.NodeJS.LTS')) {
        Update-DotfilesPath
        Invoke-DotfilesCommand node @('--version')
        Invoke-DotfilesCommand npm.cmd @('--version')
    }
}
& "$PSScriptRoot/python.ps1"
& "$PSScriptRoot/nmap.ps1"
Update-DotfilesPath
Set-DotfilesJavaHome
if (Get-Command rustup -ErrorAction SilentlyContinue) {
    Invoke-DotfilesCommand rustup @('update', 'stable')
}
