#!/usr/bin/env bash
# Deploy hook for the explain skill — publish reports instead of leaving them
# scattered per-project. The skill runs the first hook it finds
# (`explainers/deploy.sh` in the project, else `~/.config/explain/deploy.sh`)
# after saving a report.
#
# Contract: deploy.sh <file.html> [more.html ...]
#   - publish each file, print one URL per line (index first, if you keep one)
#   - exit non-zero on failure; the original file is kept either way
#
# This reference implementation publishes locally: it copies each report into
# one archive directory, injects an ALL REPORTS link into each page's topbar,
# and rebuilds a blueprint-styled index.html grouped by publish date. The
# index is rendered from index-template.html — keep that file next to this
# script. Point ARCHIVE somewhere else — or replace the whole body — to
# publish to real hosting (a private object-storage bucket behind your
# identity provider works well). If your host serves objects through a
# redirect, emit absolute URLs for every cross-page href: relative links
# resolve against the redirect target and break.

set -euo pipefail

ARCHIVE="${EXPLAIN_ARCHIVE:-$HOME/Reports}"   # archive root; pages land in $ARCHIVE/reports
TEMPLATE="$(cd "$(dirname "$0")" && pwd)/index-template.html"

[ "$#" -ge 1 ] || { echo "usage: $(basename "$0") file.html [more.html ...]" >&2; exit 2; }

ARCHIVE="$ARCHIVE" TEMPLATE="$TEMPLATE" python3 - "$@" <<'PY'
import datetime, html as htmlmod, json, os, re, sys

ARCHIVE = os.path.abspath(os.path.expanduser(os.environ["ARCHIVE"]))
REPORTS = os.path.join(ARCHIVE, "reports")
# Maps archived name -> original path; the index's Project column comes from it.
MANIFEST = os.path.join(ARCHIVE, ".reports.json")
os.makedirs(REPORTS, exist_ok=True)

try:
    with open(MANIFEST, encoding="utf-8") as f:
        manifest = json.load(f)
except OSError:
    manifest = {}

ARCHIVE_ID = "report-archive-link"

def inject_archive_link(page):
    # Blueprint pages get the link in the topbar's action nav; anything else
    # gets a fixed corner link. Idempotent: skips pages already carrying it.
    # Relative href is fine here: the archive is one local directory tree.
    if ARCHIVE_ID in page:
        return page
    nav = re.search(r'<nav class="top-actions"[^>]*>', page)
    if nav:
        link = f'<a class="top-action" id="{ARCHIVE_ID}" href="../index.html">ALL REPORTS</a>'
        return page[:nav.end()] + link + page[nav.end():]
    body = re.search(r"<body[^>]*>", page)
    if not body:
        return page
    link = (f'<a id="{ARCHIVE_ID}" href="../index.html" style="position:fixed;top:10px;right:12px;'
            'z-index:2147483647;font:600 11px/1 ui-monospace,Menlo,monospace;letter-spacing:.16em;'
            'text-transform:uppercase;text-decoration:none;padding:6px 10px;'
            'color:var(--accent,#3849b8);border:1px solid currentColor;background:var(--bg,#fff)">'
            'All reports</a>')
    return page[:body.end()] + link + page[body.end():]

def title_of(page, fallback):
    m = re.search(r"<title[^>]*>(.*?)</title>", page, re.S | re.I)
    return htmlmod.unescape(re.sub(r"\s+", " ", m.group(1)).strip()) if m else fallback

published = []
for path in sys.argv[1:]:
    with open(path, encoding="utf-8") as f:
        page = f.read()
    name = os.path.basename(path)
    if not re.match(r"\d{4}-\d{2}-\d{2}-", name):
        day = datetime.date.fromtimestamp(os.path.getmtime(path)).isoformat()
        name = f"{day}-{name}"
    with open(os.path.join(REPORTS, name), "w", encoding="utf-8") as f:
        f.write(inject_archive_link(page))
    manifest[name] = os.path.abspath(path)
    published.append(f"file://{REPORTS}/{name}")

with open(MANIFEST, "w", encoding="utf-8") as f:
    json.dump(manifest, f, indent=2, sort_keys=True)

# Rebuild the index over everything in REPORTS/, newest first.
rows = []
for base in os.listdir(REPORTS):
    if not base.endswith(".html"):
        continue
    full = os.path.join(REPORTS, base)
    with open(full, encoding="utf-8") as f:
        page = f.read()
    m = re.match(r"(\d{4}-\d{2}-\d{2})-(.*)\.html$", base)
    day = m.group(1) if m else datetime.date.fromtimestamp(os.path.getmtime(full)).isoformat()
    title = title_of(page, (m.group(2) if m else base).replace("-", " "))
    src = re.search(r"/projects/([^/]+)/", manifest.get(base, ""))
    rows.append((day, title, f"reports/{base}", src.group(1) if src else ""))
rows.sort(key=lambda r: (r[0], r[2]), reverse=True)

esc = htmlmod.escape
# rows are sorted date-desc, so same-date reports are contiguous: emit one
# full-width date header row per group instead of a date cell per report.
parts, current_day = [], None
for d, t, n, p in rows:
    if d != current_day:
        parts.append(f'<tr class="date-row"><th colspan="2" scope="rowgroup">{esc(d)}</th></tr>')
        current_day = d
    parts.append(f'<tr><td><a href="{esc(n)}">{esc(t)}</a></td><td>{esc(p)}</td></tr>')
row_html = "\n".join(parts)

# The template is the blueprint-docs skeleton with the archive table spliced
# in (built by build-index-template.py; placeholders use __X__ so they cannot
# collide with the skeleton script's ${...} literals).
try:
    with open(os.environ["TEMPLATE"], encoding="utf-8") as f:
        template = f.read()
except OSError as e:
    sys.exit(f"index template unreadable ({e}); keep index-template.html next to deploy.sh")

home = os.path.expanduser("~")
location = "~" + ARCHIVE[len(home):] if ARCHIVE.startswith(home) else ARCHIVE
index = (template.replace("__ROWS__", row_html)
                 .replace("__COUNT__", str(len(rows)))
                 .replace("__PROJECTS__", str(len({p for _, _, _, p in rows if p})))
                 .replace("__LATEST__", rows[0][0] if rows else "n/a")
                 .replace("__LOCATION__", esc(location))
                 .replace("__DETAIL__", "The pages are private copies on this machine; "
                          "each row&#39;s original stays in its project repository.")
                 .replace("__SOURCE__", f"directory listing of <code>{esc(location)}/reports</code> "
                          "· titles from each page&#39;s &lt;title&gt; · grouped by publish date.")
                 .replace("__STAMP__", datetime.datetime.now().strftime("%Y-%m-%d %H:%M")))
with open(os.path.join(ARCHIVE, "index.html"), "w", encoding="utf-8") as f:
    f.write(index)

print(f"file://{ARCHIVE}/index.html")
for u in published:
    print(u)
PY
