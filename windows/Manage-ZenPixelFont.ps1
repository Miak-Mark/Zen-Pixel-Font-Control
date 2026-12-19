[CmdletBinding()]
param(
    [ValidateSet('install','fallback','uninstall')][string]$Action,
    [string]$Profile,
    [switch]$Apply
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$utf8 = New-Object System.Text.UTF8Encoding($false, $true)
$id = 'local-zen-pixel-font-control'
$files = @('chrome.css','preferences.json','readme.md','theme.json')
$cb = '/* BEGIN ZEN PIXEL FONT CONTROL CHROME */'
$ce = '/* END ZEN PIXEL FONT CONTROL CHROME */'
$pb = '/* BEGIN ZEN PIXEL FONT CONTROL ' + [char]0x2014 + ' managed block */'
$pe = '/* END ZEN PIXEL FONT CONTROL ' + [char]0x2014 + ' managed block */'

function Read-Text($Path, [switch]$PreserveBom) {
    if ($PreserveBom -and [IO.File]::Exists($Path)) { return $utf8.GetString([IO.File]::ReadAllBytes($Path)) }
    if ([IO.File]::Exists($Path)) { return [IO.File]::ReadAllText($Path, $utf8) }
    return ''
}

function Guard-Path($Path) {
    $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
    if ($null -ne $item -and ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw "Link or junction not supported: $Path"
    }
}

function Guard-Tree($Path) {
    Guard-Path $Path
    foreach ($child in Get-ChildItem -LiteralPath $Path -Force) {
        Guard-Path $child.FullName
        if ($child.PSIsContainer) { Guard-Tree $child.FullName }
    }
}

function Write-Atomic($Path, $Value) {
    $folder = [IO.Path]::GetDirectoryName($Path)
    [void][IO.Directory]::CreateDirectory($folder)
    $tmp = Join-Path $folder ('.zpf-' + [guid]::NewGuid().ToString('N') + '.tmp')
    try {
        [IO.File]::WriteAllText($tmp, $Value, $utf8)
        if ([IO.File]::Exists($Path)) {
            $previous = $tmp + '.previous'
            [IO.File]::Replace($tmp, $Path, $previous)
            [IO.File]::Delete($previous)
        }
        else { [IO.File]::Move($tmp, $Path) }
    } finally { if ([IO.File]::Exists($tmp)) { [IO.File]::Delete($tmp) } }
}

function Strip-Block([string]$Text, [string]$Begin, [string]$End) {
    $i = $Text.IndexOf($Begin, [StringComparison]::Ordinal)
    $j = $Text.IndexOf($End, [StringComparison]::Ordinal)
    if ($i -eq -1 -and $j -eq -1) { return $Text }
    if ($i -lt 0 -or $j -lt ($i + $Begin.Length) -or
        $Text.IndexOf($Begin, $i + $Begin.Length, [StringComparison]::Ordinal) -ge 0 -or
        $Text.IndexOf($End, $j + $End.Length, [StringComparison]::Ordinal) -ge 0) {
        throw 'Inconsistent CSS markers. No files modified.'
    }
    $j += $End.Length
    if ($Text.Substring($j).StartsWith(([string][char]13 + [char]10))) { $j += 2 }
    elseif ($Text.Substring($j).StartsWith(([string][char]10))) { $j++ }
    return $Text.Substring(0,$i) + $Text.Substring($j)
}

function Add-Block([string]$Text, [string]$Block) {
    if ($Text -and !$Text.EndsWith(([string][char]10))) { $Text += ([string][char]10) }
    return $Text + $Block
}

function Read-JsonObject([string]$Text) {
    if (!$Text.TrimStart().StartsWith('{')) { throw 'Expected a JSON object.' }
    if ($PSVersionTable.PSEdition -eq 'Desktop') { return ,$serializer.DeserializeObject($Text) }
    return ,(ConvertFrom-Json -InputObject $Text -AsHashtable)
}

$backup = $null
try {
    if (!$Action) {
        Write-Host '1. Install / Instalar'
        Write-Host '2. CSS fallback / Alternativa CSS'
        Write-Host '3. Uninstall / Desinstalar'
        switch ((Read-Host 'Option / Opcao (1-3)')) {
            '1' { $Action = 'install' }
            '2' { $Action = 'fallback' }
            '3' { $Action = 'uninstall' }
            default { throw 'Cancelled / Cancelado.' }
        }
        $menu = $true
    } else { $menu = $false }
    if (!$Profile) { $Profile = Read-Host 'Profile folder / Pasta do perfil (from about:support)' }
    if (!$Profile) { throw 'No profile selected.' }
    $root = [IO.Path]::GetFullPath($Profile.Trim().Trim('"'))
    if (![IO.File]::Exists((Join-Path $root 'prefs.js'))) { throw 'Missing prefs.js: choose the profile folder shown in about:support.' }
    $ancestor = [IO.DirectoryInfo]::new($root)
    while ($null -ne $ancestor) { Guard-Path $ancestor.FullName; $ancestor = $ancestor.Parent }
    $reg = Join-Path $root 'zen-themes.json'
    $chrome = Join-Path $root 'chrome'
    $themes = Join-Path $chrome 'zen-themes'
    $target = Join-Path $themes $id
    $content = Join-Path $chrome 'userContent.css'
    $userChrome = Join-Path $chrome 'userChrome.css'
    foreach ($p in @($reg,$chrome,$themes,$target,$content,$userChrome)) { Guard-Path $p }
    if ([IO.Directory]::Exists($target)) { Guard-Tree $target }
    foreach ($p in @($reg,$content,$userChrome)) {
        if ([IO.Directory]::Exists($p)) { throw "Expected a file: $p" }
    }
    foreach ($p in @($chrome,$themes,$target)) {
        if ([IO.File]::Exists($p)) { throw "Expected a folder: $p" }
    }

    if ($PSVersionTable.PSEdition -eq 'Desktop') {
        Add-Type -AssemblyName System.Web.Extensions
        $serializer = New-Object System.Web.Script.Serialization.JavaScriptSerializer
        $serializer.MaxJsonLength = [int]::MaxValue
    }
    $prior = Read-Text $reg
    if (!$prior) { $prior = '{}' }
    $mods = Read-JsonObject $prior
    if ($mods -isnot [Collections.IDictionary]) { throw 'Invalid zen-themes.json.' }
    $ours = $mods.ContainsKey($id)
    if ($ours -and ($mods[$id] -isnot [Collections.IDictionary] -or $mods[$id]['name'] -cne 'Zen Pixel Font Control')) { throw 'Local mod ID is already in use.' }
    if ([IO.Directory]::Exists($target) -and !$ours -and $Action -ne 'fallback') { throw 'Local folder exists without its registry entry. No files modified.' }
    if ($Action -ne 'uninstall') {
        foreach ($key in $mods.Keys) {
            $mod = $mods[$key]
            if ($mod -is [Collections.IDictionary] -and
                ($key -ceq 'd23733fa-983e-4680-8869-bf5b292d4fe6' -or $mod['name'] -ceq 'Customize Font Size') -and
                (!$mod.ContainsKey('enabled') -or $mod['enabled'])) {
                throw 'Disable Customize Font Size in Zen, then fully close Zen.'
            }
        }
    }
    $source = Split-Path -Parent $PSScriptRoot
    $oldContent = Read-Text $content -PreserveBom
    $oldChrome = Read-Text $userChrome -PreserveBom
    $newContent = Strip-Block $oldContent $pb $pe
    $newChrome = Strip-Block $oldChrome $cb $ce
    if ($Action -ne 'uninstall') {
        $internal = Read-Text (Join-Path $source 'internal-pages.css')
        if (!$internal.Contains($pb) -or !$internal.Contains($pe)) { throw 'Package is incomplete: internal-pages.css.' }
        $newContent = Add-Block $newContent $internal
    }
    if ($Action -eq 'install') {
        $modSource = Join-Path $source 'mod'
        $payload = @{}
        foreach ($name in $files) {
            $payload[$name] = Read-Text (Join-Path $modSource $name)
            if (!$payload[$name]) { throw "Package file missing or empty: mod/$name" }
            if ([IO.Directory]::Exists((Join-Path $target $name))) { throw "Expected a file in the mod folder: $name" }
        }
        $mods[$id] = Read-JsonObject $payload['theme.json']
    } elseif ($Action -eq 'fallback') {
        if ($ours) { $mods[$id]['enabled'] = $false }
        $fallback = Read-Text (Join-Path $source 'fallback-chrome.css')
        if (!$fallback) { throw 'Package is incomplete: fallback-chrome.css.' }
        $newChrome = Add-Block $newChrome ($cb + ([string][char]10) + $fallback + ([string][char]10) + $ce + ([string][char]10))
    } elseif ($ours) { $mods.Remove($id) | Out-Null }
    if ($PSVersionTable.PSEdition -eq 'Desktop') { $registryValue = $serializer.Serialize($mods) }
    else { $registryValue = ConvertTo-Json -InputObject $mods -Depth 100 -WarningAction Stop }
    Write-Host "Profile / Perfil: $root"
    Write-Host "Action / Acao: $Action"

    if (!$Apply -and $menu) { $Apply = (Read-Host 'Type YES to apply / Digite SIM para aplicar') -in @('YES','SIM') }
    if (!$Apply) { Write-Host 'Dry run; no changes / Nenhuma alteracao.'; exit 0 }

    if (Get-Process -Name zen,zen-bin,zen-browser,zen-browser-bin -ErrorAction SilentlyContinue) {
        throw 'Close all Zen processes before applying / Feche o Zen por completo.'
    }
    $backup = Join-Path $root ('zpf-backup-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + [guid]::NewGuid().ToString('N').Substring(0,8))
    [void][IO.Directory]::CreateDirectory($backup)
    foreach ($p in @($reg,$content,$userChrome)) {
        if ([IO.File]::Exists($p)) { Copy-Item -LiteralPath $p -Destination $backup }
    }
    if ([IO.Directory]::Exists($target)) {
        Copy-Item -LiteralPath $target -Destination (Join-Path $backup 'mod-local') -Recurse -Force
    }
    if ($Action -eq 'install') {
        foreach ($name in $files) { Write-Atomic (Join-Path $target $name) $payload[$name] }
    }
    if ($Action -eq 'install' -or $ours) { Write-Atomic $reg ($registryValue + ([string][char]10)) }
    if ($newContent -cne $oldContent) { Write-Atomic $content $newContent }
    if ($newChrome -cne $oldChrome) { Write-Atomic $userChrome $newChrome }
    if ($Action -eq 'uninstall' -and [IO.Directory]::Exists($target)) {
        [IO.Directory]::Move($target, (Join-Path $backup 'mod-desativado'))
    }
    Write-Host "Done / Concluido. Backup: $backup"
    exit 0
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    if ($backup) { [Console]::Error.WriteLine("Backup location / Local do backup: $backup") }
    exit 1
}
