#Requires -Version 7.2
# Frozen page responses, no live LLM or web access. Run with a provisioned
# CPU model and runtime, or pass -LexicalOnly to exercise the baseline.
[CmdletBinding()]
param([string]$Runvil = "runvil", [switch]$LexicalOnly)
$ErrorActionPreference = 'Stop'
$source = Join-Path $PSScriptRoot '../briefer.md'
$prompt = (Get-Content -LiteralPath $source -Raw).Replace("`r`n", "`n")
# require() resolves from the current prompt. Include the actual library
# verbatim so these checks always exercise Briefer's production callbacks.
$start = $prompt.IndexOf("## Lib`n")
$library = $prompt.Substring($start)
$fixture = @'
---
name: briefer-retrieval-fixture
description: Check source and citation isolation without a provider
runvil: 0
uses: [urls, rag]
---

# Frozen pages

## Research

```lua
rag.create("raw",{method=args.text,chunk_chars=900,overlap=150})
local rows = tasks.fanout("Collect", {"2024","2025"})
var.first = json.decode(rows[1].text)
var.second = json.decode(rows[2].text)
```

### Collect

```lua
local lib = require("/Lib")
local old = "In 2024 Delta reported revenue of $31.2 million."
local correction = "In 2025 Delta North reported $13.2 million, not $31.2 million."
local quote = item=="2024" and old or correction
local url = "https://example.org/disclosure"
local prefix = "🧭 Élodie. "
local page = lib.index("url: "..url.."\ntruncated: false\nextraction: readability\n\n"..prefix..quote)
local f = assert(lib.match(page,"Revenue",quote))
assert(f.source==url and f.document==page.id and f.quote==quote)
assert(f.quote_start==1+utf8.len(prefix) and f.quote_end==utf8.len(prefix..quote))
assert(not lib.match(page,"Wrong version",item=="2024" and correction or old))
assert(not lib.match(page,"Blank"," "))
assert(not lib.match(page,"Invented","$999"))
assert(not lib.match(nil,"No page",quote))
return json.encode(f)
```

## Check

```lua
local lib = require("/Lib")
local a,b = var.first,var.second
assert(a.document ~= b.document and a.source==b.source)
for _,f in ipairs({a,b}) do
  local h = rag.query("raw","Delta 2025 revenue correction",{id=f.document,top_k=1})[1]
  assert(h and h.text:find(f.quote,1,true))
  local cached = assert(lib.match(h,f.fact,f.quote))
  assert(cached.document==f.document and cached.source==f.source)
  assert(cached.quote_start==f.quote_start and cached.quote_end==f.quote_end)
end
assert(not lib.index("HTTP error: status 403"))
assert(not lib.index("url: "..a.source.."\n\nMissing envelope"))
local function page(body)
  return lib.index("url: "..a.source.."\ntruncated: false\nextraction: plain\n\n"..body)
end
assert(not page("   "))
local prefix = string.rep("Paper mill revenues reached EUR 123 million. ",80)
local quote = "Directors alone can dismiss CEOs."
local p = page(prefix..quote)
assert(not lib.match(p,"Oversized",p.text))
local hit = rag.query("raw","Directors dismiss CEOs",{id=p.id,top_k=1})[1]
local f = assert(lib.match(hit,"Directors",quote))
assert(f.quote_start==utf8.len(prefix)+1)
if args.text=="hybrid" then
  local results = rag.query("raw","Who may replace an executive?",{id=p.id,top_k=2})
  assert(lib.match(results[1],"Replacement",quote) or lib.match(results[2],"Replacement",quote))
end
rag.create("supported",{method=args.text})
rag.add("supported",b.quote,{id="F1",url=b.source})
local hits=rag.query("supported","Delta revenue",{top_k=3})
assert(#hits==1 and hits[1].id=="F1" and hits[1].text==b.quote)
assert(not lib.accept(b,{status="unsupported"}))
assert(not lib.accept(b,{status="unchecked"}))
assert(not lib.accept(b,{status="narrowed",repair=" "}))
assert(lib.accept(b,{status="supported"}).fact==b.fact)
local narrow=lib.accept(b,{status="narrowed",repair="Delta North corrected the amount."})
assert(b.fact=="Revenue" and narrow.fact~=b.fact)
assert(narrow.document==b.document and narrow.quote==b.quote and narrow.source==b.source)
local facts={b}
assert(not lib.render("Nothing cited.",facts))
assert(not lib.render("Invented [F2].",facts))
assert(not lib.render("External [F1](https://example.org/fake)",facts))
local rendered = assert(lib.render("Correction [F1]. Repeated [F1].",facts))
local _,count = rendered:gsub("%[F1%]:","")
assert(count==1 and rendered:find(b.source,1,true))
local pair=assert(lib.render("Compare [F1][F2].",{a,b}))
assert(pair:find("[F1][][F2][]",1,true))
return json.encode({mode=args.text,versions=true,offsets=true,citations=true})
```
'@

& $Runvil $source --check --offline --no-keyring --input '{"text":"fixture"}'
if ($LASTEXITCODE -ne 0) { throw "Briefer default check failed" }
$modes = if ($LexicalOnly) { @('lexical') } else { @('lexical','hybrid') }
foreach ($mode in $modes) {
    $inputJson = @{text="fixture"; retrieval=$mode} | ConvertTo-Json -Compress
    & $Runvil $source --check --offline --no-keyring --input $inputJson
    if ($LASTEXITCODE -ne 0) { throw "Briefer check failed for $mode" }
    "$fixture`n`n$library" | & $Runvil - --offline --no-keyring --input $mode
    if ($LASTEXITCODE -ne 0) { throw "Evidence checks failed for $mode" }
}
