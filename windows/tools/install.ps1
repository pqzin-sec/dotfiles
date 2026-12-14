#Requires -Version 7.2
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/../common.ps1"
Update-DotfilesPath
$pythonBinary = Get-DotfilesPython
Invoke-DotfilesCommand $pythonBinary @('-m', 'pip', 'install', '--user', '--upgrade', 'pipx')
Invoke-DotfilesCommand $pythonBinary @('-m', 'pipx', 'ensurepath')
$installedJson = & $pythonBinary -m pipx list --json
if ($LASTEXITCODE -ne 0) { throw 'Nao foi possivel listar os ambientes pipx.' }
$installed = ($installedJson -join "`n") | ConvertFrom-Json -AsHashtable
foreach ($line in Get-Content "$PSScriptRoot/../../tools/tools.txt") {
    $package = $line.Trim()
    if (-not $package -or $package.StartsWith('#')) { continue }
    if ($installed.venvs.ContainsKey($package)) {
        Invoke-DotfilesCommand $pythonBinary @('-m', 'pipx', 'upgrade', $package)
    } else {
        Invoke-DotfilesCommand $pythonBinary @('-m', 'pipx', 'install', '--python', $pythonBinary, $package)
    }
}
Update-DotfilesPath
