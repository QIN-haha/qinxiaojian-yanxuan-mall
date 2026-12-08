$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

$tomcat = if ($env:TOMCAT_HOME) {
    $env:TOMCAT_HOME
} elseif (Test-Path -LiteralPath "D:\apache-tomcat-9.0.121") {
    "D:\apache-tomcat-9.0.121"
} else {
    ""
}
$servletJar = Join-Path $tomcat "lib\servlet-api.jar"
$mysqlJar = Join-Path $PSScriptRoot "web\WEB-INF\lib\mysql-connector-j-8.0.33.jar"
$classesDir = Join-Path $PSScriptRoot "web\WEB-INF\classes"
$javaHome = if ($env:JAVA_HOME) {
    $env:JAVA_HOME
} elseif (Test-Path -LiteralPath "D:\java2026\bin\javac.exe") {
    "D:\java2026"
} else {
    ""
}
$javac = if ($javaHome) {
    Join-Path $javaHome "bin\javac.exe"
} else {
    (Get-Command javac.exe -ErrorAction SilentlyContinue).Source
}

if (-not $tomcat -or -not (Test-Path -LiteralPath $servletJar)) {
    Write-Host "[ERROR] Tomcat not found. Set TOMCAT_HOME to a Tomcat 9 directory."
    Write-Host "        Expected servlet-api.jar at: $servletJar"
    exit 1
}
if (-not (Test-Path -LiteralPath $mysqlJar)) {
    Write-Host "[ERROR] MySQL driver not found: $mysqlJar"
    exit 1
}
if (-not $javac -or -not (Test-Path -LiteralPath $javac)) {
    Write-Host "[ERROR] javac not found. Set JAVA_HOME or add JDK 8 bin to PATH."
    exit 1
}

$tempRoot = Join-Path $env:SystemDrive "pdl-build-tmp"
$tempSrc = Join-Path $tempRoot "src"
$tempClasses = Join-Path $tempRoot "classes"
if (Test-Path -LiteralPath $tempRoot) {
    Remove-Item -LiteralPath $tempRoot -Recurse -Force
}
New-Item -ItemType Directory -Path $tempSrc -Force | Out-Null
New-Item -ItemType Directory -Path $tempClasses -Force | Out-Null
Copy-Item -Path (Join-Path $PSScriptRoot "src\*") -Destination $tempSrc -Recurse -Force

$sources = @(Get-ChildItem -LiteralPath $tempSrc -Recurse -Filter "*.java" | ForEach-Object { $_.FullName })
Write-Host "Compiling $($sources.Count) Java sources ..."

$javacArgs = @(
    "-encoding", "UTF-8",
    "-source", "1.8",
    "-target", "1.8",
    "-cp", "$servletJar;$mysqlJar",
    "-d", $tempClasses
) + $sources

& $javac @javacArgs
if ($LASTEXITCODE -ne 0) {
    Write-Host "[FAILED] compile error, see messages above"
    exit 1
}

$comDir = Join-Path $classesDir "com\pdl"
if (Test-Path -LiteralPath $comDir) {
    Remove-Item -LiteralPath $comDir -Recurse -Force
}
New-Item -ItemType Directory -Path $classesDir -Force | Out-Null
Copy-Item -Path (Join-Path $tempClasses "*") -Destination $classesDir -Recurse -Force

$classCount = @(Get-ChildItem -LiteralPath $classesDir -Recurse -Filter "*.class").Count
Write-Host "[OK] compiled $classCount classes to web\WEB-INF\classes"
exit 0
