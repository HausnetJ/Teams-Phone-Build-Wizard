. ./mocksupd.ps1; Set-Location runm; Remove-Item -Recurse -Force snapshots, logs -ErrorAction SilentlyContinue; function global:Read-Host { 'I CONFIRM CHANGE' }
$c = { param($f) Get-Content $f | % { $_ -replace '\x1b\[[0-9;]*m','' -replace '^\[\d\d:\d\d:\d\d\] \[[^\]]+\] ','' } }
"== DRY"; & ./Update-TeamsPhone.ps1 -SkipConnect -Area MenuKeys,Greetings *> ../m1.txt; & $c ../m1.txt | Select-String 'menu|Menu' | % { "  $_" }
"== EXECUTE"; & ./Update-TeamsPhone.ps1 -SkipConnect -Area MenuKeys,Greetings -Execute *> ../m2.txt; "exit=$LASTEXITCODE"; & $c ../m2.txt | Select-String 'FAIL' | % { "  $_" }
"  live keys: $(@($AA.DefaultCallFlow.Menu.MenuOptions | % { "$($_.DtmfResponse)=$($_.CallTarget.Type):$($_.CallTarget.Id)$(if ($_.CallTarget.EnableTranscription) {'(t)'})" }) -join ', ')"
"== RE-DRY"; & ./Update-TeamsPhone.ps1 -SkipConnect -Area MenuKeys *> ../m3.txt; & $c ../m3.txt | Select-String 'SKIP|PLAN' | % { "  $_" }
"== UNDO"; $run=(Get-ChildItem snapshots | Sort-Object Name)[1].Name; & ./Update-TeamsPhone.ps1 -SkipConnect -Undo $run -Execute *> ../m4.txt; "exit=$LASTEXITCODE"; & $c ../m4.txt | Select-String 'FAIL' | % { "  $_" }
"  live keys: $(@($AA.DefaultCallFlow.Menu.MenuOptions | % { "$($_.DtmfResponse)=$($_.Action):$($_.CallTarget.Id)" }) -join ', ')"
