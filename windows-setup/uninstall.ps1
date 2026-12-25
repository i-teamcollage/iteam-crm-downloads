# Removes I-Team CRM for the current Windows user: the app folder, its
# shortcuts, its entry in Settings > Apps, this computer's saved sign-in and
# preferences, and the assistant's AI model (2.6 GB). The company's data stays on
# the server. Campaigns and lessons that were only ever kept on this computer
# stay in %LOCALAPPDATA%\I-Team CRM\assistant, so installing again finds them.
$ErrorActionPreference = 'SilentlyContinue'

$AppName   = 'I-Team CRM'
$Target    = $PSScriptRoot
$UninstKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\ITeamCRM'

# Only ever touch our own install folder.
if ($Target -notlike "*\Programs\$AppName") { Write-Host 'This is not the installed app; nothing was removed.'; exit 1 }

# The app and the assistant's helper programs.
Get-Process | Where-Object { $_.Path -and $_.Path.StartsWith("$Target\", 'OrdinalIgnoreCase') } | Stop-Process -Force
Start-Sleep -Milliseconds 800

Remove-Item (Join-Path ([Environment]::GetFolderPath('Desktop')) "$AppName.lnk") -Force
Remove-Item (Join-Path ([Environment]::GetFolderPath('Programs')) "$AppName.lnk") -Force
Remove-Item $UninstKey -Recurse -Force
Remove-Item 'HKCU:\Software\Classes\iteamcrm' -Recurse -Force
Remove-Item (Join-Path $env:APPDATA $AppName) -Recurse -Force
Remove-Item (Join-Path $env:LOCALAPPDATA "$AppName\assistant\*.gguf*") -Force
Remove-Item (Join-Path $env:LOCALAPPDATA "$AppName\assistant\recordings") -Recurse -Force

Set-Location $env:TEMP
Remove-Item $Target -Recurse -Force
Write-Host "$AppName has been removed."
Start-Sleep -Seconds 2
