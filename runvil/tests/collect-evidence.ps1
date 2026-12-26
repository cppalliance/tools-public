#Requires -Version 7.2
# Run the real Scout templates and section checks without a model or network.
[CmdletBinding()]
param([string]$Runvil = 'runvil')
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$path = Join-Path $root 'CollectEvidence.md'
$prompt = (Get-Content -Raw -LiteralPath $path).Replace("`r`n", "`n")
$original = (Get-Content -Raw -LiteralPath (Join-Path $root 'briefer.md')).Replace("`r`n", "`n")
function Get-PromptSpan([string]$body, [string]$start, [string]$end) {
    $a = $body.IndexOf($start)
    $b = $body.IndexOf($end, $a)
    if ($a -lt 0 -or $b -le $a) { throw "Missing $start or $end" }
    $body.Substring($a, $b-$a)
}
$scout = Get-PromptSpan $original "### Tracks`n" "### Scout`n"
if ($scout -cne (Get-PromptSpan $prompt "### Tracks`n" "### Scout`n")) {
    throw 'Research tracks diverged from Briefer'
}
$caller = @'
---
name: evidence-caller
description: Check the single-argument subprompt interface
runvil: 0
prompts: [CollectEvidence.md]
---
# Calling prompt

## Call

```lua
return execute("CollectEvidence.md", {subject=" "})
```
'@
$callFile = Join-Path ([IO.Path]::GetTempPath()) ("collect-" + [guid]::NewGuid() + ".md")
try {
    Set-Content -LiteralPath $callFile -Value $caller
    $result = & $Runvil $callFile --include-dir $root --offline --no-keyring
} finally {
    Remove-Item -LiteralPath $callFile
}
if ($LASTEXITCODE -ne 0 -or $result -notmatch 'Which subject') { throw 'Child call failed' }

$fixture = @'
## Research

```lua
local lib=require("/Lib")
var.entity=args.subject
var.as_of=sys.when
var.identity={domain="Services",summary=args.description}
var.plan={depth="quick",min_searches=1,max_searches=2,limits={"public only"},
  sources={"https://example.org/lead"},tracks={["2"]={focus=args.guidance}}}
local tracks=prompt.section("/Research/Tracks","list").items
assert(#tracks==8)
for i,r in ipairs(tasks.fanout("Scout",tracks)) do
  assert(r.ok and r.text:find(args.description,1,true) and r.text:find("public only",1,true))
  assert((r.text:find(args.guidance,1,true)~=nil)==(i==2))
  assert((r.text:find("example.org/lead",1,true)~=nil)==(i==8))
end
local sources=lib.gather(1,1,{})
local search=sources.search({query="record"})
assert(sources.fetch({url="https://example.org/filing.PDF?date=2025"}):find("HTML"))
assert(sources.fetches==0)
local blocked=sources.fetch({url="https://example.org/blocked"})
assert(blocked:find("403") and sources.readable==0 and sources.fetches==1)
local page=sources.fetch({url="https://example.org/document"})
assert(#sources.raw==3 and sources.readable==1 and #page<300 and page:find("Saved",1,true))
assert(sources.raw[3]:find("Last line.",1,true) and #sources.raw[3]>5000)
assert(not page:find("Last line.",1,true) and sources.urls[1]=="https://example.org/document")
assert(search:find("The entire result.",1,true) and not search:find("extra_snippets",1,true))
assert(sources.raw[1]:find("extra_snippets",1,true))
assert(lib.prefix("café",4)=="café" and lib.prefix("café delta",4)=="café")
assert(sources.pages["https://example.org/document"])
sources.candidate("https://example.org/document","duplicate")
sources.candidate("https://example.org/file.pdf?x=1","not readable")
assert(#sources.candidates==1)
assert(sources.fetch({url=sources.candidates[1]}):find("limit"))
local q=lib.query("A"..string.rep("文🙂",1400).."Z")
assert(#q<=400 and utf8.len(q) and q:sub(1,1)=="A" and q:sub(-1)=="Z")
assert(lib.query("short")=="short")
local a,b="https://example.org/alpha_(firm)","https://other.example/beta"
local pages={}
rag.create("sources",{method="lexical"})
pages[a]=rag.add("sources","Alpha opened in 2018.",{url=a}).id
pages[b]=rag.add("sources","Beta opened in 2024.",{url=b}).id
local parts=lib.split("# Alpha\n\n## History\n[Alpha opened]("..a..") in 2018.\n\n## Change\n[Beta opened]("..b..") in 2024.")
assert(#parts==2)
local check,keys=lib.check("Verify",parts[1],pages)
assert(#keys==1 and keys[1]==a and check:find("[Alpha opened](P1)",1,true))
assert(lib.expand("[term](P1)",keys)=="[term]("..a..")")
assert(not lib.publish("## History\n"..lib.expand("[invented](P9)",keys),pages))
local with_extra,extended=lib.check("Verify",parts[1],pages,{url=b,text="Beta opened in 2024."})
assert(#extended==2 and extended[2]==b and with_extra:find("P2 "..b,1,true))
local fallback=lib.fallback("Alpha opened",pages)
assert(#fallback>0 and fallback[1]==a)
local long_text=string.rep("Résumé — 2024. ",800).."[Alpha]("..a..")"
local checked=lib.check("Verify",long_text,pages)
assert(checked:find("Résumé — 2024.",1,true) and checked:find("[Alpha](P1)",1,true))
assert(#checked>#long_text-#a)
assert(check:find("Alpha opened in 2018.",1,true) and not check:find("Beta",1,true))
local review="## History\nEstablished [Alpha opened]("..a..") in 2018.\nReported The [second paper]("..b..") reported further work."
  .."\n\nCorroborated Both [accounts]("..a..") [agree]("..b..") on the year."
  .."\nDisputed The [first]("..a..") and [second]("..b..") accounts differ on the day."
  .."\nUnknown The [register]("..a..") gives no closing date."
local report,status,bad=lib.publish(review,pages)
assert(report and status and bad==0)
for _,level in ipairs({"Established","Corroborated","Reported","Disputed","Unknown"}) do
  assert(report:find(' "'..level..'")',1,true) and status:find("**"..level.."** ",1,true))
end
assert(report:find('[Alpha opened]('..a..' "Established") in 2018. The',1,true))
assert(report:find("work.\n\nBoth",1,true))
assert(not report:find("**",1,true) and status:find("]("..a..")",1,true))
assert(select(2,report:gsub(' "Corroborated"%)',''))==2)
local compact,outline=lib.publish("## History\nReported [Alpha]("..a..") opened [in 2018]("..a..").",pages)
assert(compact=='## History\n\n[Alpha]('..a..' "Reported") opened in 2018.')
assert(outline=="## History\n\n**Reported** [Alpha]("..a..") opened in 2018.")
local same="https://www.example.org/another"
pages[same]="same-site"
for _,line in ipairs({
  "Established [A](https://example.org/missing)",
  "Reported [Source 1]("..a..")",
  "Unknown No evidence",
  "Established [Good]("..a..") [12]",
  "Unclear [date]("..a..")",
  "[Missing status]("..a..")",
  "Corroborated [One]("..a..") [copy]("..a..")",
  "Corroborated [One]("..a..") [copy]("..same..")",
  "Disputed [One]("..a..") [bad](P9)",
  "Established [Good]("..a..") https://example.org/unlinked"
}) do
  local kept,marked,rejected=lib.publish(review.."\n"..line,pages)
  assert(kept==report and marked==status and rejected==1,line)
end
assert(not lib.publish("## History\nEstablished "..lib.expand("[invented](P9)",keys),pages))
assert(not lib.publish("## History\nReported [A]("..a..")\n## Extra",pages))
assert(not lib.publish("OMIT",pages))
local repaired=lib.review("Verify",parts[1],pages)
assert(repaired=="## History\nReported [Alpha opened]("..a..") in 2018.")
assert(lib.review("Find date",parts[1],pages)=="SEARCH date of opening")
return "Eight Scout assignments, source isolation, evidence statuses and report links passed."
```

'@
$fixture = (Get-PromptSpan $prompt '---' "## Prepare`n") + $fixture + "`n`n" + $prompt.Substring($prompt.IndexOf("### Tracks`n"))
$fixture = $fixture.Replace("local task=prose", "local task=prose`ndo return prose end")
$fixture = $fixture.Replace('local M = {}', @'
local M = {}
local models={infer=function(prompt)
  if prompt:find("No searches.",1,true) then return "## History\nReported [Alpha opened](P1) in 2018." end
  if prompt:find("Find date",1,true) then return "SEARCH date of opening" end
  return "## History\nCorroborated [Alpha opened](P1) in 2018."
end}
local tools=setmetatable({call=function(name,args)
  if name=="web/search" then return '{"results":[{"url":"https://example.org/document","description":"The entire result.","extra_snippets":["extra text"]}]}' end
  assert(name=="web/fetch" and args.full==true and not args.max_chars)
  if args.url:find("blocked") then return "HTTP 403" end
  return "url: https://example.org/document\ntruncated: false\nextraction: text\n\nFirst line.\n"..string.rep("Full body. ",500).."Last line."
end},{__index=tools})
local rag={add=function() return {id="test-document"} end,context=rag.context,query=rag.query}
'@)
$request = '{"subject":"Alpha","description":"The ferry service. Exclude the railway.","guidance":"Who appoints its board?"}'
$fixture | & $Runvil - --offline --no-keyring --input $request
if ($LASTEXITCODE -ne 0) { throw 'Evidence fixture failed' }
