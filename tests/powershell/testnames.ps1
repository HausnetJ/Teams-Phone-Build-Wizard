. ./mocks.ps1; Set-Location run; Remove-Item -Recurse -Force snapshots, logs -ErrorAction SilentlyContinue; function global:Read-Host { 'I CONFIRM CHANGE' }
& ./Build-Names.ps1 -SkipConnect -Execute *> ../n1.txt; "build exit=$LASTEXITCODE aa='$($T.RA['aa-main@example.ca'].DisplayName)' sales='$($T.RA['cq-sales@example.ca'].DisplayName)' support='$($T.RA['cq-support@example.ca'].DisplayName)'"
$T.RA['aa-main@example.ca'].DisplayName = 'Renamed by hand'; $T.RA['cq-support@example.ca'].DisplayName = 'Support by hand'
$n=$T.Log.Count; & ./Build-Names.ps1 -SkipConnect -Execute *> ../n2.txt; "rerun exit=$LASTEXITCODE"; $T.Log | Select -Skip $n | % { "  $_" }
"aa='$($T.RA['aa-main@example.ca'].DisplayName)' support (no wizard name, left alone)='$($T.RA['cq-support@example.ca'].DisplayName)'"
$run = (Get-ChildItem snapshots | Sort-Object Name)[-1].Name; function global:Read-Host { 'I CONFIRM ROLLBACK' }
$n=$T.Log.Count; & ./Rollback-TeamsPhone.ps1 -RunId $run -SkipConnect -Execute *> ../n3.txt; "rollback exit=$LASTEXITCODE"; $T.Log | Select -Skip $n | Select-String Rename | % { "  $_" }
