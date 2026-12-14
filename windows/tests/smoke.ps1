#Requires -Version 7.2
# Testes locais: nenhum pacote/modulo e instalado, nenhum perfil real e alterado.
$ErrorActionPreference = 'Stop'
$windowsRoot = Split-Path $PSScriptRoot -Parent
$testRoot = Join-Path ([IO.Path]::GetTempPath()) "dotfiles-tests-$([guid]::NewGuid())"
New-Item -ItemType Directory -Path $testRoot | Out-Null
$previousLocalAppData = $env:LOCALAPPDATA
$previousAppData = $env:APPDATA
$previousPath = $env:PATH
$previousProjects = $env:DOTFILES_PROJECTS_DIR
$previousWordlists = $env:DOTFILES_WORDLISTS_DIR
$previousProfile = $PROFILE
$previousLocation = Get-Location
function Assert-True([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}
try {
    Get-ChildItem -LiteralPath $windowsRoot -Recurse -Filter '*.ps1' | ForEach-Object {
        $tokens = $null
        $parseErrors = $null
        [System.Management.Automation.Language.Parser]::ParseFile($_.FullName, [ref]$tokens, [ref]$parseErrors) | Out-Null
        Assert-True ($parseErrors.Count -eq 0) "Sintaxe invalida: $($_.FullName): $parseErrors"
    }
    Get-ChildItem -LiteralPath $windowsRoot -Recurse -Filter '*.json' | ForEach-Object {
        Get-Content -LiteralPath $_.FullName -Raw | ConvertFrom-Json | Out-Null
    }

    $env:LOCALAPPDATA = Join-Path $testRoot 'Local AppData'
    $env:APPDATA = Join-Path $testRoot 'Roaming AppData'
    . "$windowsRoot/common.ps1"
    $catalog = @('PHP 8.9 PHP.PHP.8.9 8.9.9', 'PHP 8.10 PHP.PHP.8.10 8.10.1', 'PHP beta PHP.PHP.9.0 9.0.0-beta1', 'PHP NTS PHP.PHP.NTS.99.0 99.0.0')
    Assert-True ((Get-DotfilesLatestWingetPackage -Family PHP -Catalog $catalog) -eq 'PHP.PHP.8.10') 'PHP nao seleciona versao estavel numericamente.'
    $catalog = @('JDK 9 EclipseAdoptium.Temurin.9.JDK 9.0.1.1', 'JDK 27 EclipseAdoptium.Temurin.27.JDK 27.0.1.104', 'JRE 99 EclipseAdoptium.Temurin.99.JRE 99.0.1.1')
    Assert-True ((Get-DotfilesLatestWingetPackage -Family Java -Catalog $catalog) -eq 'EclipseAdoptium.Temurin.27.JDK') 'Java nao seleciona JDK estavel.'
    $fakePython = Join-Path $env:LOCALAPPDATA 'Programs/Python/Python313/python.exe'
    New-Item -ItemType Directory -Path (Split-Path $fakePython -Parent) -Force | Out-Null
    [IO.File]::WriteAllText($fakePython, '')
    Assert-True ((Get-DotfilesPython) -eq $fakePython) 'Python confundido com alias da Microsoft Store.'
    $profilePath = Join-Path $testRoot "perfil com espacos ' teste/profile.ps1"
    New-Item -ItemType Directory -Path (Split-Path $profilePath -Parent) -Force | Out-Null
    [IO.File]::WriteAllText($profilePath, '# Meu perfil existente')
    $PROFILE = [pscustomobject]@{ CurrentUserAllHosts = $profilePath }
    & "$windowsRoot/powershell/install.ps1" -SkipModules -SkipFonts
    $firstProfile = [IO.File]::ReadAllText($profilePath)
    Assert-True ($firstProfile.Contains('# Meu perfil existente')) 'Perfil anterior perdido.'
    Assert-True ($firstProfile.Contains('profile.ps1')) 'Loader ausente.'
    & "$windowsRoot/powershell/install.ps1" -SkipModules -SkipFonts
    Assert-True ([IO.File]::ReadAllText($profilePath) -ceq $firstProfile) 'Reinstalacao alterou perfil.'
    $backups = @(Get-ChildItem -LiteralPath "$env:LOCALAPPDATA/dotfiles/backups" -Recurse -File)
    Assert-True ($backups.Count -eq 1) 'Backup ausente ou repetido.'
    Assert-True ([IO.File]::ReadAllText($backups[0].FullName) -ceq '# Meu perfil existente') 'Backup incorreto.'

    & "$windowsRoot/terminal/install.ps1"
    $wallpaper = Join-Path $env:LOCALAPPDATA 'dotfiles/terminal/wallpaper.gif'
    Assert-True ((Get-FileHash -LiteralPath $wallpaper).Hash -eq (Get-FileHash "$windowsRoot/assets/wallpaper.gif").Hash) 'GIF incorreto.'
    [IO.File]::WriteAllText($wallpaper, 'imagem pessoal')
    & "$windowsRoot/terminal/install.ps1"
    Assert-True ([IO.File]::ReadAllText($wallpaper) -ceq 'imagem pessoal') 'Imagem pessoal substituida.'
    $fragment = Get-Content "$env:LOCALAPPDATA/Microsoft/Windows Terminal/Fragments/Dotfiles/profile.json" -Raw | ConvertFrom-Json
    Assert-True ($fragment.profiles[0].backgroundImage.EndsWith('wallpaper.gif')) 'Perfil nao usa GIF.'

    # Simule somente a CLI do editor. Nada e instalado no VS Code real.
    $fakeBin = Join-Path $testRoot 'fake bin'
    New-Item -ItemType Directory -Path $fakeBin | Out-Null
    [IO.File]::WriteAllText((Join-Path $fakeBin 'code.cmd'), "@echo off`r`nexit /b 0`r`n")
    $env:PATH = "$fakeBin;$env:PATH"
    $editorTarget = Join-Path $env:APPDATA 'Code/User/settings.json'
    Write-DotfilesConfig $editorTarget '{ "personal": true }'
    & "$windowsRoot/vscode/install.ps1"
    $editorSettings = Get-Content -LiteralPath $editorTarget -Raw | ConvertFrom-Json -AsHashtable
    Assert-True (-not $editorSettings.ContainsKey('C_Cpp.default.compilerPath')) 'Caminho do Mac mantido.'
    Assert-True ($editorSettings['terminal.integrated.defaultProfile.windows'] -eq 'PowerShell') 'Terminal errado no VS Code.'
    Assert-True ($editorSettings['workbench.colorTheme'] -eq 'Andromeda') 'Preferencias compartilhadas perdidas.'
    Assert-True ($editorSettings['personal'] -eq $true) 'Preferencia pessoal perdida.'
    $before = [IO.File]::ReadAllText($editorTarget)
    & "$windowsRoot/vscode/install.ps1"
    Assert-True ([IO.File]::ReadAllText($editorTarget) -ceq $before) 'VS Code nao e idempotente.'

    $env:DOTFILES_PROJECTS_DIR = Join-Path $testRoot 'projetos com espacos'
    $env:DOTFILES_WORDLISTS_DIR = ''
    New-Item -ItemType Directory -Path "$env:DOTFILES_PROJECTS_DIR/projeto com espacos" -Force | Out-Null
    . "$windowsRoot/powershell/paths.ps1"
    . "$windowsRoot/powershell/functions.ps1"
    Assert-True ($wordlists -eq (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Hacking/wordlists')) 'Wordlists fora da raiz Hacking.'
    Assert-True (@(coding).Count -eq 1) 'coding nao listou projetos.'
    $completion = TabExpansion2 'coding projeto' 14
    Assert-True ($completion.CompletionMatches.CompletionText -contains "'projeto com espacos'") 'Autocomplete nao protege espacos.'
    Set-Location -LiteralPath $testRoot
    mkcd "nova pasta ' teste"
    Assert-True ((Get-Location).Path -eq (Join-Path $testRoot "nova pasta ' teste")) 'mkcd nao suporta espacos/apostrofos.'
    $hostsFile = Join-Path $env:SystemRoot 'System32/drivers/etc/hosts'
    $hostsBefore = (Get-FileHash -LiteralPath $hostsFile).Hash
    add-host 127.0.0.1 dotfiles.test -WhatIf
    Assert-True ((Get-FileHash -LiteralPath $hostsFile).Hash -eq $hostsBefore) 'WhatIf alterou hosts.'
    $backupsBefore = @(Get-ChildItem -LiteralPath "$env:LOCALAPPDATA/dotfiles/backups" -Recurse -File).Count
    & "$windowsRoot/install.ps1" -WhatIf
    & "$windowsRoot/update.ps1" -WhatIf
    Assert-True (@(Get-ChildItem -LiteralPath "$env:LOCALAPPDATA/dotfiles/backups" -Recurse -File).Count -eq $backupsBefore) 'WhatIf criou backups.'
    Write-Host 'OK: sintaxe, JSON, backups, reinstalacao, GIF, VS Code, caminhos e WhatIf.'
} finally {
    Set-Location -LiteralPath $previousLocation.Path
    $env:LOCALAPPDATA = $previousLocalAppData
    $env:APPDATA = $previousAppData
    $env:PATH = $previousPath
    $env:DOTFILES_PROJECTS_DIR = $previousProjects
    $env:DOTFILES_WORDLISTS_DIR = $previousWordlists
    $PROFILE = $previousProfile
    # Remova exclusivamente o diretorio temporario criado por este teste.
    $resolvedTestRoot = [IO.Path]::GetFullPath($testRoot)
    $expectedParent = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd('\')
    if ((Split-Path $resolvedTestRoot -Parent) -eq $expectedParent -and (Split-Path $resolvedTestRoot -Leaf).StartsWith('dotfiles-tests-')) {
        Remove-Item -LiteralPath $resolvedTestRoot -Recurse -Force
    }
}
