function global:P($a) { $h=@{}; $i=0; while ($i -lt $a.Count) { $x=$a[$i]
  if ($x -is [string] -and $x -match '^-([A-Za-z]\w*):?$') { $k=$Matches[1]
    if ($i+1 -lt $a.Count -and -not ($a[$i+1] -is [string] -and $a[$i+1] -match '^-[A-Za-z]\w*:?$')) { $h[$k]=$a[$i+1]; $i+=2 } else { $h[$k]=$true; $i++ } }
  else { $h['_pos']=$x; $i++ } }; $h }
$global:T = @{
  Users = @{}; Groups=@{'sales@example.ca'='g-sales';'support@example.ca'='g-sup';'reception@example.ca'='g-rec'}
  Numbers = @{'+13065550101'='UserAssignment';'+13065550102'='UserAssignment';'+13065550103'='UserAssignment';'+13065550100'='VoiceApplicationAssignment';'+13065550150'='VoiceApplicationAssignment';'+13065550199'='UserAssignment';'+13065550188'='VoiceApplicationAssignment'}  # 0201 missing = port pending
  RA=@{}; CQ=@{}; AA=@{}; Civic=@{}; DP=@{}; CP=@{}; Assoc=@{}; Log=[System.Collections.Generic.List[string]]::new()
}
'alex.morgan','priya.shah','jordan.lee','sam.okafor' | % { $T.Users["$_@example.ca"] = @{Id=[guid]::NewGuid().ToString(); UsageLocation=$null; Lic=@(); LineUri=$null; CP=$null; DP=$null} }
function global:L($m){ $T.Log.Add($m) }
function global:Get-Module { [pscustomobject]@{ Version=[version]'9.9.9' } }
function global:Get-MgSubscribedSku { 'MCOEV','MCOPSTN1','PHONESYSTEM_VIRTUALUSER','E3','MCOPSTN_PAYG' | % { [pscustomobject]@{ SkuPartNumber=$_; SkuId="sku-$_"; PrepaidUnits=[pscustomobject]@{Enabled=10}; ConsumedUnits=1 } } }
function global:Get-MgUser { $p=P $args
  if ($p.All) { foreach ($k in $T.Users.Keys) { $u=$T.Users[$k]; if ($T.RA.ContainsKey($k)) { continue }; [pscustomobject]@{ Id=$u.Id; DisplayName=($k -split '@')[0]; UserPrincipalName=$k; UsageLocation=$u.UsageLocation; AssignedLicenses=@($u.Lic | % { [pscustomobject]@{SkuId=$_} }) + @([pscustomobject]@{SkuId='sku-E3'}) } }; return }
  $u=$T.Users[$p.UserId]; if ($u) { [pscustomobject]@{ Id=$u.Id; UsageLocation=$u.UsageLocation } } }
function global:Update-MgUser { $p=P $args; $T.Users[$p.UserId].UsageLocation=$p.UsageLocation; L "UpdateUser $($p.UserId) $($p.UsageLocation)" }
function global:Set-MgUserLicense { $p=P $args; $u=$T.Users[$p.UserId]; foreach($a in @($p.AddLicenses)){ if($a){$u.Lic+=$a.SkuId} }; foreach($r in @($p.RemoveLicenses)){ $u.Lic=@($u.Lic|?{$_ -ne $r}) }; L "License $($p.UserId) +$(@($p.AddLicenses).SkuId) -$($p.RemoveLicenses)" }
function global:Get-MgUserLicenseDetail { $p=P $args; $u=$T.Users[$p.UserId]; if($u){ $u.Lic | % { [pscustomobject]@{SkuId=$_} } } }
function global:Get-MgGroup { $p=P $args; if ($p.Filter -match "'(.+)'") { $id=$T.Groups[$Matches[1]]; if($id){[pscustomobject]@{Id=$id}} } }
function global:NumObj($n) {
  $owner = $null
  foreach ($k in $T.Users.Keys) { if ($T.Users[$k].LineUri -eq "tel:$n") { $owner = $T.Users[$k].Id } }
  foreach ($k in $T.RA.Keys) { if ($T.RA[$k].PhoneNumber -eq "tel:$n") { $owner = $T.RA[$k].ObjectId } }
  [pscustomobject]@{ TelephoneNumber=$n; NumberType='CallingPlan'; Capability=@(@($T.Numbers[$n]) + 'ConferenceAssignment'); AssignedPstnTargetId=$owner; City='Regina'; ActivationState='Activated' } }
function global:Get-CsPhoneNumberAssignment { $p=P $args
  if ($p.TelephoneNumber) { if ($T.Numbers.ContainsKey($p.TelephoneNumber)) { NumObj $p.TelephoneNumber }; return }
  $all = @($T.Numbers.Keys | Sort-Object | % { NumObj $_ }); $skip=[int]$p.Skip; $top=[int]$p.Top; if (-not $top) { $top = 500 }
  $all | Select-Object -Skip $skip -First $top }
function global:Get-MgOrganization { [pscustomobject]@{ DisplayName='Prairie Example Co.'; Id='tid-1'; VerifiedDomains=@([pscustomobject]@{Name='example.ca'; IsDefault=$true}) } }
function global:Get-CsOnlineUser { $p=P $args; if ($p.Filter) { foreach ($k in $T.Users.Keys) { $x=$T.Users[$k]; if ($x.LineUri) { [pscustomobject]@{UserPrincipalName=$k; LineUri=$x.LineUri; OnlineVoiceRoutingPolicy=$x.VRP; TeamsCallingPolicy=$x.CP} } }; return }; $u=$T.Users[$p.Identity]; if($u){ [pscustomobject]@{UserPrincipalName=$p.Identity; LineUri=$u.LineUri; TeamsCallingPolicy=$u.CP; TenantDialPlan=$u.DP; TeamsCallParkPolicy=$u.PP; CallingLineIdentity=$u.CLI; OnlineVoiceRoutingPolicy=$u.VRP; EnterpriseVoiceEnabled=([bool]$u.LineUri -or [bool]$u.EV); TeamsSharedCallingRoutingPolicy=$u.SC; Identity=$u.Id; UsageLocation=$u.UsageLocation} } }
function global:Get-CsCallQueue { $p=P $args; $T.CQ.Values | ?{ -not $p.NameFilter -or $_.Name -like "*$($p.NameFilter)*" } }
function global:New-CsCallQueue { $p=P $args; $o=[pscustomobject]@{Name=$p.Name; Identity=[guid]::NewGuid().ToString(); Params=$p}; $T.CQ[$p.Name]=$o; L "NewCQ $($p.Name) route=$($p.RoutingMethod) agents=$(@($p.Users).Count) timeout=$($p.TimeoutAction)->$($p.TimeoutActionTarget)"; $o }
function global:Get-CsAutoAttendant { $p=P $args; $T.AA.Values | ?{ -not $p.NameFilter -or $_.Name -like "*$($p.NameFilter)*" } }
function global:New-CsAutoAttendant { $p=P $args; L "AA tz=$($p.TimeZoneId)"; $o=[pscustomobject]@{Name=$p.Name; Identity=[guid]::NewGuid().ToString()}; $T.AA[$p.Name]=$o; L "NewAA $($p.Name) tz=$($p.TimeZoneId) flows=$(@($p.CallFlows).Count) assoc=$(@($p.CallHandlingAssociations).Count)"; $o }
function global:Get-CsOnlineApplicationInstance { $p=P $args; if($p.Identity){ $r=$T.RA[$p.Identity]; if($r){$r} } else { $T.RA.Values } }
function global:New-CsOnlineApplicationInstance { $p=P $args; $id=[guid]::NewGuid().ToString(); $T.RA[$p.UserPrincipalName]=[pscustomobject]@{ObjectId=$id; PhoneNumber=$null; UPN=$p.UserPrincipalName; UserPrincipalName=$p.UserPrincipalName; DisplayName=$p.DisplayName; ApplicationId=$p.ApplicationId}; $T.Users[$p.UserPrincipalName]=@{Id=$id;UsageLocation=$null;Lic=@()}; L "NewRA $($p.UserPrincipalName) app=$($p.ApplicationId)" }
function global:Get-CsOnlineApplicationInstanceAssociation { $p=P $args; $T.Assoc[$p.Identity] }
function global:New-CsOnlineApplicationInstanceAssociation { $p=P $args; foreach($i in @($p.Identities)){ $T.Assoc[$i]=[pscustomobject]@{ConfigurationId=$p.ConfigurationId} }; L "Assoc $($p.ConfigurationType)" }
function global:Remove-CsOnlineApplicationInstanceAssociation { $p=P $args; foreach($i in @($p.Identities)){ $T.Assoc.Remove($i) }; L "Unassoc" }
function global:Set-CsPhoneNumberAssignment { $p=P $args
  if ($p.ContainsKey('EnterpriseVoiceEnabled') -and -not $p.PhoneNumber) { $T.Users[$p.Identity].EV = [bool]$p.EnterpriseVoiceEnabled; L "VoiceEnable $($p.Identity)=$($p.EnterpriseVoiceEnabled)"; return }
  if(-not $T.Numbers.ContainsKey($p.PhoneNumber)){ throw "number not in tenant" }
  if ($T.RA.ContainsKey($p.Identity)) { $T.RA[$p.Identity].PhoneNumber="tel:$($p.PhoneNumber)" } else { $T.Users[$p.Identity].LineUri="tel:$($p.PhoneNumber)" }
  L "AssignNum $($p.Identity) $($p.PhoneNumber) type=$($p.PhoneNumberType) loc=$($p.LocationId)" }
function global:Remove-CsPhoneNumberAssignment { $p=P $args; if ($T.RA.ContainsKey($p.Identity)) { $T.RA[$p.Identity].PhoneNumber=$null } else { $T.Users[$p.Identity].LineUri=$null }; L "UnassignNum $($p.Identity)" }
function global:Get-CsOnlineLisCivicAddress { $T.Civic.Values }
function global:New-CsOnlineLisCivicAddress { $p=P $args; if ($p.CountryOrRegion -eq "CA" -and -not ($p.Latitude -and $p.Longitude)) { Write-Error "Invalid GeoCoordinates input. Latitude and Longitude should both present in the request."; return }; L "Civic lat=$($p.Latitude) lng=$($p.Longitude)"; $o=[pscustomobject]@{Description=$p.Description; CivicAddressId="civ-$($T.Civic.Count)"; DefaultLocationId="loc-$($T.Civic.Count)"; HouseNumber=$p.HouseNumber; StreetName=$p.StreetName; StreetSuffix=$null; City=$p.City; StateOrProvince=$p.StateOrProvince; PostalCode=$p.PostalCode; CountryOrRegion=$p.CountryOrRegion; CompanyName=$p.CompanyName; ValidationStatus='Validated'}; $T.Civic[$p.Description]=$o; L "NewCivic $($p.Description): $($p.HouseNumber) $($p.StreetName), $($p.City) $($p.StateOrProvince) $($p.PostalCode) $($p.CountryOrRegion)"; $o }
function global:Remove-CsOnlineLisCivicAddress { $p=P $args; $k=($T.Civic.Values|?{$_.CivicAddressId -eq $p.CivicAddressId}).Description; $T.Civic.Remove($k); L "RemoveCivic $k" }
function global:Get-CsTeamsCallingPolicy { $p=P $args; if($p.Identity){ $T.CP[$p.Identity] } else { $T.CP.Values } }
function global:New-CsTeamsCallingPolicy { $p=P $args; $T.CP[$p.Identity]=[pscustomobject]$p; L "NewCP $($p.Identity) vm=$($p.AllowVoicemail) sip=$($p.AllowSIPDevicesCalling)" }
function global:Remove-CsTeamsCallingPolicy { $p=P $args; $T.CP.Remove($p.Identity); L "RemoveCP" }
function global:Grant-CsTeamsCallingPolicy { $p=P $args; $T.Users[$p.Identity].CP=$p.PolicyName; L "GrantCP $($p.Identity)=$($p.PolicyName)" }
function global:Grant-CsTenantDialPlan { $p=P $args; $T.Users[$p.Identity].DP=$p.PolicyName; L "GrantDP $($p.Identity)=$($p.PolicyName)" }
function global:Get-CsTenantDialPlan { $p=P $args; if($p.Identity){ $T.DP[$p.Identity] } else { $T.DP.Values } }
function global:New-CsVoiceNormalizationRule { $p=P $args; [pscustomobject]@{Name=$p.Name; Pattern=$p.Pattern; Translation=$p.Translation} }
function global:New-CsTenantDialPlan { $p=P $args; $T.DP[$p.Identity]=[pscustomobject]@{Identity=$p.Identity; NormalizationRules=@($p.NormalizationRules)}; L "NewDP $($p.Identity) rules=$(@($p.NormalizationRules).Count): $(@($p.NormalizationRules) | % { "$($_.Pattern)->$($_.Translation)" })" }
function global:Set-CsTenantDialPlan { $p=P $args; $T.DP[$p.Identity].NormalizationRules=@($p.NormalizationRules); L "SetDP" }
function global:Remove-CsTenantDialPlan { $p=P $args; $T.DP.Remove($p.Identity); L "RemoveDP" }
function global:Remove-CsCallQueue { $p=P $args; $k=($T.CQ.Values|?{$_.Identity -eq $p.Identity}).Name; $T.CQ.Remove($k); L "RemoveCQ $k" }
function global:Remove-CsAutoAttendant { $p=P $args; $k=($T.AA.Values|?{$_.Identity -eq $p.Identity}).Name; $T.AA.Remove($k); L "RemoveAA $k" }
function global:New-CsAutoAttendantCallableEntity { $p=P $args; L "  target $($p.Type) $($p.Identity)"; [pscustomobject]$p }
function global:New-CsAutoAttendantMenuOption { $p=P $args; L "  option $($p.DtmfResponse) $($p.Action)"; [pscustomobject]$p }
function global:New-CsAutoAttendantPrompt { $p=P $args; [pscustomobject]$p }
function global:New-CsAutoAttendantMenu { $p=P $args; L "  menu '$($p.Name)' opts=$(@($p.MenuOptions).Count) dialByName=$($p.EnableDialByName)"; [pscustomobject]$p }
function global:New-CsAutoAttendantCallFlow { $p=P $args; [pscustomobject]@{Id=[guid]::NewGuid().ToString(); Name=$p.Name} }
function global:New-CsOnlineTimeRange { $p=P $args; [pscustomobject]$p }
function global:New-CsOnlineDateTimeRange { $p=P $args; L "  holiday $($p.Start) -> $($p.End)"; [pscustomobject]$p }
function global:New-CsOnlineSchedule { $p=P $args; L "  schedule '$($p.Name)' keys=$((@($p.Keys)|sort) -join ',')"; [pscustomobject]@{Id=[guid]::NewGuid().ToString()} }
function global:New-CsAutoAttendantCallHandlingAssociation { $p=P $args; [pscustomobject]$p }
function global:Start-Sleep { }
$global:TenantCs = '11111111-1111-1111-1111-111111111111'; $global:TenantMg = '11111111-1111-1111-1111-111111111111'
function global:Get-CsTenant { [pscustomobject]@{ TenantId=$global:TenantCs; DisplayName='Prairie Example Co.' } }
function global:Get-MgContext { [pscustomobject]@{ TenantId=$global:TenantMg; Account='it.admin@example.ca' } }

$global:CS = @{}
function global:Get-CsUserCallingSettings { $p=P $args; $s=$global:CS[$p.Identity]; if ($s) { [pscustomobject]$s } else { [pscustomobject]@{IsForwardingEnabled=$false;IsUnansweredEnabled=$false} } }
function global:Set-CsUserCallingSettings { $p=P $args; $s=$global:CS[$p.Identity]; if (-not $s) { $s=@{} }
  foreach ($k in 'IsForwardingEnabled','ForwardingType','ForwardingTarget','IsUnansweredEnabled','UnansweredTarget','UnansweredDelay') { if ($p.ContainsKey($k)) { $s[$k]=$p[$k] } }
  $global:CS[$p.Identity]=$s; L "CallingSettings $($p.Identity) fwd=$($s.IsForwardingEnabled)/$($s.ForwardingType)/$($s.ForwardingTarget) unans=$($s.IsUnansweredEnabled)/$($s.UnansweredTarget)" }
$global:CPP=@{}
function global:Get-CsTeamsCallParkPolicy { $p=P $args; $global:CPP[$p.Identity] }
function global:New-CsTeamsCallParkPolicy { $p=P $args; $global:CPP[$p.Identity]=[pscustomobject]$p; L "NewCallPark $($p.Identity) allow=$($p.AllowCallPark)" }
function global:Remove-CsTeamsCallParkPolicy { $p=P $args; $global:CPP.Remove($p.Identity); L "RemoveCallPark" }
function global:Grant-CsTeamsCallParkPolicy { $p=P $args; $T.Users[$p.Identity].PP=$p.PolicyName; L "GrantPark $($p.Identity)=$($p.PolicyName)" }
$global:SupportedTz = @('Canada Central Standard Time','Mountain Standard Time','US Mountain Standard Time','Central Standard Time')
function global:Get-CsAutoAttendantSupportedTimeZone { $global:SupportedTz | % { [pscustomobject]@{ Id=$_ } } }
$global:CLI=@{}
function global:Get-CsCallingLineIdentity { $p=P $args; $global:CLI[$p.Identity] }
function global:New-CsCallingLineIdentity { $p=P $args; $global:CLI[$p.Identity]=[pscustomobject]$p; L "NewCallerId $($p.Identity) $($p.CallingIDSubstitute) ra=$($p.ResourceAccount)" }
function global:Remove-CsCallingLineIdentity { $p=P $args; $global:CLI.Remove($p.Identity); L "RemoveCallerId" }
function global:Grant-CsCallingLineIdentity { $p=P $args; $T.Users[$p.Identity].CLI=$p.PolicyName; L "GrantCallerId $($p.Identity)=$($p.PolicyName)" }
$global:Gateways = @()
function global:Get-CsOnlinePSTNGateway { $global:Gateways | % { [pscustomobject]@{ Identity=$_; Enabled=$true } } }
function global:Get-CsOnlineVoiceRoutingPolicy { [pscustomobject]@{ Identity='Global'; OnlinePstnUsages=@() } }

$global:SCP=@{}
function global:Get-CsTeamsSharedCallingRoutingPolicy { $p=P $args; $global:SCP[$p.Identity] }
function global:New-CsTeamsSharedCallingRoutingPolicy { $p=P $args; $global:SCP[$p.Identity]=[pscustomobject]$p; L "NewSharedCalling $($p.Identity) ra=$($p.ResourceAccount)" }
function global:Remove-CsTeamsSharedCallingRoutingPolicy { $p=P $args; $global:SCP.Remove($p.Identity); L "RemoveSharedCalling" }
function global:Grant-CsTeamsSharedCallingRoutingPolicy { $p=P $args; $T.Users[$p.Identity].SC=$p.PolicyName; L "GrantShared $($p.Identity)=$($p.PolicyName)" }
function global:Get-MgDomain { [pscustomobject]@{ Id="example.ca"; IsVerified=$true } }

$global:RaLag = 0; $global:RaSeen = @{}
$global:__origGetMgUser = ${function:global:Get-MgUser}
function global:Get-MgUser { $p=P $args; if ($p.UserId -and $T.RA.ContainsKey($p.UserId)) { if (-not $global:RaSeen.ContainsKey($p.UserId)) { $global:RaSeen[$p.UserId]=0 }; $global:RaSeen[$p.UserId]++; if ($global:RaSeen[$p.UserId] -le $global:RaLag) { if ($p.ErrorAction -eq 'SilentlyContinue') { return }; throw "Resource '$($p.UserId)' does not exist" } }; & $global:__origGetMgUser @args }
function global:Set-CsOnlineApplicationInstance { $p=P $args; if (-not $p.ApplicationId) { throw 'ApplicationId needs to be a valid GUID.' }; $T.RA[$p.Identity].DisplayName = $p.DisplayName; L "RenameRA $($p.Identity) '$($p.DisplayName)'" }
