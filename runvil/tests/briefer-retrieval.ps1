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
$end = $prompt.IndexOf("## Great Founder Theory`n")
if ($start -lt 0 -or $end -le $start) { throw "Expected Briefer library section" }
$library = $prompt.Substring($start, $end - $start)

# Exercise the actual editor and verifier callbacks without a model.
$editor = $prompt.IndexOf('local web = lib.offer_web(4, 2, seen')
$editorEnd = $prompt.IndexOf('local fact = lib.schema({', $editor)
$verify = $prompt.IndexOf('local checked, fetched, extra =')
$verifyEnd = $prompt.IndexOf('lib.ballot(item,', $verify)
# Retain the generated tool handles for direct calls from the test.
$handles = @'
local lib, callbacks = {}, {}
for key, value in pairs(require("/Lib")) do lib[key] = value end
function lib.offer(name, desc, fields, fn)
  callbacks[name] = tools.adhoc({name=name, description=desc, parameters=lib.schema(fields)},fn)
end
'@
$fixture = @'
---
name: briefer-retrieval-fixture
description: Compare evidence from fixed successful and unsuccessful Web Pack responses
runvil: 0
uses: [web, std, urls, lexical, rag]
---

# Frozen pages

## Research

```lua
var.hybrid = args.text == "hybrid"
if var.hybrid then
  rag.create("sources", {method="hybrid", chunk_chars=900, overlap=150})
  var.source_index = "sources"
end
local rows = tasks.fanout("Collect", {"2024","2025"})
var.first = json.decode(rows[1].text)
var.second = json.decode(rows[2].text)
```

### Collect

```lua
local lib = require("/Lib")
local url = "https://example.org/disclosure"
local old = "In 2024 Delta reported revenue of $31.2 million."
local correction = "In 2025 Delta reported revenue of $13.2 million, not $31.2 million. Delta North was a separate firm."
local body = item == "2024" and old or correction
local sources, seen, pages = json.array(), {}, {}
lib.record_page(sources, seen, "https://example.org/redirect",
  "url: "..url.."\ntruncated: false\nextraction: readability\n\n"..body, var.source_index, pages)
local web = {sources=sources, pages=pages}
local excerpt = assert(lib.support(web, url, "amount", body))
assert(excerpt.page == body and excerpt.quote == body and excerpt.quote_start == 1)
assert(not var.hybrid or excerpt.document == sources[1].id)
assert(not lib.support(web, url, "wrong source", item=="2024" and correction or old))
assert(not lib.support(web, url, "blank", "  "))
assert(seen[url] and seen["https://example.org/redirect"])
return json.encode(sources)
```

## Shared sources

```lua
if var.hybrid then
  -- TEST_HANDLES
  local seen, checks, notes = {}, {}, {}
  -- EDITOR_CALLBACKS
  assert(web.before_web())
  local result = json.decode(tools.call(callbacks.evidence_leads, {query="Delta 2025 revenue correction"}))
  assert(#result.passages == 2 and web.before_web())
  messages:assistant("Read the cached correction.")
  assert(not web.before_web())
  local number
  for _, p in ipairs(result.passages) do
    if p.text:find("2025") then number = p.passage end
  end
  assert(number)
  local cite = {passage=number, fact="Delta reported $13.2 million for 2025.",quote="$999"}
  tools.call(callbacks.cite_passage, cite)
  assert(#checks == 0)
  cite.quote = "not $31.2 million"
  assert(tools.call(callbacks.cite_passage,cite) == "Observation 1")
  assert(checks[1].excerpt.document == var.second[1].id)
  assert(checks[1].source == "https://example.org/disclosure")
  assert(checks[1].excerpt.page:find("Delta North"))
  assert(not next(seen) and web.fetches == 0 and web.searches == 0)
end
```

## Verify

```lua
if var.hybrid then
  -- TEST_HANDLES
  local item = {{id=1,source="https://example.org/disclosure",fact="Delta 2025 revenue",
    excerpt={document=var.first[1].id}}}
  -- VERIFY_CALLBACKS
  local response = json.decode(tools.call(callbacks.read_source,{id=1}))
  assert(#response.cached == 1 and response.cached[1].document == var.first[1].id)
  assert(response.cached[1].page:find("2024") and not response.cached[1].page:find("2025"))
  assert(tools.call(callbacks.read_source,{id=1}):find("Read the cached passages",1,true))
  assert(not fetched)
end
```

## Editor

```lua
local lib = require("/Lib")
local url = "https://example.org/disclosure"
local alias = "https://example.org/redirect"
local fact = "Delta reported revenue of $31.2 million"
local first = lib.excerpt(var.first, url, fact)
local second = lib.excerpt(var.second, url, fact)
assert(first.page:find("2024") and not first.page:find("2025"))
assert(second.page:find("2025") and second.page:find("not $31.2 million",1,true))
assert(not second.page:find("2024") and second.page:find("Delta North"))
assert(not next(lib.excerpt(var.first, alias, fact)))
assert(not first.snippets and not second.snippets)
if var.hybrid then
  assert(var.first[1].id ~= var.second[1].id)
  assert(not second.page:find("url: ",1,true))
end

local mine, seen = json.array(), {}
local function receive(body)
  lib.record_page(mine, seen, url,
    "url: "..url.."\ntruncated: false\nextraction: plain\n\n"..body, var.source_index)
end
if var.hybrid then
  local passages = {}
  local leads = json.decode(lib.leads("sources", fact, passages)).passages
  assert(#leads == 2 and leads[1].url == url and leads[2].url == url)
  assert(#json.decode(lib.leads("sources",fact,passages)).passages == 0)
  for _, lead in ipairs(leads) do
    local hit = passages[lead.passage]
    local quote = "not $31.2 million"
    if hit.id == var.second[1].id then
      assert(lib.matches(hit,quote))
      local evidence = lib.passage(hit,quote)
      assert(evidence.document == var.second[1].id and evidence.page == lead.text)
      assert(evidence.chunk == 1 and evidence.quote == quote)
    else
      assert(not lib.matches(hit,quote))
    end
    assert(not lib.matches(hit," ") and not lib.matches(hit,"$100 million"))
  end
  assert(not lib.matches(passages[8],"unknown"))
  assert(not lib.check_urls({url}, seen))
  assert(not next(lib.excerpt(mine, url, fact)))
end
lib.record_page(mine, seen, url, "HTTP error: status 403", var.source_index)
lib.record_page(mine, seen, url, "url: "..url.."\n\nMissing envelope", var.source_index)
receive("   \n")
assert(#mine == 0 and not seen[url])
-- The answer sits beyond the excerpt budget, after several unrelated windows.
receive(string.rep("Paper mill revenues reached EUR 123 million. ", 80)
  .. "Directors alone can dismiss CEOs.")
local paraphrase = lib.excerpt(mine, url, "Who may replace an executive?")
if var.hybrid then
  assert(paraphrase.page and paraphrase.page:find("Directors alone",1,true))
  assert(utf8.len(paraphrase.page) <= 1900)
  receive("The board lost that right in May. Investors now elect officers.")
  local updated = lib.excerpt(mine, url, "Directors alone can dismiss CEOs")
  assert(updated.page:find("Investors",1,true) and not updated.page:find("Directors",1,true))
else
  assert(not paraphrase.page)
end
local hits = {json.encode({results={{url=alias,description="Delta reduced its forecast.",
  extra_snippets={"The revised forecast was lower."}}}})}
local excerpt = lib.excerpt(hits, alias, "Delta forecast")
assert(excerpt.snippets:find("forecast") and not excerpt.page and utf8.len(excerpt.snippets) <= 1800)
assert(not next(lib.excerpt(hits, url, "Delta forecast")))
assert(not next(lib.excerpt(hits, alias, "zoology")))

mine = json.array()
receive(string.rep("Cost was €123 in September. ",320))
local quote = "Élodie reported €123 (net) for June."
local body = string.rep("🧭",2100)..quote..string.rep("ø",2100)
local web = {pages={[url]={body=body}}, sources={}}
local exact = assert(lib.support(web,url,"June amount",quote))
assert(exact.quote_start == 2101 and exact.quote_end == 2100+utf8.len(quote))
assert(exact.page:find(quote,1,true) and utf8.len(exact.page)==1900)
assert(not lib.support(web,url,"invented","€999"))
assert(not lib.support(web,url,"oversize",body))
local search = {pages={},sources=hits}
assert(lib.support(search, alias, "Delta forecast", "").snippets)
assert(not lib.support(search, alias, "Delta forecast", "unseen page"))
local long = lib.excerpt(mine, url, "September cost €123")
assert(long.page:find("€123") and utf8.len(long.page) <= 1900)
-- Check the actual final renderer, including the generated audit.
local v = {entity="Delta", identity={domain="Manufacturing"}, synthesis={},
  headings={"Executive Summary","The Subject","The Landscape","Structural Assessment",
    "Institutional Health","Economic Position","External Exposure","Predictions"},
  links={S1=url}, outcomes={}, findings={}, compounds={}, compounds_killed=0,
  orbit_actors={}, actor_candidates=0}
local function report(link)
  local parts = {"**Verdict:** Delivery remains uncertain."}
  for _,name in ipairs(v.headings) do
    parts[#parts+1] = "## "..name.."\n\n"..(name=="The Subject" and link or "Observation.")
  end
  return lib.finish(v, table.concat(parts,"\n\n"), {}, "2026-01-02","fixture",false)
end
local body = assert(report("Delta [corrected its revenue][S1]."))
assert(body:find("Delta [corrected its revenue](<"..url..">).",1,true))
assert(body:find("## Audit Trail",1,true) and not body:find("[S1]",1,true))
assert(not report("Delta [source 1][S1]."))
assert(not report("Delta [F1][S1]."))
assert(not report("Delta [1][S1]."))
assert(report("Delta opened in [2024][S1]."))
assert(not report("Delta [updated its results][S1] [F4]."))
assert(not report("Delta [updated its results][S2]."))
return json.encode({mode=args.text, isolated=true, paraphrase=paraphrase.page ~= nil,
  chars=utf8.len(long.page), snippets=true})
```
'@

$fixture = $fixture.Replace('-- TEST_HANDLES', $handles)
$fixture = $fixture.Replace('-- EDITOR_CALLBACKS', $prompt.Substring($editor,$editorEnd-$editor))
$fixture = $fixture.Replace('-- VERIFY_CALLBACKS', $prompt.Substring($verify,$verifyEnd-$verify))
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
