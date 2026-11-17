$src = (Get-Content discover.ps1.txt)[154..180] -join "`n"
function Write-Log { param($l,$m) "  [$l] $m" | Out-Host }
function Get-Safely { param($w,[scriptblock]$s) try { & $s } catch { $null } }
$Config = [pscustomobject]@{ tenant=[pscustomobject]@{usageLocation='CA'}; aa=[pscustomobject]@{ enabled=$true; afterAction='Voicemail'; afterTarget='vm-main@x.ca'; options=@([pscustomobject]@{targetType='Voicemail';target='vm-helpdesk@x.ca'}); afterOptions=@() }
  queues=@([pscustomobject]@{ timeoutAction='Voicemail'; timeoutTarget='vm-helpdesk@x.ca' }, [pscustomobject]@{ timeoutAction='Voicemail'; timeoutTarget='finance@x.ca' }) }
$global:Groups = @{ 'vm-helpdesk@x.ca' = @{ Id='g1'; ext=$true }; 'vm-main@x.ca' = @{ Id='g2'; ext=$false } }
function Get-MgGroup { param($Filter,$GroupId,$Property,$ErrorAction) if ($Filter -match "'(.+)'") { $g=$Groups[$Matches[1]]; if ($g) { [pscustomobject]@{ Id=$g.Id; Mail=$Matches[1]; GroupTypes=@('Unified') } } } elseif ($GroupId) { $k=$Groups.Keys | ? { $Groups[$_].Id -eq $GroupId }; [pscustomobject]@{ AllowExternalSenders=$Groups[$k].ext } } }
function Get-MgUser { param($UserId,$Property) if ($UserId -eq 'finance@x.ca') { [pscustomobject]@{ Id='u1' } } else { throw 'not found' } }
$org = [pscustomobject]@{ VerifiedDomains=@([pscustomobject]@{Name='X.ca'}) }
foreach ($case in @(@{Response='Accepted'}, @{Response='None'}, @{Response='NotAccepted'}, @{RespondedByObjectId='abc'; ResponseTimestamp='2026-10-01'}, @{Content='terms'}, 'THROW')) {
  function Get-CsOnlineEnhancedEmergencyServiceDisclaimer { param($CountryOrRegion) if ($case -eq 'THROW') { throw 'boom' }; [pscustomobject]$case }
  Invoke-Expression $src
  "case $(if ($case -is [string]) { $case } else { ($case.Keys -join ',') + '=' + ($case.Values -join ',') }) -> accepted=$($e911.accepted)"
}
"vmRows:"; $vmRows | % { "  " + ($_ | ConvertTo-Json -Compress) }; "verified: $verified"
