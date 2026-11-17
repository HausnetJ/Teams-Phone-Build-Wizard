. ./mocks.ps1
Set-Location run
"===== DRY RUN"; & ./Build-TeamsPhone.ps1 -SkipConnect *> ../dry.txt; "exit=$LASTEXITCODE"
"changes during dry run: $($T.Log.Count)"
function global:Read-Host { 'I CONFIRM CHANGE' }
"===== EXECUTE"; & ./Build-TeamsPhone.ps1 -SkipConnect -Execute *> ../exec.txt; "exit=$LASTEXITCODE"
$T.Log | Out-File ../execlog.txt
$n1=$T.Log.Count
"===== RE-RUN (idempotency)"; & ./Build-TeamsPhone.ps1 -SkipConnect -Execute *> ../rerun.txt; "exit=$LASTEXITCODE  new changes: $($T.Log.Count - $n1)"
$T.Numbers['+13065550201']='UserAssignment'
"===== AFTER PORT"; & ./Build-TeamsPhone.ps1 -SkipConnect -Execute -Only Users *> ../afterport.txt; "exit=$LASTEXITCODE"
$T.Log | Select-Object -Skip $n1 | % { "  $_" }
$runs = Get-ChildItem snapshots | Sort-Object Name
$first = $runs[1].Name
"snap files: $((Get-ChildItem $runs[0].FullName).Name -join ', ')"
function global:Read-Host { 'I CONFIRM ROLLBACK' }
$n2=$T.Log.Count
"===== ROLLBACK $first"; & ./Rollback-TeamsPhone.ps1 -RunId $first -SkipConnect -Execute *> ../rb.txt; "exit=$LASTEXITCODE"
$T.Log | Select-Object -Skip $n2 | % { "  $_" }
"remaining: CQ=$($T.CQ.Count) AA=$($T.AA.Count) Civic=$($T.Civic.Count) DP=$($T.DP.Count) CP=$($T.CP.Count) alexLine=$($T.Users['alex.morgan@example.ca'].LineUri)"
