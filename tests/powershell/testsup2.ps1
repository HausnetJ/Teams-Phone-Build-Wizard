$global:NoHistoryCmd = $true
. ./mockssup.ps1
Set-Location runs; Remove-Item -Recurse -Force snapshots, logs -ErrorAction SilentlyContinue
& ./Update-TeamsPhone.ps1 -SkipConnect -Area CallHistory *> ../s6.txt; "exit=$LASTEXITCODE"
Get-Content ../s6.txt | % { $_ -replace '\x1b\[[0-9;]*m','' } | Select-String 'FAIL' | % { "  $_" }
