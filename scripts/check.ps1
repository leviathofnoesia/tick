# What `tick` runs before it pushes this repo.
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true

$pinned = "$env:LOCALAPPDATA\Blood\toolchains\v0.0.22\bin\blood.exe"
$blood = if (Test-Path $pinned) { $pinned } else { 'blood' }

& $blood check
& $blood lint
& $blood test
& $blood build tick.main -o tick.exe

Set-Location film
& $blood check
