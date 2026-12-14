#Requires -Version 7.2
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/../common.ps1"
$page = (Invoke-WebRequest 'https://nmap.org/download.html').Content
$match = [regex]::Match($page, 'https://nmap\.org/dist/nmap-(\d+\.\d+)-setup\.exe')
if (-not $match.Success) { throw 'Nao foi possivel identificar Nmap estavel em nmap.org.' }
$latest = $match.Groups[1].Value
$candidates = @(
    (Join-Path ${env:ProgramFiles(x86)} 'Nmap/nmap.exe'),
    (Join-Path $env:ProgramFiles 'Nmap/nmap.exe')
) + @(Get-Command nmap.exe -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source)
foreach ($candidate in $candidates) {
    if (Test-Path -LiteralPath $candidate) {
        $installedVersion = & $candidate --version
        if ($LASTEXITCODE -ne 0) { throw "Falha ao consultar Nmap: $candidate" }
        $installed = [regex]::Match(($installedVersion -join "`n"), 'Nmap version (\d+\.\d+)')
        if ($installed.Success -and [version]$installed.Groups[1].Value -ge [version]$latest) {
            Write-Host "==> Nmap $($installed.Groups[1].Value) ja atualizado"
            return
        }
    }
}
$installer = Get-DotfilesSignedInstaller -Uri $match.Value -PublisherPattern '(Nmap Software|Insecure\.Com)'
# A edicao gratuita requer assistente grafico. Preserve drivers e ajustes TCP/IP.
Write-Host "==> Conclua o assistente do Nmap $latest. Npcap e ajustes TCP/IP nao serao alterados."
$process = Start-Process -FilePath $installer -ArgumentList @('/NPCAP=NO', '/REGISTRYMODS=NO') -PassThru -Wait
if ($process.ExitCode -notin @(0, 3010)) { throw "Nmap: instalador retornou $($process.ExitCode)." }
Update-DotfilesPath
