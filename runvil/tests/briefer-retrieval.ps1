#Requires -Version 7.2
# Same collector as the standalone prompt, plus the handoff into diagnosis.
[CmdletBinding()]
param([string]$Runvil = "runvil", [switch]$LexicalOnly)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$source = Join-Path $root 'briefer.md'
$prompt = (Get-Content -Raw -LiteralPath $source).Replace("`r`n", "`n")
$collector = (Get-Content -Raw -LiteralPath (Join-Path $root 'CollectEvidence.md')).Replace("`r`n", "`n")
function Get-BrieferSpan([string]$start, [string]$end) {
    $a = $prompt.IndexOf("$start`n")
    if ($a -lt 0) { throw "Missing $start" }
    $b = $prompt.IndexOf("$end`n", $a)
    if ($b -lt 0) { throw "Missing $end" }
    $prompt.Substring($a,$b-$a)
}
$copy = Get-BrieferSpan '## Research' '## Analyze'
if ($copy.TrimEnd() -cne $collector.Substring($collector.IndexOf("## Research`n")).TrimEnd()) {
    throw 'Briefer collection diverges from CollectEvidence.md'
}
$theoryStages = @('Evaluate','Challenge','Synthesis','Verdict','Brief','Review')
$levelStages = $theoryStages + @('Classify','Operating Evidence','Direction','Compounds','Challenge Compounds','Dark Influence','Verify Actors')
foreach ($stage in $levelStages) {
    $section = [regex]::Match($prompt, "(?ms)^#{2,3} $stage\n.+?(?=^##)").Value
    if (!$section.Contains('messages:system(prompt.section("/Evidence Levels"))')) {
        throw "Missing evidence levels in $stage"
    }
    if ($stage -in $theoryStages -and !$section.Contains('messages:system(prompt.section("/Founder Lens"))')) {
        throw "Missing founder lens in $stage"
    }
}
if ($copy.Contains('/Founder Lens') -or $copy.Contains('/Evidence Levels')) {
    throw "Keep downstream theory and instructions out of collection"
}

$operating = Get-BrieferSpan '## Operating Evidence' '## Verdict'
if ($operating.Contains('var.findings') -or $operating.Contains('var.plan') -or
    $operating.Contains('var.synthesis') -or $operating.Contains('context.md')) {
    throw "Rate the dated observations independently of the caller, diagnoses and writer"
}

$library = (Get-BrieferSpan '## Lib' '## Analyze') + (Get-BrieferSpan '## Analysis Tools' '## Great Founder Theory')
$theory = $prompt.Substring($prompt.IndexOf("## Great Founder Theory`n"))
$guides = Get-BrieferSpan '## Evidence Levels' '## Research'
$fixture = @'
---
name: briefer-retrieval-fixture
description: Exercise the evidence and analysis boundary with frozen sources
runvil: 0
uses: [web, std, urls, lexical, rag]
---

# Frozen evidence

## Collect

```lua
var.as_of=sys.when
var.identity={canonical_name="Delta",domain="Paper",is_institution=true}
local dossier=call("../Research")
local a,b="https://example.org/delta_(company)","https://journal.example/news"
local lib=require("/Analysis Tools")
local facts=lib.claims(store.read("status.md"))
assert(dossier:find(' "Established")',1,true))
assert(#facts==5 and facts[1].category=="Operations" and facts[3].category=="Ownership")
assert(facts[1].fact=="Delta reported $31.2 million in 2024." and facts[1].urls[1]==a)
assert(facts[2].id==2 and facts[2].status=="Corroborated" and facts[2].urls[2]==b)
assert(facts[5].status=="Unknown" and #facts[5].urls==1)
lib.write_packet(var,{schema="briefer.evidence.v2",identity=var.identity,as_of=var.as_of,
  facts=facts,references=json.array()})
local packet=json.decode(store.read("evidence.json")).packet
assert(#packet.facts==5 and packet.id==var.packet_id)
assert(#var.known_urls==2 and not var.single_source[1] and not var.single_source[2])
assert(var.single_source[3] and var.single_source[4] and var.single_source[5])
assert(var.links.E1==a and var.links.E2==a and var.links.E2b==b)
assert(not var.links.E1b and not var.links.E6)
assert(lib.has_basis(var.levels,{1}) and lib.has_basis(var.levels,{2}))
assert(lib.has_basis(var.levels,{3,4,5}))
assert(not lib.has_basis(var.levels,{4,5}) and not lib.has_basis(var.levels,{}))

lib.context(var,{market_structure="unknown",operating_mechanism="direct_provider",
  structure_justification="Missing shares",mechanism_justification="Produces paper",overview="Paper mill"})
local record=store.read("context.md")
for i,f in ipairs(facts) do
  assert(record:find("[E"..i.." "..f.status.."]",1,true))
  assert(record:find(f.fact,1,true))
end
-- The model selects evidence IDs. The same observations must always
-- produce the same rating, regardless of the writer or diagnostics.
local function score(changes)
  local t={delivery={},adaptation={},renewal={},loss={},stalled={},hollow={},broken={}}
  for k,v in pairs(changes) do t[k]=v end
  return lib.assess(t,var.levels)
end
assert(score({}).prognosis=="Indeterminate")
assert(score({delivery={1}}).prognosis=="Indeterminate")
assert(score({renewal={1},adaptation={2}}).prognosis=="Indeterminate")
assert(score({delivery={1},adaptation={1}}).prognosis=="Indeterminate")
assert(not score({delivery={1,4},adaptation={3}}))
assert(not score({loss={5}}))
local ready=score({delivery={1},renewal={2},adaptation={3}})
assert(ready.prognosis=="Functional" and not ready.reported)
local limited=score({delivery={1},adaptation={3}})
assert(limited.prognosis=="Functional" and limited.reported)
assert(score({delivery={1},adaptation={2},loss={3}}).prognosis=="Degrading")
assert(score({loss={2},stalled={1}}).prognosis=="Abandoned")
assert(score({stalled={1},broken={2}}).prognosis=="Indeterminate")
assert(score({hollow={2},loss={1},stalled={3}}).prognosis=="Cargo Cult")
assert(score({hollow={1},loss={1},broken={2}}).prognosis=="Terminal")
var.rating=limited

local theory=require("/Great Founder Theory")
assert(#theory.diagnostics==45 and theory.diagnostics[1].name=="Live Player")
assert(#theory.clusters==6)
assert(prompt.section("/Evidence Levels"):find("Corroborated",1,true))
assert(prompt.section("/Founder Lens"):find("Great Founder Theory",1,true))
jump("../Editor")
```

## Research

```lua
rag.create("sources",{method=args.text,chunk_chars=900,overlap=150})
local matches=tasks.fanout("Collect",{"2024","2025"})
local a,b="https://example.org/delta_(company)","https://journal.example/news"
local lib=require("/Lib")
local facts={"Delta reported $31.2 million in 2024.","In 2025 Delta reported $13.2 million, not $31.2 million."}
for i,year in ipairs({"2024","2025"}) do
  local question="## Operations\n[Delta reported revenue]("..a..") in "..year
  local body,keys=lib.check("Check date",question,{[a]=matches[i].text})
  assert(#keys==1 and keys[1]==a and body:find(facts[i],1,true))
  assert(not body:find(facts[3-i],1,true))
  assert(not body:find("truncated: ",1,true))
end
local para=string.rep("Paper mill revenues reached EUR 123 million. ",80)
local doc=rag.add("sources",para.."Directors alone can dismiss CEOs.",{url=b})
local answer=rag.context("sources","Who may replace an executive?",{id=doc.id,url=b,top_k=1,max_chars=1900})
if args.text=="hybrid" then assert(answer:find("Directors alone",1,true)) end
local revised=rag.add("sources","The board lost that right in May. Investors now elect officers.",{url=b})
local updated=rag.context("sources","Investors now elect officers",{id=revised.id,url=b,top_k=1,max_chars=1900})
assert(updated:find("Investors",1,true) and not updated:find("Directors",1,true))
local section1="## Operations\nEstablished Delta reported [$31.2 million](P1) in 2024.\nCorroborated [Delta](P1) opened a [new mill](P2)."
local section2="## Ownership\nReported [The company](P1) reported a sale.\nDisputed [Delta](P1) and [the press](P2) differ on the buyer.\nUnknown The [filing](P1) withholds the price."
local articles,marks={},{}
for _,section in ipairs({section1,section2}) do
  local article,mark,errors=lib.publish(lib.expand(section,{a,b}),{[a]=matches[1].text,[b]=doc.id})
  assert(article and mark and errors==0)
  articles[#articles+1],marks[#marks+1]=article,mark
end
store.write("status.md",table.concat(marks,"\n\n"))
return table.concat(articles,"\n\n")
```

### Collect

```lua
local text=item=="2024" and "Delta reported $31.2 million in 2024." or "In 2025 Delta reported $13.2 million, not $31.2 million."
return rag.add("sources",text,{url="https://example.org/delta_(company)"}).id
```

## Editor

```lua
local lib=require("/Analysis Tools")
local url="https://example.org/delta"
-- Check the actual final renderer, including the generated audit.
local v = {entity="Delta", identity={domain="Manufacturing"}, synthesis={},
  headings={"Executive Summary","The Subject","The Landscape","Structural Assessment",
    "Institutional Health","Economic Position","External Exposure","Predictions"},
  links={E1=url,E2=url,E2b=url.."/other"}, outcomes={}, findings={}, compounds={}, compounds_killed=0,
  orbit_actors={}, actor_candidates=0}
local function report(link)
  local parts = {"**Verdict:** Delivery remains uncertain."}
  for _,name in ipairs(v.headings) do
    parts[#parts+1] = "## "..name.."\n\n"..(name=="The Subject" and link or "Observation.")
  end
  return lib.finish(v, table.concat(parts,"\n\n"), {}, "2026-01-02","fixture",false)
end
local body = assert(report("Delta [corrected its revenue][E1]."))
assert(body:find("Delta [corrected its revenue](<"..url..">).",1,true))
assert(body:find("## Audit Trail",1,true) and not body:find("[E1]",1,true))
assert(not report("Delta [source 1][E1]."))
assert(not report("Delta [F1][E1]."))
assert(not report("Delta [1][E1]."))
assert(report("Delta opened in [2024][E1]."))
assert(not report("Delta [updated its results][E1] [F4]."))
assert(not report("Delta [updated its results][E9]."))
assert(not report("Delta [updated its results][E1b]."))
assert(not report("Delta [updated its results][E1] [E2b]."))
assert(not report("Delta [updated its results][S1]."))
local linked=assert(report("[One][E1] and [two][E2] and [three][E2b].\n\n[Four][E1]."))
assert(linked:find("[One](<"..url..">) and two and [three](<"..url.."/other>).",1,true))
assert(linked:find("[Four](<"..url..">).",1,true))

assert(not body:find("Operating assessment",1,true))
v.synthesis={prognosis=var.rating.prognosis,assessment=var.rating}
local assessed=assert(report("Delta [delivered paper][E1]."))
assert(assessed:find('prognosis: "Functional"',1,true))
assert(assessed:find("## Institutional Health\n\n**Operating assessment** — Functional (provisional)",1,true))

return "Packet, retrieval, status, diagnostics, operating rubric and renderer passed for "..args.text
```
'@

& $Runvil $source --check --offline --no-keyring --input '{"text":"fixture"}'
if ($LASTEXITCODE -ne 0) { throw "Briefer default check failed" }
$modes = if ($LexicalOnly) { @('lexical') } else { @('lexical','hybrid') }
foreach ($mode in $modes) {
    $inputJson = @{text="fixture"; retrieval=$mode} | ConvertTo-Json -Compress
    & $Runvil $source --check --offline --no-keyring --input $inputJson
    if ($LASTEXITCODE -ne 0) { throw "Briefer check failed for $mode" }
    "$fixture`n`n$library`n`n$guides`n`n$theory" | & $Runvil - --offline --no-keyring --input $mode
    if ($LASTEXITCODE -ne 0) { throw "Evidence checks failed for $mode" }
}
