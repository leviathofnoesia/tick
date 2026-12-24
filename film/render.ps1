# Renders the film to film.mp4. Needs Blood 0.0.22 and ffmpeg.
param([string]$Blood = "$env:LOCALAPPDATA\Blood\toolchains\v0.0.22\bin\blood.exe")
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
Set-Location $PSScriptRoot

& $Blood build film.main -o film.exe
.\film.exe sound film.wav

# 41 beats at 96 a minute, 60 frames a second. cmd's pipe carries the 12 GB of frames; PowerShell's is far slower.
$encode = 'ffmpeg -v error -y -f rawvideo -pix_fmt rgba -s 1920x1080 -r 60 -i - -i film.wav ' +
    '-vf scale=out_color_matrix=bt709:out_range=tv,format=yuv420p -colorspace bt709 -color_primaries bt709 -color_trc bt709 ' +
    '-c:v libx264 -threads 8 -preset medium -crf 22 -tune animation -c:a aac -b:a 192k -shortest -movflags +faststart film.mp4'
cmd /c ".\film.exe frames 0 1537 | $encode"
