. ./mocks.ps1; . ./mockspilot.ps1
Set-Location runp; Remove-Item -Recurse -Force snapshots, logs, pilot-numbers.json, pilot-numbers.csv -ErrorAction SilentlyContinue
$clean = { param($f) Get-Content $f | % { $_ -replace '\x1b\[[0-9;]*m','' -replace '^\[\d\d:\d\d:\d\d\] \[[^\]]+\] ','' } }
function global:Read-Host { 'I CONFIRM CHANGE' }
"===== 1. PILOT DRY RUN"; $n=$T.Log.Count; & ./Get-PilotNumbers.ps1 -SkipConnect -AreaCode 403,587 *> ../p1.txt; "exit=$LASTEXITCODE changes=$($T.Log.Count-$n) mapfile=$(Test-Path pilot-numbers.json)"
& $clean ../p1.txt | Select-String 'PLAN|====|FAIL' | % { "  $_" }
"===== 2. PILOT EXECUTE"; $n=$T.Log.Count; & ./Get-PilotNumbers.ps1 -SkipConnect -Execute -AreaCode 403,587 *> ../p2.txt; "exit=$LASTEXITCODE"
$T.Log | Select-Object -Skip $n | % { "  $_" }
& $clean ../p2.txt | Select-String '^\s*(OK|WARN|FAIL)' | % { "  $_" }
(Get-Content pilot-numbers.json -Raw | ConvertFrom-Json).numbers | % { "  map $($_.real) -> $($_.pilot) [$($_.numberType) $($_.source)] $($_.label)" }
"===== 3. PILOT RE-RUN (idempotent)"; function global:Read-Host { throw 'should not prompt' }; $n=$T.Log.Count; & ./Get-PilotNumbers.ps1 -SkipConnect -Execute -AreaCode 403,587 *> ../p3.txt; "exit=$LASTEXITCODE new changes=$($T.Log.Count-$n)"
function global:Read-Host { 'I CONFIRM CHANGE' }
"===== 4. BUILD -PILOT"; & ./Build-TeamsPhone.ps1 -SkipConnect -Pilot *> ../b0.txt; "dry exit=$LASTEXITCODE"
& $clean ../b0.txt | Select-String 'pilot|left out' | % { "  $_" }
$n=$T.Log.Count; & ./Build-TeamsPhone.ps1 -SkipConnect -Pilot -Execute *> ../b1.txt; "exec exit=$LASTEXITCODE"
$T.Log | Select-Object -Skip $n | Select-String 'AssignNum' | % { "  $_" }
"jordan line: '$($T.Users['jordan.lee@example.ca'].LineUri)'"
"===== 5. NORMAL BUILD WHILE ON PILOT (should block)"; & ./Build-TeamsPhone.ps1 -SkipConnect *> ../b2.txt; "exit=$LASTEXITCODE"
& $clean ../b2.txt | Select-String 'still on pilot' | Select-Object -First 2 | % { "  $_" }
"===== 6. SWAP DRY RUN"; $n=$T.Log.Count; & ./Switch-ToPortedNumbers.ps1 -SkipConnect *> ../s0.txt; "exit=$LASTEXITCODE changes=$($T.Log.Count-$n)"
& $clean ../s0.txt | Select-String 'PLAN|SKIP|====' | % { "  $_" }
"===== 7. SWAP CANARY (main line)"; $n=$T.Log.Count; & ./Switch-ToPortedNumbers.ps1 -SkipConnect -Execute -Only +13065550100 *> ../s1.txt; "exit=$LASTEXITCODE"
$T.Log | Select-Object -Skip $n | % { "  $_" }
"===== 8. SWAP REST"; $n=$T.Log.Count; & ./Switch-ToPortedNumbers.ps1 -SkipConnect -Execute *> ../s2.txt; "exit=$LASTEXITCODE"
$T.Log | Select-Object -Skip $n | % { "  $_" }
& $clean ../s2.txt | Select-String 'OK|still porting|New-CsOnlineTelephoneNumberReleaseOrder' | % { "  $_" }
"alex=$($T.Users['alex.morgan@example.ca'].LineUri) sam=$($T.Users['sam.okafor@example.ca'].LineUri) aa=$($T.RA['aa-main@example.ca'].PhoneNumber)"
"===== 9. SAM PORTS LATER"; $T.Numbers['+13065550201']='UserAssignment'; $n=$T.Log.Count; & ./Switch-ToPortedNumbers.ps1 -SkipConnect -Execute *> ../s3.txt; "exit=$LASTEXITCODE"; $T.Log | Select-Object -Skip $n | % { "  $_" }
"===== 10. ROLLBACK SWAP RUN 2"; $sw = (Get-ChildItem snapshots -Filter 'SWP-*' | Sort-Object Name)[2].Name
function global:Read-Host { 'I CONFIRM ROLLBACK' }
$n=$T.Log.Count; & ./Rollback-TeamsPhone.ps1 -RunId $sw -SkipConnect -Execute *> ../r1.txt; "exit=$LASTEXITCODE ($sw)"; $T.Log | Select-Object -Skip $n | % { "  $_" }
"alex=$($T.Users['alex.morgan@example.ca'].LineUri)"
"===== 11. ROLLBACK PILOT ORDER RUN (manual note only)"; $pr = (Get-ChildItem snapshots -Filter 'PIL-*' | Sort-Object Name)[1].Name
& ./Rollback-TeamsPhone.ps1 -RunId $pr -SkipConnect -Execute *> ../r2.txt; "exit=$LASTEXITCODE"; & $clean ../r2.txt | Select-String 'release' | % { "  $_" }
