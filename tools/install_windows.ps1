# ReDawn — Windows User-Space Installer (No Admin UAC Required)
# Installs ReDawn into %LOCALAPPDATA%\ReDawn so built-in online auto-updates
# can replace binaries smoothly without needing Administrator elevation, and
# creates Start Menu + Desktop shortcuts with ReDawn's native icon.

param(
  [string]$SourceDir = "$PSScriptRoot\..\build\windows\x64\runner\Release",
  [string]$InstallDir = "$env:LOCALAPPDATA\ReDawn"
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path (Join-Path $SourceDir "redawn.exe"))) {
  throw "Không tìm thấy redawn.exe tại $SourceDir. Hãy chạy 'flutter build windows --release' trước."
}

# Close any currently running installed ReDawn instance cleanly before updating
Get-Process -Name "redawn" -ErrorAction SilentlyContinue | ForEach-Object {
  try { $_.CloseMainWindow() | Out-Null } catch {}
}
Start-Sleep -Milliseconds 600
Get-Process -Name "redawn" -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 300

New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
Copy-Item -Path (Join-Path $SourceDir '*') -Destination $InstallDir -Recurse -Force

$exePath = Join-Path $InstallDir "redawn.exe"
$wsh = New-Object -ComObject WScript.Shell

# 1. Start Menu Shortcut
$startMenuDir = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs"
$startShortcutPath = Join-Path $startMenuDir "ReDawn.lnk"
$scStart = $wsh.CreateShortcut($startShortcutPath)
$scStart.TargetPath = $exePath
$scStart.WorkingDirectory = $InstallDir
$scStart.IconLocation = "$exePath,0"
$scStart.Description = "ReDawn — Bạn đồng hành, Báo thức & Đài phát thanh"
$scStart.Save()

# 2. Desktop Shortcut
$desktopDir = [Environment]::GetFolderPath("Desktop")
$desktopShortcutPath = Join-Path $desktopDir "ReDawn.lnk"
$scDesk = $wsh.CreateShortcut($desktopShortcutPath)
$scDesk.TargetPath = $exePath
$scDesk.WorkingDirectory = $InstallDir
$scDesk.IconLocation = "$exePath,0"
$scDesk.Description = "ReDawn — Bạn đồng hành, Báo thức & Đài phát thanh"
$scDesk.Save()

Write-Host "INSTALLED_OK=$exePath"
Write-Host "START_MENU=$startShortcutPath"
Write-Host "DESKTOP=$desktopShortcutPath"
