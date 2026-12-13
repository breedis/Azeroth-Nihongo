# Runs the tests in Lua 5.1 in Docker (the host has no Lua):
#   powershell -ExecutionPolicy Bypass -File tests\run.ps1
$root = Split-Path $PSScriptRoot -Parent
# Start Docker Desktop if it is not running.
docker info *> $null
if ($LASTEXITCODE -ne 0) {
  Start-Process "C:\Program Files\Docker\Docker\Docker Desktop.exe"
  for ($i = 0; $i -lt 60; $i++) { Start-Sleep 3; docker info *> $null; if ($LASTEXITCODE -eq 0) { break } }
}
$failed = 0
foreach ($t in Get-ChildItem (Join-Path $PSScriptRoot 'test_*.lua')) {
  $out = docker run --rm -v "${root}:/a" nickblah/lua:5.1 lua -e "ADDON_DIR='/a/'; TEST_DIR='/a/tests/'" "/a/tests/$($t.Name)" 2>&1
  if ($LASTEXITCODE -ne 0) { $failed++; Write-Output "FAIL $($t.Name)"; Write-Output $out } else { Write-Output ($out | Select-Object -Last 1) }
}
if ($failed) { Write-Output "$failed failed"; exit 1 } else { Write-Output "all passed" }
