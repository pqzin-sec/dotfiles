function Invoke-DotfilesCommand {
    param([Parameter(Mandatory)][string]$Command, [string[]]$Arguments)
    & $Command @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "$Command falhou (exit code $LASTEXITCODE)."
    }
}

function Update-DotfilesPath {
    # Preserve entradas da sessao e inclua executaveis recem-instalados.
    $entries = @($env:PATH -split ';') +
        @([Environment]::GetEnvironmentVariable('Path', 'Machine') -split ';') +
        @([Environment]::GetEnvironmentVariable('Path', 'User') -split ';')
    $env:PATH = ($entries | Where-Object { $_ } | Select-Object -Unique) -join ';'
}

function Get-DotfilesPython {
    # O alias da Store (WindowsApps/python.exe) pode existir sem Python instalado.
    $candidates = @()
    foreach ($root in @((Join-Path $env:LOCALAPPDATA 'Programs/Python'), $env:ProgramFiles)) {
        if (Test-Path -LiteralPath $root) {
            $candidates += @(Get-ChildItem -LiteralPath $root -Directory |
                Where-Object { $_.Name -match '^Python3\d+$' } |
                Sort-Object { [int]($_.Name -replace '^Python', '') } -Descending |
                ForEach-Object { Join-Path $_.FullName 'python.exe' })
        }
    }
    $candidates += @(Get-Command python.exe -All -ErrorAction SilentlyContinue |
        Where-Object { $_.Source -and $_.Source -notlike '*\Microsoft\WindowsApps\*' } |
        Select-Object -ExpandProperty Source)
    foreach ($candidate in $candidates) {
        if (Test-Path -LiteralPath $candidate -PathType Leaf) { return $candidate }
    }
    throw 'Python nao encontrado. Execute windows/packages/python.ps1 e abra outro PowerShell.'
}

function Get-DotfilesSignedInstaller {
    param([uri]$Uri, [string]$PublisherPattern)
    if ($Uri.Scheme -ne 'https' -or $Uri.Host -notin @('www.python.org', 'nmap.org')) {
        throw "Origem de instalador inesperada: $Uri"
    }
    $directory = Join-Path $env:LOCALAPPDATA 'dotfiles/downloads'
    New-Item -ItemType Directory -Path $directory -Force | Out-Null
    $target = Join-Path $directory ([IO.Path]::GetFileName($Uri.AbsolutePath))
    Invoke-WebRequest -Uri $Uri -OutFile $target
    $signature = Get-AuthenticodeSignature -LiteralPath $target
    if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch $PublisherPattern) {
        throw "Assinatura digital inesperada: $target ($($signature.Status)). Instalador nao executado."
    }
    return $target
}

function Get-DotfilesLatestWingetPackage {
    param([ValidateSet('PHP', 'Java')][string]$Family, [string[]]$Catalog)
    $prefixes = @{ PHP = 'PHP.PHP'; Java = 'EclipseAdoptium.Temurin' }
    if (-not $PSBoundParameters.ContainsKey('Catalog')) {
        $Catalog = & winget search --id $prefixes[$Family] --source winget --accept-source-agreements --disable-interactivity
        if ($LASTEXITCODE -ne 0) { throw "Falha ao consultar versoes de $Family." }
    }
    $patterns = @{
        PHP = '(?<id>PHP\.PHP\.\d+\.\d+)\s+(?<version>\d+(?:\.\d+){1,3})\s*$'
        Java = '(?<id>EclipseAdoptium\.Temurin\.\d+\.JDK)\s+(?<version>\d+(?:\.\d+){1,3})\s*$'
    }
    $matches = [regex]::Matches(($Catalog -join "`n"), $patterns[$Family], [Text.RegularExpressions.RegexOptions]::Multiline)
    $latest = $matches | Sort-Object { [version]$_.Groups['version'].Value } -Descending | Select-Object -First 1
    if (-not $latest) { throw "Nenhuma versao estavel de $Family encontrada." }
    return $latest.Groups['id'].Value
}

function Set-DotfilesJavaHome {
    $root = Join-Path $env:ProgramFiles 'Eclipse Adoptium'
    if (-not (Test-Path -LiteralPath $root)) { return }
    $jdk = Get-ChildItem -LiteralPath $root -Directory |
        Where-Object { $_.Name -match '^jdk-\d+(\.\d+){1,3}-' -and (Test-Path -LiteralPath (Join-Path $_.FullName 'bin/java.exe')) } |
        Sort-Object { [version]($_.Name -replace '^jdk-([0-9.]+).*', '$1') } -Descending |
        Select-Object -First 1
    if (-not $jdk) { return }
    $existing = [Environment]::GetEnvironmentVariable('JAVA_HOME', 'User')
    if ($existing -and -not $existing.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)) { return }
    if ($existing -ne $jdk.FullName) { [Environment]::SetEnvironmentVariable('JAVA_HOME', $jdk.FullName, 'User') }
    $env:JAVA_HOME = $jdk.FullName
    $env:PATH = ((@((Join-Path $jdk.FullName 'bin')) + @($env:PATH -split ';')) | Select-Object -Unique) -join ';'
}

function Write-DotfilesConfig {
    param([Parameter(Mandatory)][string]$Destination, [Parameter(Mandatory)][AllowEmptyString()][string]$Content)
    if (Test-Path -LiteralPath $Destination -PathType Container) {
        throw "Destino e um diretorio: $Destination"
    }
    if (Test-Path -LiteralPath $Destination) {
        if ([IO.File]::ReadAllText($Destination) -ceq $Content) { return }
        $backup = Join-Path $env:LOCALAPPDATA "dotfiles/backups/$([guid]::NewGuid())"
        New-Item -ItemType Directory -Path $backup -Force | Out-Null
        Copy-Item -LiteralPath $Destination -Destination $backup
        Write-Host "==> Backup em $backup"
    }
    New-Item -ItemType Directory -Path (Split-Path $Destination -Parent) -Force | Out-Null
    [IO.File]::WriteAllText($Destination, $Content, [Text.UTF8Encoding]::new($false))
}
