---
name: full-page
description: Save one article and test ordered parallel reads of the complete Markdown
runvil: 0
uses: [web]
args:
  type: object
  properties:
    url: {type: string}
    title: {type: string}
  required: [url, title]
---

# Full article

## Fetch

```lua
local receipt, problem = web.fetch_to_store("article.md", args.url)
assert(receipt, problem)
local body = store.read(receipt.path)
local paths = {}
while #body>0 do
  local stop=utf8.offset(body,40001)
  local part=stop and body:sub(1,stop-1) or body
  if stop then
    local cut=part:match(".*\n\n()") or part:match(".*%s()")
    if cut then part=part:sub(1,cut-1) end
  end
  local path="chunk-"..(#paths+1)..".md"
  store.write(path,part)
  paths[#paths+1]=path
  body=body:sub(#part+1)
end
local copies={}
for i,r in ipairs(tasks.fanout("Read",paths)) do
  assert(r.ok and r.text,"Missing chunk "..i)
  copies[i]=r.text
end
assert(table.concat(copies)==store.read(receipt.path),"Incomplete article")
receipt.parts=#copies
return json.encode(receipt)
```

### Read

```lua
local part=store.read(item)
assert(utf8.len(part)<=40000)
return part
```
