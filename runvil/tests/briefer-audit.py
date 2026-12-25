"""Check a completed Briefer journal locally. Never print prompts or source bodies."""
import argparse
import json
import re
import subprocess


def check(condition, message):
    if not condition:
        raise SystemExit(message)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("journal")
    parser.add_argument("--runvil", default="runvil")
    parser.add_argument("--run", default="1")
    args = parser.parse_args()

    def inspect(*flags):
        return json.loads(subprocess.check_output([
            args.runvil, "inspect", args.run, "--journal", args.journal, "--json", *flags
        ]))

    result = inspect("--store")
    check(result["run"]["status"] == "completed", "Run has not completed")
    store = result["stores"].get("0", {})
    check("brief.md" in store, "Run did not produce a brief")
    audit = json.loads(store["audit.json"]["text"])
    facts = json.loads(store["evidence.json"]["text"])
    pages, indexed, pending, queries = {}, {}, {}, set()
    seq = 0
    while True:
        batch = inspect("--details", "--limit", "200", "--from-seq", str(seq))["details"]
        for event in batch["records"]:
            call = event["payload"].get("ToolCall", {})
            key = event["effect_id"]
            if call.get("tool") == "rag/add":
                pending[key] = call["args"]
            elif call.get("tool") == "rag/query":
                q = call["args"]
                if q["index"] == "raw" and "id" in q:
                    queries.add((q["id"], q["query"]))
            elif key in pending and "Ok" in call:
                doc = pending.pop(key)
                target = pages if doc["index"] == "raw" else indexed
                target[json.loads(call["Ok"]["text"])["id"]] = doc
        if not batch["has_more"]:
            break
        seq = batch["next_from_seq"]

    check(not pending, "Missing index receipt")
    accepted = []
    for row in audit:
        entry, review = row["entry"], row["review"]
        page = pages[entry["document"]]
        quote = page["text"][entry["quote_start"] - 1:entry["quote_end"]]
        check(page["url"] == entry["source"] and quote == entry["quote"] and quote.strip(),
              f"Source or quotation mismatch at observation {entry['id']}")
        if review["status"] in ("supported", "narrowed"):
            check(review["id"] == entry["id"], "Review applied to wrong observation")
            check((entry["document"], entry["fact"]) in queries, "Unchecked source version")
            if review["status"] == "narrowed":
                entry = dict(entry, fact=review["repair"])
            accepted.append(entry)
    check(accepted == facts and len(facts) == len(indexed), "Unexpected supported collection")
    for i, fact in enumerate(facts, 1):
        doc = indexed[f"F{i}"]
        check(doc["text"] == fact["fact"] and doc["url"] == fact["source"],
              f"Indexed observation F{i} changed")

    report = store["brief.md"]["text"]
    body = re.split(r"^\[F\d+\]: ", report, maxsplit=1, flags=re.M)[0]
    cited = set(re.findall(r"\[(F\d+)\]", body))
    links = re.findall(r"^\[(F\d+)\]: <([^>]+)>$", report, flags=re.M)
    check(cited and len(cited) == len(links) and cited == set(dict(links)), "Unresolved citations")
    for key, url in links:
        check(indexed[key]["url"] == url, f"Incorrect link for {key}")
    print(f"{len(pages)} pages, {len(audit)} reviewed, {len(facts)} accepted, "
          f"{len(cited)} cited across {len(set(dict(links).values()))} URLs")


if __name__ == "__main__":
    main()
