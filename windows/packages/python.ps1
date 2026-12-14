#Requires -Version 7.2
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/../common.ps1"
$page = (Invoke-WebRequest 'https://www.python.org/downloads/windows/').Content
$match = [regex]::Match($page, 'Latest Python 3 Release - Python (3\.\d+\.\d+)')
if (-not $match.Success) { throw 'Nao foi possivel identificar Python estavel em python.org.' }
$latest = [version]$match.Groups[1].Value
$architecture = [Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString()
$suffix = switch ($architecture) { 'X64' { '-amd64' } 'Arm64' { '-arm64' } 'X86' { '' } default { throw "Arquitetura nao suportada: $architecture" } }
$current = $null
try { $current = Get-DotfilesPython } catch { }
if ($current) {
    $installedVersion = & $current -c 'import platform; print(platform.python_version())'
    if ($LASTEXITCODE -ne 0) { throw "Falha ao consultar Python: $current" }
    if ([version]$installedVersion -ge $latest) { Write-Host "==> Python $installedVersion ja atualizado"; return }
}
Write-Host "==> Instalando Python estavel $latest de python.org"
$installer = Get-DotfilesSignedInstaller -Uri "https://www.python.org/ftp/python/$latest/python-$latest$suffix.exe" -PublisherPattern 'Python Software Foundation'
$process = Start-Process -FilePath $installer -ArgumentList @('/quiet', 'InstallAllUsers=0', 'PrependPath=1', 'Include_test=0', 'InstallLauncherAllUsers=0') -PassThru -Wait -WindowStyle Hidden
if ($process.ExitCode -notin @(0, 3010)) { throw "Python: instalador retornou $($process.ExitCode)." }
Update-DotfilesPath
$pythonBinary = Get-DotfilesPython
Invoke-DotfilesCommand $pythonBinary @('--version')
