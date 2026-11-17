# Fake Microsoft number ordering, on top of mocks.ps1.
# $PilotStock: numbers Microsoft "has" per area code and type. Orders reserve, then complete into $T.Numbers.
$global:PilotStock = @{
  'UserSubscriber|403'    = [System.Collections.Generic.List[string]]@('+14035550001','+14035550002')
  'AutoAttendantToll|403' = [System.Collections.Generic.List[string]]@('+14035550101')
  'CallQueueToll|403'     = [System.Collections.Generic.List[string]]@()
  'CallQueueToll|587'     = [System.Collections.Generic.List[string]]@('+15875550201','+15875550202')
  'UserSubscriber|587'    = [System.Collections.Generic.List[string]]@('+15875550001','+15875550002','+15875550003')
}
$global:Orders = @{}
$global:SearchTypes = @('AreaCodeSelection')
function global:Get-CsOnlineTelephoneNumberType { $p=P $args
  'UserSubscriber','UserSubscriberVoiceAndSms','CallQueueToll','AutoAttendantToll' | % { [pscustomobject]@{ NumberType=$_; AllowedSearchType=$global:SearchTypes; RequiresCivicAddress=$false } } }
$global:RefuseOrders = $false
$global:DoneStatus = 'Completed'
$global:HideOrderNumbers = $false
$global:OrderNums = @{}
function global:New-CsOnlineTelephoneNumberOrder { $p=P $args
  if ($global:RefuseOrders) { L "SearchRefused"; return [pscustomobject]@{ Code='InvalidInput'; Message='Error 1123: Before moving forward, please complete your customer verification information in the TAC portal.' } }
  $code = if ($p.AreaCode) { "$($p.AreaCode)" } elseif ($p.NumberPrefix) { "$($p.NumberPrefix)".Substring(1) } else { '403' }
  $key = "$($p.NumberType)|$code"; $stock = $global:PilotStock[$key]; $got = @()
  if ($stock) { $got = @($stock | Select-Object -First ([int]$p.Quantity)); foreach ($g in $got) { [void]$stock.Remove($g) } }
  $id = [guid]::NewGuid().ToString()
  $global:Orders[$id] = [pscustomobject]@{ Id=$id; Status=$(if ($got.Count) { 'Reserved' } else { 'Error' }); ErrorCode=$(if ($got.Count) { 'NoError' } else { 'NoInventory' }); NumberType=$p.NumberType; Quantity=$p.Quantity
    TelephoneNumber=@($got | % { [pscustomobject]@{ TelephoneNumber=$_; Location='Calgary' } }) }
  $global:OrderNums[$id] = @($got)
  if ($global:HideOrderNumbers) { $o=$global:Orders[$id]; $global:Orders[$id] = [pscustomobject]@{ Id=$o.Id; Status=$o.Status; ErrorCode=$o.ErrorCode; NumberType=$o.NumberType; Quantity=$o.Quantity; Results=@($got | % { [pscustomobject]@{ Tn=$_ } }) } }
  L "SearchOrder $($p.NumberType) code=$code qty=$($p.Quantity) got=$($got.Count) civic=$($p.CivicAddressId)"; $id }
function global:Get-CsOnlineTelephoneNumberOrder { $p=P $args; $global:Orders[$p.OrderId] }
function global:Complete-CsOnlineTelephoneNumberOrder { $p=P $args; $o=$global:Orders[$p.OrderId]; $o.Status=$global:DoneStatus
  $cap = if ($o.NumberType -like 'UserSubscriber*') { 'UserAssignment' } else { 'VoiceApplicationAssignment' }
  foreach ($n in $global:OrderNums[$p.OrderId]) { $T.Numbers[$n] = $cap }; L "CompleteOrder $($o.NumberType) $(@($global:OrderNums[$p.OrderId]) -join ',')" }
function global:Clear-CsOnlineTelephoneNumberOrder { $p=P $args; $global:Orders[$p.OrderId].Status='Cancelled'; L "ClearOrder" }
function global:New-CsOnlineTelephoneNumberReleaseOrder { throw 'The scripts must never release numbers on their own' }
