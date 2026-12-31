[CmdletBinding()]
param(
    [ValidateSet('Clean','Performance','Technical','Full','Server')]
    [string]$ProfileName = 'Clean',
    [string]$DownloadCache = (Join-Path $env:LOCALAPPDATA 'IndustrialDev\phase0-263\downloads')
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$cfg = ConvertFrom-StringData (Get-Content -LiteralPath (Join-Path $root 'gradle.properties') -Raw)
$profiles = Join-Path $root 'verification\profiles'
$lock = Get-Content -LiteralPath "$profiles\mods.lock.json" -Encoding UTF8 -Raw | ConvertFrom-Json
$groups = Get-Content -LiteralPath "$profiles\groups.json" -Encoding UTF8 -Raw | ConvertFrom-Json
if ($lock.minecraft -ne $cfg.minecraft_version -or $lock.loader -ne $cfg.loader_version -or
    $lock.artifacts[0].version -ne $cfg.fabric_api_version) { throw 'Profile lock mismatch' }
$instance = Join-Path $env:LOCALAPPDATA "IndustrialDev\phase0-263\instances\Fabric-$($lock.minecraft)-$ProfileName"
$binary = Get-Item -LiteralPath "$root\modules\core\build\libs\industrial_core-$($cfg.mod_version).jar"
[void][IO.Directory]::CreateDirectory($DownloadCache)
function Install-CheckedFile([string]$SourceFile, [string]$Folder) {
    $dir = Join-Path $instance $Folder
    [void][IO.Directory]::CreateDirectory($dir)
    $target = Join-Path $dir (Split-Path $SourceFile -Leaf)
    if (Test-Path -LiteralPath $target) {
        if ((Get-FileHash -LiteralPath $SourceFile).Hash -ne (Get-FileHash -LiteralPath $target).Hash) {
            throw "Existing file differs, move it aside first: $target"
        }
    } else { [IO.File]::Copy($SourceFile, $target) }
    Write-Host "Verified $target"
}
$expected = @($binary.Name)
foreach ($slug in @('fabric-api') + $groups.$ProfileName) {
    $items = @($lock.artifacts | Where-Object slug -eq $slug)
    if ($items.Count -ne 1) { throw "Missing or ambiguous slug $slug" }
    $item = $items[0]
    if ($item.url -notlike 'https://cdn.modrinth.com/data/*' -or
        $item.filename -ne [IO.Path]::GetFileName($item.filename) -or
        $item.folder -notin 'mods','resourcepacks','shaderpacks') { throw "Invalid lock entry $slug" }
    $file = Join-Path $DownloadCache $item.filename
    if (!(Test-Path -LiteralPath $file)) {
        $tmp = Join-Path $DownloadCache ([IO.Path]::GetRandomFileName())
        try {
            Invoke-WebRequest -UseBasicParsing -Uri $item.url -OutFile $tmp
            if ((Get-FileHash -LiteralPath $tmp -Algorithm SHA512).Hash -ne $item.sha512) { throw "Download mismatch $slug" }
            [IO.File]::Move($tmp, $file)
        } finally {
            if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp }
        }
    }
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA512).Hash -ne $item.sha512) { throw "Cache mismatch $slug" }
    Install-CheckedFile $file $item.folder
    if ($item.folder -eq 'mods') { $expected += $item.filename }
}
Install-CheckedFile $binary.FullName 'mods'
$extra = Get-ChildItem -LiteralPath "$instance\mods" -File -Filter '*.jar' | Where-Object Name -NotIn $expected
if ($extra) { throw "Unexpected JARs: $($extra.Name)" }
if ($ProfileName -eq 'Server') {
    $path = Join-Path $instance 'server.properties'
    if (!(Test-Path -LiteralPath $path)) {
        Set-Content -LiteralPath $path -Encoding ASCII -Value @('server-ip=127.0.0.1','server-port=25584','level-name=industrial-release','online-mode=true')
    }
    $lines = Get-Content -LiteralPath $path
    foreach ($required in 'server-ip=127.0.0.1','server-port=25584','level-name=industrial-release','online-mode=true') {
        if ($lines -notcontains $required) { throw "Check $path for $required" }
    }
}
Write-Host "PASS files only | $instance"
