. ./mocksupd.ps1
Set-Location runm; Remove-Item -Recurse -Force snapshots, logs -ErrorAction SilentlyContinue
$clean = { param($f) Get-Content $f | % { $_ -replace '\x1b\[[0-9;]*m','' -replace '^\[\d\d:\d\d:\d\d\] \[[^\]]+\] ','' } }
function global:Read-Host { 'I CONFIRM CHANGE' }
"== 1. DRY RUN"; $n=$Log.Count; & ./Update-TeamsPhone.ps1 -SkipConnect *> ../u1.txt; "changes=$($Log.Count-$n)"; & $clean ../u1.txt | Select-String 'PLAN|SKIP|FAIL|WARN' | % { "  $_" }
"== 2. EXECUTE"; $n=$Log.Count; & ./Update-TeamsPhone.ps1 -SkipConnect -Execute *> ../u2.txt; "exit=$LASTEXITCODE"; $Log | Select -Skip $n | % { "  $_" }; & $clean ../u2.txt | Select-String 'FAIL' | % { "  $_" }
"== 3. RE-RUN DRY (should match)"; & ./Update-TeamsPhone.ps1 -SkipConnect *> ../u3.txt; & $clean ../u3.txt | Select-String 'PLAN|matches' | % { "  $_" }
"== 4. UNDO"; $run=(Get-ChildItem snapshots | Sort-Object Name)[1].Name; $n=$Log.Count; & ./Update-TeamsPhone.ps1 -SkipConnect -Undo $run -Execute *> ../u4.txt; "exit=$LASTEXITCODE ($run)"; $Log | Select -Skip $n | % { "  $_" }; & $clean ../u4.txt | Select-String 'FAIL' | % { "  $_" }
"   after undo: greeting='$(@($AA.DefaultCallFlow.Greetings)[0].TextToSpeechPrompt)' assoc=$(@($AA.CallHandlingAssociations).Count) salesUsers=$(@($CQ['Sales'].Users) -join ',') salesTimeout=$($CQ['Sales'].TimeoutThreshold) authAA=$(@($AA.AuthorizedUsers).Count)"
"== 5. CLOSED TODAY + REOPEN"; $n=$Log.Count; & ./Update-TeamsPhone.ps1 -SkipConnect -ClosedToday -ClosedMessage 'Snow day' -Execute *> ../u5.txt; "exit=$LASTEXITCODE assoc=$(@($AA.CallHandlingAssociations).Count) types=$(@($AA.CallHandlingAssociations.Type) -join ',')"
& ./Update-TeamsPhone.ps1 -SkipConnect -Reopen -Execute *> ../u6.txt; "reopen exit=$LASTEXITCODE assoc=$(@($AA.CallHandlingAssociations).Count)"
& ./Update-TeamsPhone.ps1 -SkipConnect -Reopen *> ../u7.txt; & $clean ../u7.txt | Select-String 'not set to closed' | % { "  $_" }
"== 6. RECORDED GREETING"; [IO.File]::WriteAllBytes((Join-Path (Get-Location) 'welcome.mp3'), [byte[]](1..100)); $n=$Log.Count
& ./Update-TeamsPhone.ps1 -SkipConnect -Greeting Business -AudioFile .\welcome.mp3 -Execute *> ../u8.txt; "exit=$LASTEXITCODE type=$(@($AA.DefaultCallFlow.Greetings)[0].ActiveType)"; $Log | Select -Skip $n | % { "  $_" }
"== 7. MISSING AUDIO"; & ./Update-TeamsPhone.ps1 -SkipConnect -Greeting Business -AudioFile .\nope.mp3 -Execute *> ../u9.txt; "exit=$LASTEXITCODE"; & $clean ../u9.txt | Select-String 'FAIL' | % { "  $_" }
