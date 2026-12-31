[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Push-Location -LiteralPath (Split-Path $PSScriptRoot -Parent)
try {
    $config = ConvertFrom-StringData (Get-Content -LiteralPath gradle.properties -Raw)
    foreach ($key in 'java_version','minecraft_version','loader_version','loom_version','fabric_api_version','junit_version','mod_version') {
        if (!$config[$key]) { throw "Missing $key" }
        Write-Host "$key=$($config[$key])"
    }
    Write-Host "PowerShell $($PSVersionTable.PSVersion)"
    foreach ($exe in 'git','java','javac') {
        Write-Host (Get-Command $exe -CommandType Application | Select-Object -First 1 -ExpandProperty Source)
        $version = & $exe --version
        if ($LASTEXITCODE) { throw "$exe --version failed" }
        Write-Host ($version -join ' ')
        if ($exe -ne 'git' -and ($version -join ' ') -notmatch "\b$($config.java_version)(\.|\s|$)") {
            throw "Wrong $exe major version"
        }
    }
    if (!$env:JAVA_HOME) { throw 'Set JAVA_HOME to the JDK directory' }
    foreach ($exe in 'java','javac') {
        $path = Join-Path $env:JAVA_HOME "bin\$exe.exe"
        $actual = & $path --version
        if ($LASTEXITCODE -or ($actual -join ' ') -notmatch "\b$($config.java_version)(\.|\s|$)") {
            throw "Invalid JAVA_HOME $exe"
        }
    }
    if (!$env:GRADLE_USER_HOME) { $env:GRADLE_USER_HOME = Join-Path $env:LOCALAPPDATA 'IndustrialDev\gradle-26.3' }
    foreach ($dir in $HOME,$env:GRADLE_USER_HOME) {
        Write-Host "Checking $dir"
        [void][IO.Directory]::CreateDirectory($dir)
        $probe = Join-Path $dir ([IO.Path]::GetRandomFileName())
        [IO.File]::Open($probe, 'CreateNew').Dispose()
        Remove-Item -LiteralPath $probe
    }
    foreach ($file in 'gradlew','gradlew.bat','gradle/wrapper/gradle-wrapper.jar','gradle/wrapper/gradle-wrapper.properties') {
        if (!(Get-Item -LiteralPath $file).Length) { throw "Empty $file" }
    }
    if ((Get-FileHash gradle/wrapper/gradle-wrapper.jar -Algorithm SHA256).Hash -ne
        '497c8c2a7e5031f6aa847f88104aa80a93532ec32ee17bdb8d1d2f67a194a9c7') { throw 'Wrong Wrapper JAR hash' }
    $props = Get-Content gradle/wrapper/gradle-wrapper.properties
    if ($props -notcontains 'distributionUrl=https\://services.gradle.org/distributions/gradle-9.6.0-bin.zip' -or
        $props -notcontains 'distributionSha256Sum=bbaeb2fef8710818cf0e261201dab964c572f92b942812df0c3620d62a529a01' -or
        $props -notcontains 'validateDistributionUrl=true') { throw 'Unexpected Gradle distribution settings' }
    $info = & .\gradlew.bat --version
    $code = $LASTEXITCODE
    Write-Host ($info -join [Environment]::NewLine)
    if ($code -or $info -notcontains 'Gradle 9.6.0' -or !($info -match "^Launcher JVM:\s+$($config.java_version)\.")) {
        throw 'Gradle or launcher JVM mismatch'
    }
    & .\gradlew.bat checkJvm
    if ($LASTEXITCODE) { throw 'Cannot confirm Gradle JVM' }
    Write-Host 'PASS doctor'
} finally {
    Pop-Location
}
