"""Prepare a downloaded English Wikipedia article for a full-page Runvil trial."""

import argparse
import json
import re
from pathlib import Path
from urllib.parse import quote, urljoin, urlsplit

from bs4 import BeautifulSoup

LIMIT = 40_000


def clean(text):
    return " ".join(text.split())


def link(base, href):
    url = urljoin(base, href)
    if urlsplit(url).scheme not in ("http", "https"):
        return None
    return quote(url, safe=":/?&=+;,@%#~!$'*")


def split_units(units, limit=LIMIT):
    """Prefer whole topics, then paragraphs, sentences and words. Never elide text."""
    chunks, chunk = [], ""
    for unit in units:
        if chunk and len(chunk) + len(unit) > limit:
            chunks.append(chunk)
            chunk = ""
        while len(unit) > limit:
            head = unit[:limit]
            cut = next((head.rfind(sep) + len(sep) for sep in ("\n\n", "\n", ". ", " ")
                        if head.rfind(sep) >= limit // 2), limit)
            chunks.append(unit[:cut])
            unit = unit[cut:]
        chunk += unit
    if chunk:
        chunks.append(chunk)
    assert "".join(chunks) == "".join(units)
    return chunks


def extract(data):
    soup = BeautifulSoup(data, "html.parser", from_encoding="utf-8")
    main = soup.select_one("#mw-content-text .mw-parser-output")
    canonical = soup.select_one("link[rel=canonical]")
    rev = re.search(rb'"wgRevisionId"\s*:\s*(\d+)', data)
    if main is None or not canonical or not rev:
        raise ValueError("Expected a saved Wikipedia article with a canonical URL and revision.")
    url = canonical["href"]
    revision = rev[1].decode()
    origin = url.split("/wiki/")[0] + "/w/index.php?oldid=" + revision
    title = clean(soup.title.get_text()).removesuffix(" - Wikipedia")
    for noise in main.select("script,style,noscript,template,form,button,nav,.mw-editsection,"
                             ".mw-cite-backlink,.navbox,.hatnote,.sidebar,.ambox,.shortdescription,"
                             ".portal-bar,.side-box,.metadata,.mw-empty-elt,.mw-jump-link"):
        noise.decompose()

    # Keep link targets in one ordered dictionary. Avoid fetching the linked sites.
    urls, notes, locations = {}, {}, {}

    def remember(target):
        return urls.setdefault(target, len(urls) + 1)

    for anchor in main.select("a[href]"):
        href = anchor["href"]
        if href.startswith(("#cite_note-", "#cite_ref-")):
            continue
        target = link(url, href)
        if target:
            anchor["data-link"] = str(remember(target))

    for entry in main.select("li[id^=cite_note]"):
        note = entry.select_one(".reference-text") or entry
        notes[entry["id"]] = {
            "number": len(notes) + 1, "text": clean(note.get_text()),
            "links": [int(a["data-link"]) for a in note.select("a[data-link]")],
        }

    for tag in main.select(".mw-references-wrap,ol.references"):
        tag.decompose()
    for tag in main.select("br"):
        tag.replace_with(" ")
    for tag in main.select("sup.reference"):
        mark = tag.select_one("a[href]")
        key = mark["href"].partition("#")[2] if mark else ""
        if key not in notes:
            raise ValueError(f"Unresolved footnote {key}")
        tag.replace_with(f"⟦R{notes[key]['number']}⟧")
    for tag in main.select("sup.noprint"):
        tag.replace_with(" " + clean(tag.get_text()) + " ")
    for tag in main.select("a[data-link]"):
        label = clean(tag.get_text()).replace("[", r"\[").replace("]", r"\]")
        tag.replace_with(f"[{label}][L{tag['data-link']}]" if label else "")
    for tag in main.select("img"):
        tag.replace_with("")
    for tag in main.select("li"):
        tag.insert_after(" ")

    units, reader, headings, refs = [], [], [], []
    paragraphs = 0

    def start(heading, fragment):
        nonlocal refs
        key = "S" + str(len(locations) + 1)
        locations[key] = origin + ("#" + quote(fragment, safe="._-") if fragment else "")
        headings.append(heading)
        units.append(f"## {key} {heading}\n\n")
        refs = []

    def finish():
        if refs:
            units[-1] += "Citation metadata for this section (attribution only)\n\n"
            for num in dict.fromkeys(refs):
                units[-1] += f"R{num} {list(notes.values())[num-1]['text']}\n"
            units[-1] += "\n"

    def emit(line):
        refs.extend(int(n) for n in re.findall("⟦R([0-9]+)⟧", line))
        units[-1] += line + "\n\n"
        reader.append(re.sub("⟦R[0-9]+⟧", "", line))

    start("Introduction", "")
    for block in main.select("h2,h3,h4,h5,h6,p,table,figcaption,li,blockquote,pre"):
        if block.find_parent(["table", "li", "blockquote", "pre"]):
            continue
        text = clean(block.get_text())
        if not text:
            continue
        if block.name == "h2":
            finish()
            heading = re.sub(r"\[([^\]]+)\]\[L\d+\]", r"\1", text)
            start(heading, block.get("id", ""))
            if heading != "References":
                reader.append("## " + heading)
        elif block.name.startswith("h"):
            emit("#" * int(block.name[1]) + " " + text)
        elif block.name == "table":
            rows = []
            for row in block.select("tr"):
                cells = [clean(cell.get_text()).replace("|", r"\|")
                         for cell in row.find_all(["th", "td"], recursive=False)]
                if any(cells):
                    rows.append(cells)
            if rows:
                width = max(map(len, rows))
                if len(rows[0]) < width:
                    rows[0].extend([""] * (width - len(rows[0])))
                rows.insert(1, ["---"] * width)
                emit("\n".join("| " + " | ".join(row) + " |" for row in rows))
        elif block.name == "li":
            emit("- " + text)
        elif block.name == "figcaption":
            emit("*" + text + "*")
        elif block.name == "blockquote":
            emit("> " + text)
        else:
            paragraphs += int(block.name == "p")
            emit(text)
    finish()
    # Metadata is already alongside the sections that cited it.
    units = [u for u in units if not u.rstrip().endswith(" References")]
    packet = "".join(units)
    cited = re.findall(r"⟦R(\d+)⟧", packet)
    if len(set(cited)) != len(notes):
        raise ValueError("Some footnotes were not attached to a retained block")
    chunks = split_units(units)
    index = {"revision": revision, "source": origin, "sections": locations,
             "urls": list(urls), "notes": list(notes.values())}
    text = "\n\n".join(reader)
    used = {int(n) for n in re.findall(r"\]\[L(\d+)\]", text)}
    defs = "\n".join(f"[L{n}]: <{u}>" for u, n in urls.items() if n in used)
    credit = f"Adapted from [Wikipedia contributors]({origin}) · [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/)"
    markdown = f"# {title}\n\n{credit}\n\n{text}\n\n{defs}\n"
    prompt = {"title": title, "credit": credit, "chunks": []}
    cursor = 0
    for chunk in chunks:
        start_at = packet.rfind("## S", 0, cursor + 4)
        context = re.findall(r"^## (S\d+) ", packet[:cursor], re.M)[-1:] if start_at < cursor else []
        keys = context + re.findall(r"^## (S\d+) ", chunk, re.M)
        # The mapping stays in packet.md and links.json. Writers get prose only.
        prose = re.sub(r"Citation metadata for this section .*?\n\nR.*?(?:\n\n|\Z)", "", chunk, flags=re.S)
        prose = re.sub(r"⟦R\d+⟧", "", prose)
        prose = re.sub(r"\[([^\]]+)\]\[L\d+\]", r"\1", prose)
        assert not re.search(r"cite_note|⟦R|^R\d+ |\]\[L\d+\]", prose, re.M)
        prompt["chunks"].append({"text": prose, "sources": [
            {"key": k, "url": locations[k]} for k in dict.fromkeys(keys)]})
        cursor += len(chunk)
    print({"paragraphs": paragraphs, "article_sections": headings, "urls": len(urls),
           "notes": len(notes), "citations": len(cited), "clean": len(text),
           "packet": len(packet), "chunks": list(map(len, chunks))})
    return markdown, packet, index, prompt


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("html", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    article, packet, index, prompt = extract(args.html.read_bytes())
    args.output.mkdir(parents=True, exist_ok=True)
    for filename, content in [("article.md", article), ("packet.md", packet),
                              ("links.json", index), ("writers.json", prompt)]:
        if not isinstance(content, str):
            content = json.dumps(content, ensure_ascii=False, indent=2) + "\n"
        (args.output / filename).write_text(content, encoding="utf-8", newline="\n")
