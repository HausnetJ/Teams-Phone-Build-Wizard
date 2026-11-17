# Fake live tenant for Update-TeamsPhone.ps1 tests. Shapes follow Microsoft's documented objects.
function global:P($a) { $h=@{}; $i=0; while ($i -lt $a.Count) { $x=$a[$i]
  if ($x -is [string] -and $x -match '^-([A-Za-z]\w*):?$') { $k=$Matches[1]
    if ($i+1 -lt $a.Count -and -not ($a[$i+1] -is [string] -and $a[$i+1] -match '^-[A-Za-z]\w*:?$')) { $h[$k]=$a[$i+1]; $i+=2 } else { $h[$k]=$true; $i++ } }
  else { $h['_pos']=$x; $i++ } }; $h }
$global:Log = [System.Collections.Generic.List[string]]::new()
function global:L($m) { $global:Log.Add($m) }
$global:Ids = @{ 'alex.morgan@example.ca'='u-alex'; 'priya.shah@example.ca'='u-priya'; 'jordan.lee@example.ca'='u-jordan'; 'sam.okafor@example.ca'='u-sam' }
$global:GroupIds = @{ 'sales@example.ca'='g-sales'; 'support@example.ca'='g-support'; 'reception@example.ca'='g-rec' }
function global:Get-MgUser { $p=P $args; if ($global:Ids.ContainsKey($p.UserId)) { return [pscustomobject]@{ Id=$global:Ids[$p.UserId]; UserPrincipalName=$p.UserId } }
  $k = $global:Ids.Keys | Where-Object { $global:Ids[$_] -eq $p.UserId } | Select-Object -First 1; if ($k) { [pscustomobject]@{ Id=$p.UserId; UserPrincipalName=$k } } }
function global:Get-MgGroup { $p=P $args; if ($p.Filter -match "'(.+)'") { $id=$global:GroupIds[$Matches[1]]; if ($id) { [pscustomobject]@{ Id=$id } } } }
function global:Get-CsTenant { [pscustomobject]@{ TenantId='t1'; DisplayName='Prairie Example Co.' } }
function global:Get-MgContext { [pscustomobject]@{ TenantId='t1'; Account='admin@example.ca' } }
function global:Start-Sleep { }

$global:Sched = @{}; $global:SchedN = 0
function global:New-CsOnlineTimeRange { $p=P $args; [pscustomobject]@{ Start="$($p.Start):00"; End="$($p.End):00" } }
function global:New-CsOnlineDateTimeRange { $p=P $args; [pscustomobject]@{ Start=$p.Start; End=$p.End } }
function global:New-CsOnlineSchedule { $p=P $args; $global:SchedN++; $id="s-$($global:SchedN)"
  $o = if ($p.FixedSchedule) { [pscustomobject]@{ Id=$id; Name=$p.Name; Type='Fixed'; FixedSchedule=[pscustomobject]@{ DateTimeRanges=@($p.DateTimeRanges) }; WeeklyRecurrentSchedule=$null } }
       else { $w=[pscustomobject]@{}; foreach ($d in 'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday') { $w | Add-Member -NotePropertyName "$($d)Hours" -NotePropertyValue @($p["$($d)Hours"]) }; $w | Add-Member -NotePropertyName ComplementEnabled -NotePropertyValue ([bool]$p.Complement); [pscustomobject]@{ Id=$id; Name=$p.Name; Type='WeeklyRecurrence'; WeeklyRecurrentSchedule=$w; FixedSchedule=$null } }
  $global:Sched[$id]=$o; L "NewSchedule $($p.Name) $id"; $o }
function global:Get-CsOnlineSchedule { $p=P $args; $global:Sched[$p.Id] }
function global:Remove-CsOnlineSchedule { $p=P $args; $global:Sched.Remove($p.Id); L "RemoveSchedule $($p.Id)" }
$global:FlowN = 0
function global:New-CsAutoAttendantPrompt { $p=P $args; if ($p.AudioFilePrompt) { [pscustomobject]@{ ActiveType='AudioFile'; TextToSpeechPrompt=$null; AudioFilePrompt=$p.AudioFilePrompt } } else { [pscustomobject]@{ ActiveType='TextToSpeech'; TextToSpeechPrompt=$p.TextToSpeechPrompt; AudioFilePrompt=$null } } }
function global:New-CsAutoAttendantCallFlow { $p=P $args; $global:FlowN++; [pscustomobject]@{ Id="f-$($global:FlowN)"; Name=$p.Name; Greetings=@($p.Greetings); Menu=$p.Menu } }
function global:New-CsAutoAttendantCallHandlingAssociation { $p=P $args; [pscustomobject]@{ Type=$p.Type; ScheduleId=$p.ScheduleId; CallFlowId=$p.CallFlowId; Enabled=$true } }
function global:Import-CsOnlineAudioFile { $p=P $args; L "ImportAudio $($p.FileName) $($p.Content.Length)"; [pscustomobject]@{ Id='audio-1'; FileName=$p.FileName } }
function global:Get-CsOnlineAudioFile { $p=P $args; [pscustomobject]@{ Id=$p.Identity; FileName='old.wav' } }

# Live auto attendant: older greeting, 9-5 hours, no holidays.
$hours = New-CsOnlineSchedule -Name 'Main Line business hours' -WeeklyRecurrentSchedule -Complement -MondayHours @(New-CsOnlineTimeRange -Start '09:00' -End '17:00') -TuesdayHours @(New-CsOnlineTimeRange -Start '09:00' -End '17:00')
$afterMenu = [pscustomobject]@{ Name='After hours menu'; MenuOptions=@('vm'); Prompts=@() }
$after = [pscustomobject]@{ Id='f-after'; Name='After hours'; Greetings=@(New-CsAutoAttendantPrompt -TextToSpeechPrompt 'Old after hours'); Menu=$afterMenu }
$global:AA = [pscustomobject]@{ Identity='aa-1'; Name='Main Line'
  DefaultCallFlow=[pscustomobject]@{ Id='f-default'; Name='Business hours'; Greetings=@(New-CsAutoAttendantPrompt -TextToSpeechPrompt 'Old greeting'); Menu=[pscustomobject]@{ Name='Business hours menu'; Prompts=@(New-CsAutoAttendantPrompt -TextToSpeechPrompt 'Old menu'); MenuOptions=@() } }
  CallFlows=@($after); CallHandlingAssociations=@([pscustomobject]@{ Type='AfterHours'; ScheduleId=$hours.Id; CallFlowId='f-after'; Enabled=$true }); AuthorizedUsers=@() }
$global:Global:L0 = 0
function global:Get-CsAutoAttendant { $p=P $args; if ($p.NameFilter -and $global:AA.Name -notlike "*$($p.NameFilter)*") { return }; ($global:AA | ConvertTo-Json -Depth 12 | ConvertFrom-Json) }
function global:Set-CsAutoAttendant { $p=P $args; $global:AA = $p.Instance; L "SetAA flows=$(@($p.Instance.CallFlows).Count) assoc=$(@($p.Instance.CallHandlingAssociations).Count) greet='$(@($p.Instance.DefaultCallFlow.Greetings)[0].TextToSpeechPrompt)' auth=$(@($p.Instance.AuthorizedUsers) -join ',')" }

$global:CQ = @{
  'Sales'   = [pscustomobject]@{ Identity='cq-1'; Name='Sales'; Users=@('u-alex'); TimeoutThreshold=30; TimeoutAction='SharedVoicemail'; TimeoutActionTarget=[pscustomobject]@{ Id='g-sales'; Type='Group' }; RoutingMethod='Attendant'; PresenceBasedRouting=$true; AuthorizedUsers=@() }
  'Support' = [pscustomobject]@{ Identity='cq-2'; Name='Support'; Users=@('u-jordan','u-sam'); TimeoutThreshold=60; TimeoutAction='SharedVoicemail'; TimeoutActionTarget=[pscustomobject]@{ Id='g-support'; Type='Group' }; RoutingMethod='LongestIdle'; PresenceBasedRouting=$true; AuthorizedUsers=@() }
}
function global:Get-CsCallQueue { $p=P $args; if ($p.Identity) { return $global:CQ.Values | Where-Object Identity -eq $p.Identity }; $global:CQ.Values | Where-Object { -not $p.NameFilter -or $_.Name -like "*$($p.NameFilter)*" } }
function global:Set-CsCallQueue { $p=P $args; $q = $global:CQ.Values | Where-Object Identity -eq $p.Identity
  foreach ($k in 'Users','TimeoutThreshold','TimeoutAction','RoutingMethod','PresenceBasedRouting','AuthorizedUsers') { if ($p.ContainsKey($k)) { $q.$k = $p[$k] } }
  if ($p.ContainsKey('TimeoutActionTarget')) { $q.TimeoutActionTarget = [pscustomobject]@{ Id=$p.TimeoutActionTarget } }
  L "SetCQ $($q.Name) users=$(@($q.Users) -join ',') timeout=$($q.TimeoutThreshold) auth=$(@($q.AuthorizedUsers) -join ',')" }
$global:VAP = @{}; $global:Grants = @{}
function global:Get-CsTeamsVoiceApplicationsPolicy { $p=P $args; $global:VAP[$p.Identity] }
function global:New-CsTeamsVoiceApplicationsPolicy { $p=P $args; $global:VAP[$p.Identity] = [pscustomobject]$p; L "NewVAP $($p.Identity) greet=$($p.AllowAutoAttendantBusinessHoursGreetingChange)" }
function global:Grant-CsTeamsVoiceApplicationsPolicy { $p=P $args; $global:Grants[$p.Identity] = $p.PolicyName; L "GrantVAP $($p.Identity)=$($p.PolicyName)" }
function global:Get-CsOnlineUser { $p=P $args; [pscustomobject]@{ UserPrincipalName=$p.Identity; TeamsVoiceApplicationsPolicy=$global:Grants[$p.Identity] } }
$global:RAs = @{ 'aa-main@example.ca' = [pscustomobject]@{ UserPrincipalName='aa-main@example.ca'; DisplayName='Main Line'; ApplicationId='ce933385-9390-45d1-9512-c8d228074e07' }
  'cq-sales@example.ca' = [pscustomobject]@{ UserPrincipalName='cq-sales@example.ca'; DisplayName='Sales'; ApplicationId='11cd3e2e-fccb-42ad-ad00-878b93575e07' }
  'cq-support@example.ca' = [pscustomobject]@{ UserPrincipalName='cq-support@example.ca'; DisplayName='Support'; ApplicationId='11cd3e2e-fccb-42ad-ad00-878b93575e07' } }
function global:Get-CsOnlineApplicationInstance { $p=P $args; $global:RAs[$p.Identity] }
function global:Set-CsOnlineApplicationInstance { $p=P $args; if (-not $p.ApplicationId) { throw 'ApplicationId needs to be a valid GUID.' }; $global:RAs[$p.Identity].DisplayName = $p.DisplayName; L "RenameRA $($p.Identity) '$($p.DisplayName)'" }
# Menu keys
foreach ($k in $RAs.Keys) { $RAs[$k] | Add-Member -NotePropertyName ObjectId -NotePropertyValue "ra-$($k.Split('@')[0])" -Force }
function global:New-CsAutoAttendantCallableEntity { $p=P $args; [pscustomobject]@{ Id=$p.Identity; Type=$p.Type; EnableTranscription=[bool]$p.EnableTranscription } }
function global:New-CsAutoAttendantMenuOption { $p=P $args; [pscustomobject]@{ Action=$p.Action; DtmfResponse=$p.DtmfResponse; CallTarget=$p.CallTarget } }
$__gm = ${function:global:Get-MgGroup}
function global:Get-MgGroup { $p=P $args; if ($p.GroupId) { $m = $GroupIds.Keys | Where-Object { $GroupIds[$_] -eq $p.GroupId } | Select-Object -First 1; if ($m) { return [pscustomobject]@{ Id=$p.GroupId; Mail=$m } }; return }; if ($p.Filter -match "'(.+)'") { $id=$GroupIds[$Matches[1]]; if ($id) { [pscustomobject]@{ Id=$id } } } }
$AA.DefaultCallFlow.Menu.MenuOptions = @(
  (New-CsAutoAttendantMenuOption -Action TransferCallToTarget -DtmfResponse Tone1 -CallTarget (New-CsAutoAttendantCallableEntity -Identity 'ra-cq-sales' -Type ApplicationEndpoint)),
  (New-CsAutoAttendantMenuOption -Action TransferCallToTarget -DtmfResponse Tone2 -CallTarget (New-CsAutoAttendantCallableEntity -Identity 'u-jordan' -Type User)),
  (New-CsAutoAttendantMenuOption -Action DisconnectCall -DtmfResponse Tone9))
$AA.CallFlows[0].Menu.MenuOptions = @(New-CsAutoAttendantMenuOption -Action TransferCallToTarget -DtmfResponse Automatic -CallTarget (New-CsAutoAttendantCallableEntity -Identity 'g-rec' -Type SharedVoicemail -EnableTranscription))
function global:Remove-CsTeamsVoiceApplicationsPolicy { $p=P $args; $global:VAP.Remove($p.Identity); L "RemoveVAP $($p.Identity)" }
