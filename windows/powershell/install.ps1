#Requires -Version 7.2
param([switch]$SkipModules, [switch]$SkipFonts)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/../common.ps1"
if (-not $SkipModules) {
    foreach ($module in @('PSReadLine')) {
        $available = Get-Module -ListAvailable $module | Sort-Object Version -Descending | Select-Object -First 1
        $latest = Find-Module $module -Repository PSGallery
        if (-not $available -or $available.Version -lt $latest.Version) {
            Install-Module $module -Repository PSGallery -Scope CurrentUser -Force -AllowClobber
        }
    }
}
if (-not $SkipFonts) {
    if (-not (Get-Command oh-my-posh -ErrorAction SilentlyContinue)) {
        throw 'Oh My Posh nao encontrado. Instale os pacotes primeiro ou use -SkipFonts.'
    }
    Invoke-DotfilesCommand oh-my-posh @('font', 'install', 'Hack', '--plain')
}
# Loader aponta para o checkout sem exigir symlink/Modo de Desenvolvedor.
$entry = (Join-Path $PSScriptRoot 'profile.ps1').Replace("'", "''")
$loader = ". '$entry'"
$start = '# >>> dotfiles windows >>>'
$end = '# <<< dotfiles windows <<<'
$target = $PROFILE.CurrentUserAllHosts
$content = if (Test-Path -LiteralPath $target) { [IO.File]::ReadAllText($target) } else { '' }
$block = "$start`r`n$loader`r`n$end"
$pattern = '(?ms)^' + [regex]::Escape($start) + '\r?\n.*?^' + [regex]::Escape($end)
if ($content.Contains($start) -or $content.Contains($end)) {
    if (-not [regex]::IsMatch($content, $pattern)) { throw "Bloco dotfiles incompleto em $target" }
    $content = [regex]::Replace($content, $pattern, [System.Text.RegularExpressions.MatchEvaluator]{ param($match) $block })
} else {
    $content = $content.TrimEnd() + "`r`n$block`r`n"
}
Write-DotfilesConfig $target $content
