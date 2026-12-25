"""Check a saved Mark.md result against the independent fixture and render a review."""
import argparse
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
URL = "https://en.wikipedia.org/w/index.php?oldid=1392762531"
SECTIONS = ["", "", "#Senior_leadership", "#History"]
LABELS = {"verify": "🟢 Supported", "dispute": "🔴 Contradicted",
          "unsupported": "🟠 Unsupported", "nonfactual": "⚪ Connector",
          "unchecked": "🟣 Unchecked"}


def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def validate(result, fixture):
    assert result["draft"] == fixture["draft"]
    draft = result["draft"].encode()
    pos = 0
    statuses = ["unchecked"] * len(draft)
    for mark in result["annotations"]:
        start, end = mark["first"] - 1, mark["last"]
        assert pos <= start < end <= len(draft) and not draft[pos:start].strip()
        assert draft[start:end].decode() == mark["text"] and mark["text"].strip()
        status = mark["status"]
        assert status in LABELS and status != "unchecked"
        if status in ("verify", "dispute"):
            assert 1 <= mark["source"] <= len(fixture["sources"])
            src = fixture["sources"][mark["source"] - 1].encode()
            offset, quote = mark["offset"] - 1, mark["evidence"].encode()
            assert offset >= 0 and quote.strip() and src[offset:offset+len(quote)] == quote
        if status != "verify":
            assert mark["reason"].strip()
        statuses[start:end] = [status] * (end - start)
        pos = end
    assert result["unchecked"].encode() == draft[pos:].lstrip()
    return statuses


def score(draft, statuses, key):
    data = draft.encode()
    for phrase, expected in key.items():
        target = phrase.encode()
        assert data.count(target) == 1, phrase
        start = data.index(target)
        actual = {statuses[start+i] for i, c in enumerate(target) if c not in b" \r\n\t"}
        yield phrase, expected, actual == {expected}, ", ".join(sorted(actual))


def review(path, no_heading=False):
    fixture = read(HERE/"input.json")
    result = read(path)
    key = read(HERE/"key.json")
    if no_heading:
        fixture["sources"][2] = fixture["sources"][2].split("\n\n", 1)[1]
    if "the profile lists" in result["draft"]:
        fixture["draft"] = read(HERE/"clean.json")["draft"]
        key = {phrase: "verify" for phrase in key if key[phrase] == "verify"}
        key.update({"the profile lists": "verify", "Four different people": "verify",
                    "$4.43 billion": "verify"})
    elif "currently employs" not in result["draft"]:
        fixture["draft"] = fixture["draft"].replace("currently employs", "employs")
        key["employs"] = key.pop("currently")
    statuses = validate(result, fixture)
    checks = list(score(result["draft"], statuses, key))
    issues = [c for c in checks if c[1] != "verify"]
    controls = [c for c in checks if c[1] == "verify"]
    hits, kept = [sum(c[2] for c in group) for group in (issues, controls)]
    print(path, "errors", hits, "/", len(issues), "controls", kept, "/", len(controls),
          "unchecked", len(result["unchecked"]), "mismatches", [c for c in checks if not c[2]])
    out = [f"# Bloomberg L.P. · Trial {path.stem}",
           ("Test paragraph with intentional errors. " if issues else "Corrected control. ") +
           "The excerpts come from "
           f"[one Wikipedia revision]({URL}). The marks below are the verifier’s judgments.",
           "## Draft", result["draft"], "## Marked text"]
    parts = []
    for row in result["annotations"]:
        text = row["text"].strip()
        if row["status"] in ("unsupported", "dispute"):
            text = f'**{text}**'
        parts.append(text)
    if result["unchecked"]:
        parts.append("🟣 " + result["unchecked"])
    out.insert(-1, "## Flagged wording in bold")
    out.insert(-1, " ".join(parts))
    for row in result["annotations"]:
        status = row["status"]
        out.append(f'{LABELS[status]}  **{row["text"].strip()}**')
        if row.get("reason"):
            out.append(row["reason"])
        if "evidence" in row:
            n = row["source"]
            out.append(f"[Excerpt {n}]({URL}{SECTIONS[n-1]})\n\n> " +
                       row["evidence"].replace("\n", "\n> "))
    if result["unchecked"]:
        out.append("🟣 Unchecked  " + result["unchecked"])
    out.extend(["## Independent check",
                (f"{hits} of {len(issues)} planted errors classified as expected. "
                 if issues else "No planted errors. ") +
                f"{kept} of {len(controls)} supported details retained. "
                f"{len(result['unchecked'])} characters unchecked."])
    for phrase, expected, ok, actual in checks:
        if not ok:
            out.append(f"**{phrase}** received `{actual}`. The key expected `{expected}`.")
    path.with_suffix(".md").write_text("\n\n".join(out)+"\n", encoding="utf8")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("result", type=Path)
    parser.add_argument("--no-heading", action="store_true")
    opts = parser.parse_args()
    review(opts.result, opts.no_heading)
