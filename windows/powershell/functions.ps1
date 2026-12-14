function global:update-profile { . (Join-Path $PSScriptRoot 'profile.ps1') }

function global:coding {
    param([string]$Project)
    if (-not (Test-Path -LiteralPath $projects_dir -PathType Container)) {
        throw "Pasta de projetos nao encontrada: $projects_dir"
    }
    if (-not $Project) { Get-ChildItem -LiteralPath $projects_dir -Directory; return }
    $directory = Join-Path $projects_dir $Project
    if (-not (Test-Path -LiteralPath $directory -PathType Container)) { throw "Projeto nao encontrado: $Project" }
    Set-Location -LiteralPath $directory
    & code .
}
Register-ArgumentCompleter -CommandName coding -ParameterName Project -ScriptBlock {
    param($commandName, $parameterName, $wordToComplete)
    if (Test-Path -LiteralPath $global:projects_dir) {
        Get-ChildItem -LiteralPath $global:projects_dir -Directory |
            Where-Object { $_.Name.StartsWith($wordToComplete, [StringComparison]::OrdinalIgnoreCase) } |
            ForEach-Object {
                $quoted = "'" + $_.Name.Replace("'", "''") + "'"
                [System.Management.Automation.CompletionResult]::new($quoted, $_.Name, 'ParameterValue', $_.FullName)
            }
    }
}

function global:mkcd {
    param([Parameter(Mandatory)][string]$Directory)
    [IO.Directory]::CreateDirectory($ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Directory)) | Out-Null
    Set-Location -LiteralPath $Directory
}
function global:ip {
    Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -ne '127.0.0.1' } |
        Select-Object InterfaceAlias, IPAddress, PrefixLength
}
function global:my-ip { (Invoke-RestMethod -Uri 'https://api.ipify.org?format=json' -TimeoutSec 15).ip }
function global:http {
    param([ValidateRange(1, 65535)][int]$Port = 8000, [string]$Bind = '127.0.0.1')
    $pythonBinary = Get-DotfilesPython
    & $pythonBinary -m http.server $Port --bind $Bind
}
function global:update {
    & "$PSScriptRoot/../update.ps1" @args
    Update-DotfilesPath
}
function global:winup { update @args }

function global:Assert-DotfilesAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw 'Abra o PowerShell como Administrador para executar este comando.'
    }
}
function global:add-host {
    [CmdletBinding(SupportsShouldProcess)]
    param([Parameter(Mandatory)][ipaddress]$Address, [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9.-]*$')][string]$Hostname)
    $hostsFile = Join-Path $env:SystemRoot 'System32/drivers/etc/hosts'
    if ($PSCmdlet.ShouldProcess($hostsFile, "Adicionar $Address $Hostname")) {
        Assert-DotfilesAdministrator
        $lines = Get-Content -LiteralPath $hostsFile
        $entry = '^\s*' + [regex]::Escape($Address.ToString()) + '\s+' + [regex]::Escape($Hostname) + '(\s|$)'
        if ($lines -match $entry) { return }
        Add-Content -LiteralPath $hostsFile -Value "`r`n$Address`t$Hostname" -Encoding utf8
    }
}
function global:ovpn {
    param([string]$Config = $env:DOTFILES_OVPN_CONFIG)
    if (-not $Config) {
        $folder = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Hacking/VPN'
        $profiles = @(Get-ChildItem -LiteralPath $folder -Filter '*.ovpn' -File -ErrorAction SilentlyContinue)
        if ($profiles.Count -ne 1) { throw 'Informe -Config ou defina DOTFILES_OVPN_CONFIG.' }
        $Config = $profiles[0].FullName
    }
    if (-not (Test-Path -LiteralPath $Config -PathType Leaf)) { throw "Perfil VPN nao encontrado: $Config" }
    $binary = Get-Command openvpn.exe -ErrorAction SilentlyContinue
    $executable = if ($binary) { $binary.Source } else { Join-Path $env:ProgramFiles 'OpenVPN/bin/openvpn.exe' }
    if (-not (Test-Path -LiteralPath $executable)) { throw 'OpenVPN nao encontrado.' }
    Assert-DotfilesAdministrator
    & $executable --config $Config @args
}
function global:apkpull {
    param([Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9_.]+$')][string]$Package)
    $paths = & adb shell pm path $Package
    if ($LASTEXITCODE -ne 0) { throw 'ADB nao conseguiu localizar o pacote.' }
    $apks = @($paths | Where-Object { $_ -match '^package:' })
    if (-not $apks.Count) { throw "Pacote nao encontrado: $Package" }
    foreach ($apk in $apks) {
        & adb pull ($apk -replace '^package:', '').Trim() .
        if ($LASTEXITCODE -ne 0) { throw 'Falha ao copiar APK.' }
    }
}
function global:pidcat {
    param([Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9_.]+$')][string]$Package)
    # $PID e uma variavel automatica somente leitura do PowerShell.
    $processId = (& adb shell pidof -s $Package) -join ''
    if ($LASTEXITCODE -ne 0 -or $processId.Trim() -notmatch '^\d+$') { throw "Processo nao encontrado: $Package" }
    & adb logcat "--pid=$($processId.Trim())" -v color -v uid -v usec
}
function global:Invoke-DotfilesJar {
    param([Parameter(Mandatory)][string]$Jar, [string[]]$Arguments)
    if (-not (Test-Path -LiteralPath $Jar -PathType Leaf)) { throw "JAR nao encontrado: $Jar" }
    $java = if ($env:JAVA_HOME -and (Test-Path -LiteralPath "$env:JAVA_HOME/bin/java.exe")) { "$env:JAVA_HOME/bin/java.exe" } else { 'java.exe' }
    & $java -jar $Jar @Arguments
}
function global:apktool { Invoke-DotfilesJar -Jar (Join-Path $mobile_tools 'apktool.jar') -Arguments $args }
function global:jdgui { Invoke-DotfilesJar -Jar (Join-Path $mobile_tools 'jdgui.jar') -Arguments $args }

function global:frida-init {
    if (-not (Get-Command npm -ErrorAction SilentlyContinue)) { throw 'npm nao encontrado.' }
    if (-not (Test-Path -LiteralPath 'package.json')) {
        & npm init -y
        if ($LASTEXITCODE -ne 0) { throw 'npm init falhou.' }
    }
    & npm install --save-dev --ignore-scripts '@types/frida-gum' 'frida-java-bridge'
    if ($LASTEXITCODE -ne 0) { throw 'npm install falhou.' }
    $files = @{
        'frida-globals.d.ts' = "/// <reference types=`"frida-gum`" />`ndeclare const Java: typeof import(`"frida-java-bridge`").default;`n"
    }
    if (-not (Test-Path -LiteralPath 'tsconfig.json')) {
        $files['jsconfig.json'] = '{ "compilerOptions": { "types": ["frida-gum"] } }'
    }
    foreach ($name in $files.Keys) {
        if (-not (Test-Path -LiteralPath $name)) {
            $path = Join-Path $PWD.Path $name
            $stream = [IO.File]::Open($path, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write)
            try {
                $bytes = [Text.UTF8Encoding]::new($false).GetBytes($files[$name])
                $stream.Write($bytes, 0, $bytes.Length)
            } finally { $stream.Dispose() }
        }
    }
}
