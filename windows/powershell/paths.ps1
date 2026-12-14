$documents = [Environment]::GetFolderPath('MyDocuments')
$global:projects_dir = if ($env:DOTFILES_PROJECTS_DIR) { $env:DOTFILES_PROJECTS_DIR } else { Join-Path $documents 'Projects' }
$global:tools = if ($env:DOTFILES_TOOLS_DIR) { $env:DOTFILES_TOOLS_DIR } else { Join-Path $documents 'Hacking/Tools' }
$global:mobile_tools = Join-Path $global:tools 'Mobile'
$global:wordlists = if ($env:DOTFILES_WORDLISTS_DIR) { $env:DOTFILES_WORDLISTS_DIR } else { Join-Path $documents 'Hacking/wordlists' }
$global:wordlist = $global:wordlists
$sdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } elseif ($env:ANDROID_SDK_ROOT) { $env:ANDROID_SDK_ROOT } else { Join-Path $env:LOCALAPPDATA 'Android/Sdk' }
$extraPaths = @((Join-Path $HOME '.local/bin'), (Join-Path $HOME '.cargo/bin'), (Join-Path $sdk 'platform-tools'), (Join-Path $sdk 'emulator'))
if ($env:PIPX_BIN_DIR) { $extraPaths += $env:PIPX_BIN_DIR }
if (-not $env:JAVA_HOME) { $env:JAVA_HOME = [Environment]::GetEnvironmentVariable('JAVA_HOME', 'User') }
$buildTools = Join-Path $sdk 'build-tools'
if (Test-Path -LiteralPath $buildTools) {
    $latest = Get-ChildItem -LiteralPath $buildTools -Directory | Where-Object { $_.Name -match '^\d+(\.\d+){1,3}$' } | Sort-Object { [version]$_.Name } -Descending | Select-Object -First 1
    if ($latest) { $extraPaths += $latest.FullName }
}
$env:PATH = ((@($env:PATH -split ';') + @($extraPaths | Where-Object { Test-Path -LiteralPath $_ -PathType Container })) | Select-Object -Unique) -join ';'
if ($env:JAVA_HOME -and (Test-Path -LiteralPath "$env:JAVA_HOME/bin/java.exe")) {
    $env:PATH = ((@((Join-Path $env:JAVA_HOME 'bin')) + @($env:PATH -split ';')) | Select-Object -Unique) -join ';'
}
try {
    $pythonDirectory = Split-Path (Get-DotfilesPython) -Parent
    $env:PATH = ((@($pythonDirectory, (Join-Path $pythonDirectory 'Scripts')) + @($env:PATH -split ';')) | Select-Object -Unique) -join ';'
} catch {
    # O perfil continua utilizavel antes da instalacao das linguagens.
}
