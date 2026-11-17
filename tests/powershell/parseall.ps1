$bad = 0
foreach ($f in Get-ChildItem (Join-Path $PSScriptRoot "../../src/templates/*.ps1.txt")) { $t=$null;$e=$null; [System.Management.Automation.Language.Parser]::ParseInput((Get-Content $f -Raw), [ref]$t, [ref]$e) | Out-Null; if ($e.Count) { $bad++; "$($f.Name): $($e.Count) parse errors"; $e | Select -First 3 | % { "  L$($_.Extent.StartLineNumber): $($_.Message)" } } }
"templates checked: $(@(Get-ChildItem (Join-Path $PSScriptRoot "../../src/templates/*.ps1.txt")).Count), with errors: $bad"
