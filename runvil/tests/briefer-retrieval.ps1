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
local sources, seen = json.array(), {}
lib.record_page(sources, seen, "https://example.org/redirect",
  "url: "..url.."\ntruncated: false\nextraction: readability\n\n"..body, var.source_index)
assert(seen[url] and seen["https://example.org/redirect"])
return json.encode(sources)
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
  local leads = json.decode(lib.leads("sources",fact)).untrusted_leads
  assert(#leads == 2 and leads[1].url == url and leads[2].url == url)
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
local long = lib.excerpt(mine, url, "September cost €123")
assert(long.page:find("€123") and utf8.len(long.page) <= 1900)
return json.encode({mode=args.text, isolated=true, paraphrase=paraphrase.page ~= nil,
  chars=utf8.len(long.page), snippets=true})
```
'@

$modes = if ($LexicalOnly) { @('lexical') } else { @('lexical','hybrid') }
foreach ($mode in $modes) {
    $inputJson = @{text="fixture"; retrieval=$mode} | ConvertTo-Json -Compress
    & $Runvil $source --check --offline --no-keyring --input $inputJson
    if ($LASTEXITCODE -ne 0) { throw "Briefer check failed for $mode" }
    "$fixture`n`n$library" | & $Runvil - --offline --no-keyring --input $mode
    if ($LASTEXITCODE -ne 0) { throw "Evidence checks failed for $mode" }
}
