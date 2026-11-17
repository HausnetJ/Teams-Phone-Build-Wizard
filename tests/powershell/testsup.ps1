. ./mockssup.ps1
Set-Location runs; Remove-Item -Recurse -Force snapshots, logs, kit-info.json -ErrorAction SilentlyContinue
$clean = { param($f) Get-Content $f | % { $_ -replace '\x1b\[[0-9;]*m','' -replace '^\[\d\d:\d\d:\d\d\] \[[^\]]+\] ','' } }
function global:Read-Host { 'I CONFIRM CHANGE' }
$A = 'Supervisors','CallHistory','CallbackNumbers','EmergencyAlerts'
"== 1. DRY RUN (call-back license missing -> must block)"; $n=$Log.Count; & ./Update-TeamsPhone.ps1 -SkipConnect -Area $A *> ../s1.txt; "exit=$LASTEXITCODE changes=$($Log.Count-$n)"; & $clean ../s1.txt | Select-String 'PLAN|FAIL|WARN' | % { "  $_" }
"== 2. ADD LICENSE, DRY RUN"; $Lic['cq-sales@example.ca'] += 'Microsoft_Teams_Calling_Plan_pay_as_you_go_(country_zone_1)'; & ./Update-TeamsPhone.ps1 -SkipConnect -Area $A *> ../s2.txt; "exit=$LASTEXITCODE"; & $clean ../s2.txt | Select-String 'PLAN|FAIL' | % { "  $_" }
"== 3. EXECUTE"; $n=$Log.Count; & ./Update-TeamsPhone.ps1 -SkipConnect -Area $A -Execute *> ../s3.txt; "exit=$LASTEXITCODE"; $Log | Select -Skip $n | % { "  $_" }; & $clean ../s3.txt | Select-String 'FAIL' | % { "  $_" }
"   VAP: $(@($VAP.Keys) -join ',') monitor=$($VAP['Org-PhoneSupervisors'].CallQueueAgentMonitorMode) notify=$($VAP['Org-PhoneSupervisors'].CallQueueAgentMonitorNotificationMode) grants=$(($Grants.GetEnumerator() | % { "$($_.Key)=$($_.Value)" }) -join ',')"
"   Sales auth=$(@($CQ['Sales'].AuthorizedUsers) -join ',') conf=$($CQ['Sales'].ConferenceMode) tpl=$($CQ['Sales'].SharedCallQueueHistoryTemplateId) obo=$(@($CQ['Sales'].OboResourceAccountIds) -join ',') | Support auth=$(@($CQ['Support'].AuthorizedUsers) -join ',') tpl=$($CQ['Support'].SharedCallQueueHistoryTemplateId)"
"   templates: $(@($Tpl.Values | % { $_.Name }) -join ' / ')  ECP: $($ECP['Org-911-Alerts'].NotificationGroup) grants=$($EGrants.Count)"
"== 4. RE-RUN (should be no changes)"; & ./Update-TeamsPhone.ps1 -SkipConnect -Area $A *> ../s4.txt; & $clean ../s4.txt | Select-String 'PLAN|change\(s\)|matches' | % { "  $_" }
"== 5. UNDO"; $run=(Get-ChildItem snapshots | Sort-Object Name)[-2].Name; $n=$Log.Count; & ./Update-TeamsPhone.ps1 -SkipConnect -Undo $run -Execute *> ../s5.txt; "exit=$LASTEXITCODE ($run)"; $Log | Select -Skip $n | % { "  $_" }; & $clean ../s5.txt | Select-String 'FAIL|WARN' | % { "  $_" }
"   after undo: VAP=$(@($VAP.Keys) -join ',') Sales auth=$(@($CQ['Sales'].AuthorizedUsers) -join ',') tpl=$($CQ['Sales'].SharedCallQueueHistoryTemplateId) obo=$(@($CQ['Sales'].OboResourceAccountIds).Count) ECP=$(@($ECP.Keys).Count) egrants=$((@($EGrants.Values | ? { $_ })).Count) templates=$($Tpl.Count)"
