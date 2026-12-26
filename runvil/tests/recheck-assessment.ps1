#Requires -Version 7.2
# Apply Briefer's actual operating rules to the saved observations, offline.
[CmdletBinding()]
param([Parameter(Mandatory)][string[]]$Store, [string]$Runvil = "runvil")
$ErrorActionPreference = 'Stop'
$source = Join-Path $PSScriptRoot '../briefer.md'
$prompt = (Get-Content -Raw -LiteralPath $source).Replace("`r`n", "`n")
function Get-AssessmentLibrary([string]$name,[string]$next) {
    $start = $prompt.IndexOf("## $name`n")
    if ($start -lt 0) { throw "Missing library $name" }
    $end = $prompt.IndexOf("## $next`n", $start)
    if ($end -le $start) { throw "Missing section $next" }
    $prompt.Substring($start,$end-$start)
}
$check = @'
---
name: briefer-assessment-check
description: Reapply the operating rubric to a saved packet
runvil: 0
---

# Verify a saved assessment

## Check

```lua
local lib=require("/Analysis Tools")
local data=json.decode(args.text)
local packet,saved=data.evidence.packet,data.assessment
local id=packet.id
packet.id=nil
assert(lib.fingerprint(packet)==id and id==saved.packet_id,"Packet mismatch")
assert(packet.as_of==saved.as_of,"Date mismatch")
local levels={}
for i,f in ipairs(packet.facts) do
  assert(i==f.id,"Evidence numbering changed")
  levels[i]=f.status
end
local result=assert(lib.assess(saved.tests,levels))
assert(result.schema==saved.schema,"Rubric version mismatch")
assert(result.prognosis==saved.prognosis,"Rating mismatch")
assert(result.reported==saved.reported,"Provisional flag mismatch")
assert(result.reason==saved.reason,"Explanation mismatch")
return packet.identity.canonical_name.." — "..result.prognosis..
  (result.reported and " (provisional)" or "").." · "..id
```
'@
$lib = Get-AssessmentLibrary 'Lib' 'Analyze'
$analysis = Get-AssessmentLibrary 'Analysis Tools' 'Great Founder Theory'
$temp = New-TemporaryFile
try {
    foreach ($path in $Store) {
        $evidence = Get-Content -Raw -LiteralPath (Join-Path $path 'evidence.json')
        $rating = Get-Content -Raw -LiteralPath (Join-Path $path 'assessment.json')
        $pair = '{"evidence":' + $evidence + ',"assessment":' + $rating + '}'
        @{text=$pair} | ConvertTo-Json -Compress | Set-Content -LiteralPath $temp.FullName -Encoding utf8NoBOM
        "$check`n`n$lib`n`n$analysis" | & $Runvil - --offline --no-keyring --input-file $temp.FullName
        if ($LASTEXITCODE -ne 0) { throw "Assessment check failed for $path" }
    }
} finally {
    Remove-Item -LiteralPath $temp.FullName
}
