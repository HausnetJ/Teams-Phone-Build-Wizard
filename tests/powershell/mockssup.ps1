. ./mocksupd.ps1
# Supervisors / history / call-back / 911 alerts
function global:Set-CsTeamsVoiceApplicationsPolicy { $p=P $args; $o=$global:VAP[$p.Identity]; foreach ($k in $p.Keys) { if ($k -ne 'Identity') { $o | Add-Member -NotePropertyName $k -NotePropertyValue $p[$k] -Force } }; L "SetVAP $($p.Identity) $(@($p.Keys | ? { $_ -ne 'Identity' }) -join ',')" }
function global:Remove-CsTeamsVoiceApplicationsPolicy { $p=P $args; $global:VAP.Remove($p.Identity); L "RemoveVAP $($p.Identity)" }
function global:Get-CsTeamsVoiceApplicationsPolicy { $p=P $args; $r=$global:VAP[$p.Identity]; if (-not $r) { throw "Policy $($p.Identity) not found" }; $r }
$global:ECP = @{}; $global:EGrants = @{}
function global:Get-CsTeamsEmergencyCallingPolicy { $p=P $args; $r=$global:ECP[$p.Identity]; if (-not $r) { throw "not found" }; $r }
function global:New-CsTeamsEmergencyCallingPolicy { $p=P $args; $global:ECP[$p.Identity]=[pscustomobject]$p; L "NewECP $($p.Identity) to=$($p.NotificationGroup) mode=$($p.NotificationMode)" }
function global:Set-CsTeamsEmergencyCallingPolicy { $p=P $args; $o=$global:ECP[$p.Identity]; foreach ($k in $p.Keys) { if ($k -ne 'Identity') { $o.$k = $p[$k] } }; L "SetECP $($p.Identity)" }
function global:Remove-CsTeamsEmergencyCallingPolicy { $p=P $args; $global:ECP.Remove($p.Identity); L "RemoveECP $($p.Identity)" }
function global:Grant-CsTeamsEmergencyCallingPolicy { $p=P $args; $global:EGrants[$p.Identity]=$p.PolicyName; L "GrantECP $($p.Identity)=$($p.PolicyName)" }
function global:Get-CsOnlineUser { $p=P $args; [pscustomobject]@{ UserPrincipalName=$p.Identity; TeamsVoiceApplicationsPolicy=$global:Grants[$p.Identity]; TeamsEmergencyCallingPolicy=$global:EGrants[$p.Identity] } }
$global:Lic = @{ 'cq-sales@example.ca' = @('PHONESYSTEM_VIRTUALUSER') }
function global:Get-MgUserLicenseDetail { $p=P $args; @($global:Lic[$p.UserId]) | ? { $_ } | % { [pscustomobject]@{ SkuPartNumber=$_ } } }
$global:Tpl = @{}; $global:TplN = 0
if (-not $global:NoHistoryCmd) {
  function global:Get-CsSharedCallHistoryTemplate { $global:Tpl.Values }
  function global:New-CsSharedCallHistoryTemplate { $p=P $args; $global:TplN++; $o=[pscustomobject]@{ Id="tpl-$($global:TplN)"; Name=$p.Name; IncomingMissedCalls=$p.IncomingMissedCalls; AnsweredAndOutboundCalls=$p.AnsweredAndOutboundCalls }; $global:Tpl[$o.Id]=$o; L "NewTpl $($p.Name)"; $o }
  function global:Remove-CsSharedCallHistoryTemplate { $p=P $args; $global:Tpl.Remove($p.Identity); L "RemoveTpl $($p.Identity)" }
}
$CQ['Sales'] | Add-Member -NotePropertyName ConferenceMode -NotePropertyValue $false -Force
$CQ['Support'] | Add-Member -NotePropertyName ConferenceMode -NotePropertyValue $true -Force
foreach ($q in $CQ.Values) { $q | Add-Member SharedCallQueueHistoryTemplateId $null -Force; $q | Add-Member OboResourceAccountIds @() -Force }
$RAs['cq-sales@example.ca'] | Add-Member PhoneNumber 'tel:+14035550150' -Force
function global:Set-CsCallQueue { $p=P $args; $q = $global:CQ.Values | Where-Object Identity -eq $p.Identity
  foreach ($k in 'Users','TimeoutThreshold','TimeoutAction','RoutingMethod','PresenceBasedRouting','AuthorizedUsers','ConferenceMode','SharedCallQueueHistoryTemplateId','OboResourceAccountIds') { if ($p.ContainsKey($k)) { $q.$k = $p[$k] } }
  if ($p.ContainsKey('TimeoutActionTarget')) { $q.TimeoutActionTarget = [pscustomobject]@{ Id=$p.TimeoutActionTarget } }
  L "SetCQ $($q.Name) $(@($p.Keys | ? { $_ -ne 'Identity' }) -join ',') auth=$(@($q.AuthorizedUsers) -join ',') tpl=$($q.SharedCallQueueHistoryTemplateId) obo=$(@($q.OboResourceAccountIds) -join ',') conf=$($q.ConferenceMode)" }
