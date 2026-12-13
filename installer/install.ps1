$ErrorActionPreference = "Stop"
$EvonHome = if ($env:EVON_HOME) { $env:EVON_HOME } else { "$env:USERPROFILE\.evon" }
$RepoUrl = "https://github.com/ozzhugoramirez/Evon/releases/latest/download"

Write-Host "=== Instalador Oficial de Evon (Windows x64) ==="
$Version = (Invoke-RestMethod -Uri "$RepoUrl/latest.txt").Trim()
$PkgName = "evon-$Version-windows-amd64"
$TmpZip = "$env:TEMP\$PkgName.zip"
$TmpDir = "$env:TEMP\$PkgName-extract"

Write-Host "[1/4] Descargando Evon v$Version..."
Invoke-WebRequest -Uri "$RepoUrl/$PkgName.zip" -OutFile $TmpZip

Write-Host "[2/4] Instalando en $EvonHome..."
if (Test-Path $TmpDir) { Remove-Item -Recurse -Force $TmpDir }
Expand-Archive -Path $TmpZip -DestinationPath $TmpDir

New-Item -ItemType Directory -Force -Path "$EvonHome\bin", "$EvonHome\lib\std", "$EvonHome\lib\.std_backup", "$EvonHome\lib\pkg" | Out-Null
Copy-Item "$TmpDir\$PkgName\bin\evon.exe" "$EvonHome\bin\evon.exe" -Force
Copy-Item "$TmpDir\$PkgName\lib\std\*" "$EvonHome\lib\std\" -Recurse -Force
Copy-Item "$TmpDir\$PkgName\lib\std\*" "$EvonHome\lib\.std_backup\" -Recurse -Force
Copy-Item "$TmpDir\$PkgName\lib\std.lock" "$EvonHome\lib\std.lock" -Force
Set-Content -Path "$EvonHome\VERSION" -Value $Version

Write-Host "[3/4] Protegiendo libreria estandar en solo lectura..."
Get-ChildItem -Path "$EvonHome\lib\std" -Recurse | ForEach-Object { $_.IsReadOnly = $true }

Write-Host "[4/4] Agregando $EvonHome\bin al PATH del usuario..."
$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($UserPath -notlike "*$EvonHome\bin*") {
    [Environment]::SetEnvironmentVariable("Path", "$UserPath;$EvonHome\bin", "User")
}

Remove-Item -Force $TmpZip
Remove-Item -Recurse -Force $TmpDir
Write-Host "[OK] Evon v$Version instalado. Abre una nueva terminal y ejecuta: evon --version"
