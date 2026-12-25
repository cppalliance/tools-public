"""Exercise the actual Mark.md Lua ledger offline using the Runvil CLI."""
import subprocess
import sys
import tempfile
from pathlib import Path

from score import HERE, read, validate

TEST = r'''
# Ledger checks

## Check

```lua
local ledger = require("/Ledger").new("Élan grew 12%. Élan grew 12%.", {"Sales grew 12%."})
local function reject(status, a)
  local before, n = ledger.remaining(), #ledger.rows
  ledger.add(status, a)
  assert(ledger.remaining()==before and #ledger.rows==n)
end
reject("verify", {text="grew", source=1, evidence="grew"})
reject("verify", {text="Élan grew", source=1, evidence="grew 15%"})
reject("verify", {text="Élan grew", source=2, evidence="grew"})
reject("verify", {text="Élan gr", source=1, evidence="grew"})
reject("nonfactual", {text="Élan grew 12%.", reason="glue"})
reject("unsupported", {text="Élan", reason=" "})
ledger.add("unsupported", {text="Élan", reason="No name in excerpt."})
assert(ledger.remaining()=="grew 12%. Élan grew 12%.")
reject("verify", {text="Élan grew 12%.", source=1, evidence="grew"})
ledger.add("verify", {text="grew 12%.", source=1, evidence="grew 12%."})
assert(ledger.remaining()=="Élan grew 12%.")
ledger.add("unsupported", {text="Élan", reason="No name in excerpt."})
ledger.add("verify", {text="grew 12%.", source=1, evidence="grew 12%."})
assert(ledger.remaining()=="" and #ledger.rows==4 and ledger.rows[2].offset==7)
assert(ledger.rows[1].last==5 and ledger.rows[3].first>ledger.rows[1].last)
return "passed"
```

'''

with tempfile.TemporaryDirectory() as tmp:
    prompt = Path(tmp)/"Test.md"
    src = (HERE/"Mark.md").read_text(encoding="utf8")
    prompt.write_text("---\nname: audit-test\ndescription: Ledger checks\nrunvil: 0\n---\n"
                      + TEST + "## Ledger\n" + src.split("## Ledger\n")[1], encoding="utf8")
    result = subprocess.run([sys.argv[1], str(prompt), "--offline", "--no-keyring"],
                            capture_output=True, encoding="utf8")
    assert result.returncode == 0 and result.stdout.strip() == "passed", (result.stderr, result.stdout)

fixture = read(HERE/"input.json")
empty = {"draft": fixture["draft"], "annotations": [], "unchecked": fixture["draft"]}
assert set(validate(empty, fixture)) == {"unchecked"}
try:
    validate(dict(empty, unchecked=""), fixture)
except AssertionError:
    pass
else:
    raise AssertionError("Omitted text was treated as checked")
print("Ledger and early-stop checks passed.")
