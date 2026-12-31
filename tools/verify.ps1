[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Push-Location -LiteralPath (Split-Path $PSScriptRoot -Parent)
try {
    & (Join-Path $PSScriptRoot 'doctor.ps1')
    & .\gradlew.bat projects :modules:core:tasks --all
    if ($LASTEXITCODE) { throw 'Project configuration failed' }
    & .\gradlew.bat clean build --stacktrace
    if ($LASTEXITCODE) { throw 'Build failed' }
    & .\gradlew.bat :modules:core:test --rerun-tasks
    if ($LASTEXITCODE) { throw 'Core tests failed' }
    $executed = 0
    foreach ($file in Get-ChildItem 'modules/core/build/test-results/test' -Filter 'TEST-*.xml' -File) {
        [xml]$report = Get-Content -LiteralPath $file.FullName -Encoding UTF8 -Raw
        $suite = $report.testsuite
        if ([int]$suite.failures -or [int]$suite.errors) { throw "Failed suite $($suite.name)" }
        $executed += [int]$suite.tests - [int]$suite.skipped
    }
    if ($executed -lt 1) { throw 'No executed Core tests' }
    $cfg = ConvertFrom-StringData (Get-Content gradle.properties -Raw)
    $jar = Get-Item -LiteralPath "modules/core/build/libs/industrial_core-$($cfg.mod_version).jar"
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip = [IO.Compression.ZipFile]::OpenRead($jar.FullName)
    try {
        $reader = [IO.StreamReader]::new($zip.GetEntry('fabric.mod.json').Open())
        try { $raw = $reader.ReadToEnd() } finally { $reader.Dispose() }
        $mod = $raw | ConvertFrom-Json
        if ($raw.Contains('$'+'{') -or $mod.id -cne 'industrial_core' -or $mod.version -cne $cfg.mod_version -or
            $mod.depends.minecraft -cne "=$($cfg.minecraft_version)" -or $mod.depends.fabricloader -cne ">=$($cfg.loader_version)" -or
            $mod.depends.java -cne ">=$($cfg.java_version)" -or $mod.depends.'fabric-api' -cne ">=$($cfg.fabric_api_version)") {
            throw 'Incorrect packaged metadata'
        }
        foreach ($side in 'main','client') {
            $class = $mod.entrypoints.$side[0].Replace('.', '/') + '.class'
            if (!$zip.GetEntry($class)) { throw "Missing $class" }
        }
        if ($zip.Entries.FullName -match '^(net/minecraft/|com/example/)|\.jar$') { throw 'Unexpected bundled content' }
    } finally { $zip.Dispose() }
    Write-Host "PASS build | tests=$executed | failures=0 | JAR=$($jar.FullName) | SHA256=$((Get-FileHash -LiteralPath $jar.FullName).Hash)"
} catch {
    Write-Host "FAIL verify | $_"
    throw
} finally {
    Pop-Location
}
