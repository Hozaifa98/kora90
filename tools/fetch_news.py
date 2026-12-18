#!/usr/bin/env python3
"""Fetch Arabic football news from free RSS feeds and write web/news.json.

Runs inside the GitHub Actions build, so the app reads one same-origin JSON file
instead of calling third-party feeds from the browser (which CORS blocks).

Standard library only: no keys, no paid services.
"""
import html
import json
import re
import sys
import urllib.request
import xml.etree.ElementTree as ET
from datetime import datetime, timezone
from email.utils import parsedate_to_datetime
from html.parser import HTMLParser
from pathlib import Path

# The source list: add or remove an entry and the app follows.
SOURCES = [
    {"id": "hihi2", "name": "هاي كورة", "url": "https://hihi2.com/feed"},
    {
        "id": "sport360",
        "name": "سبورت 360",
        "url": "https://arabic.sport360.com/feed",
    },
    {
        "id": "aljazeera",
        "name": "الجزيرة - رياضة",
        "url": "https://www.aljazeera.net/rss/sport",
    },
    {
        "id": "almountakhab",
        "name": "المنتخب",
        "url": "https://www.almountakhab.com/rss",
    },
]

PER_SOURCE_LIMIT = 12
TOTAL_LIMIT = 48
TIMEOUT = 25
UA = "Mozilla/5.0 (compatible; Kora90Bot/1.0; +https://github.com/Hozaifa98/live_score)"
NS = {
    "content": "http://purl.org/rss/1.0/modules/content/",
    "media": "http://search.yahoo.com/mrss/",
    "dc": "http://purl.org/dc/elements/1.1/",
}


class _TextExtractor(HTMLParser):
    """Turns feed HTML into readable plain text with paragraph breaks."""

    BLOCK = {"p", "div", "br", "li", "h1", "h2", "h3", "h4", "tr"}

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.parts = []
        self._skip = 0

    def handle_starttag(self, tag, attrs):
        if tag in ("script", "style"):
            self._skip += 1
        elif tag in self.BLOCK:
            self.parts.append("\n")

    def handle_endtag(self, tag):
        if tag in ("script", "style") and self._skip:
            self._skip -= 1
        elif tag in self.BLOCK:
            self.parts.append("\n")

    def handle_data(self, data):
        if not self._skip:
            self.parts.append(data)

    def text(self):
        raw = "".join(self.parts)
        lines = [re.sub(r"[ \t\u00a0]+", " ", ln).strip() for ln in raw.splitlines()]
        lines = [ln for ln in lines if ln]
        return "\n".join(lines).strip()


def strip_html(value):
    if not value:
        return ""
    parser = _TextExtractor()
    try:
        parser.feed(value)
        parser.close()
        return parser.text()
    except Exception:
        return html.unescape(re.sub(r"<[^>]+>", " ", value)).strip()


def _local(tag):
    return tag.rsplit("}", 1)[-1]


def _child(entry, name):
    for child in entry:
        if _local(child.tag) == name:
            return child
    return None


def first_image(entry, content_html):
    for child in entry:
        if _local(child.tag) in ("thumbnail", "content") and child.get("url"):
            return child.get("url")
    enclosure = entry.find("enclosure")
    if enclosure is not None and (enclosure.get("type") or "").startswith("image"):
        if enclosure.get("url"):
            return enclosure.get("url")
    if content_html:
        match = re.search(r'<img[^>]+src=["\']([^"\']+)["\']', content_html)
        if match:
            return match.group(1)
    return None


def parse_date(entry):
    raw = None
    for tag in ("pubDate", "dc:date", "{http://purl.org/dc/elements/1.1/}date"):
        node = entry.find(tag, NS) if ":" in tag else entry.find(tag)
        if node is not None and node.text:
            raw = node.text.strip()
            break
    if not raw:
        return datetime.now(timezone.utc)
    try:
        parsed = parsedate_to_datetime(raw)
    except Exception:
        try:
            parsed = datetime.fromisoformat(raw.replace("Z", "+00:00"))
        except Exception:
            return datetime.now(timezone.utc)
    if parsed.tzinfo is None:
        parsed = parsed.replace(tzinfo=timezone.utc)
    return parsed.astimezone(timezone.utc)


def fetch(url):
    request = urllib.request.Request(url, headers={"User-Agent": UA, "Accept": "application/rss+xml, application/xml, text/xml, */*"})
    with urllib.request.urlopen(request, timeout=TIMEOUT) as response:
        return response.read()


def parse_source(source):
    items = []
    try:
        payload = fetch(source["url"])
        root = ET.fromstring(payload)
    except Exception as error:
        print(f"  ! {source['id']}: {error}", file=sys.stderr)
        return items

    for entry in root.iter("item"):
        title = (entry.findtext("title") or "").strip()
        link = (entry.findtext("link") or "").strip()
        if not title or not link:
            continue
        content_node = _child(entry, "encoded")
        content_html = (content_node.text or "") if content_node is not None else ""
        description = entry.findtext("description") or ""
        content_text = strip_html(content_html) or strip_html(description)
        summary = strip_html(description) or content_text
        if len(summary) > 320:
            summary = summary[:317].rstrip() + "..."
        items.append(
            {
                "id": f"{source['id']}-{abs(hash(link)) % (10 ** 12)}",
                "title": strip_html(title),
                "summary": summary,
                "content": content_text,
                "url": link,
                "image": first_image(entry, content_html),
                "source": source["name"],
                "source_id": source["id"],
                "published": parse_date(entry).isoformat(),
            }
        )
        if len(items) >= PER_SOURCE_LIMIT:
            break
    print(f"  {source['id']}: {len(items)} items")
    return items


def main():
    out_path = Path(__file__).resolve().parent.parent / "web" / "news.json"
    all_items = []
    for source in SOURCES:
        all_items.extend(parse_source(source))

    seen = set()
    unique = []
    for item in all_items:
        key = item["url"].split("?")[0].rstrip("/")
        if key in seen:
            continue
        seen.add(key)
        unique.append(item)

    # Interleave the sources so the list is not one outlet after another,
    # while keeping each source's own newest-first order.
    buckets = {}
    for item in unique:
        buckets.setdefault(item["source_id"], []).append(item)
    for bucket in buckets.values():
        bucket.sort(key=lambda item: item["published"], reverse=True)

    mixed = []
    while len(mixed) < len(unique):
        for source in SOURCES:
            bucket = buckets.get(source["id"], [])
            if bucket:
                mixed.append(bucket.pop(0))
    unique = mixed[:TOTAL_LIMIT]

    payload = {
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "sources": [{"id": s["id"], "name": s["name"]} for s in SOURCES],
        "items": unique,
    }
    out_path.write_text(json.dumps(payload, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"wrote {out_path} with {len(unique)} items")


if __name__ == "__main__":
    main()
