#!/usr/bin/env python3
"""Build index-template.html for the deploy hook's report archive.

Splices the blueprint-docs assets (never re-typed) and swaps the skeleton's
article for the archive table. Placeholders use __X__ tokens so they cannot
collide with the skeleton script's ${...} literals. Run from anywhere:

    python3 explain/build-index-template.py
"""

import pathlib

HERE = pathlib.Path(__file__).resolve().parent
ASSETS = HERE.parent / "blueprint-docs" / "assets"

# Date group rows: the sheet has no rule for these, so the one addition rides
# the same tokens and mono micro-label idiom as .chip / th.
EXTRA_CSS = """
/* ---- archive index: date group rows (added by build-index-template.py) ---- */
tr.date-row th { background: var(--bg-inset); color: var(--fg-muted); font: 500 .62rem/1.6 var(--mono); letter-spacing: .16em; }
tbody tr.date-row:hover { background: var(--bg-inset); }
"""

# Destination specifics come from the deploy hook at render time:
# __LOCATION__ (where the archive lives), __DETAIL__ (access/retention
# sentence), __SOURCE__ (the provenance line under the table).
ARTICLE = """
        <p class="kicker">Private · Archive · Regenerated on deploy</p>
        <h1 id="top">Every report published through the explain deploy hook, newest first</h1>
        <p class="lede">This index lists <strong>__COUNT__ reports</strong> from <strong>__PROJECTS__ projects</strong>, stored at <code>__LOCATION__</code>. __DETAIL__ The list regenerates every time the deploy hook publishes a report.</p>

        <div class="metric-line" aria-label="Archive figures">
          <div class="metric"><span class="metric-value">__COUNT__</span><span class="metric-label">reports</span></div>
          <div class="metric"><span class="metric-value">__PROJECTS__</span><span class="metric-label">projects</span></div>
          <div class="metric"><span class="metric-value">__LATEST__</span><span class="metric-label">latest</span></div>
        </div>

        <div class="table-wrap">
          <table>
            <thead><tr><th>Report</th><th>Project</th></tr></thead>
            <tbody>
__ROWS__
            </tbody>
          </table>
        </div>
        <p class="source">Source: __SOURCE__</p>

        <p class="colophon">Regenerated __STAMP__ · by the explain deploy hook · __LOCATION__</p>
"""

skel = (ASSETS / "skeleton.html").read_text(encoding="utf-8")
css = (ASSETS / "blueprint.css").read_text(encoding="utf-8")

marker = "    /* Inline assets/blueprint.css here, verbatim. */"
assert marker in skel, "css placeholder not found in skeleton"
skel = skel.replace(marker, css + EXTRA_CSS)
skel = skel.replace("<title>DOCUMENT TITLE</title>", "<title>Report archive</title>")
skel = skel.replace(
    '<span class="wordmark-mark">◆</span> PLAN',
    '<span class="wordmark-mark">◆</span> ARCHIVE',
)

start = skel.index('<article class="document-flow">') + len('<article class="document-flow">')
end = skel.index("</article>")
skel = skel[:start] + ARTICLE + "      " + skel[end:]

out = HERE / "index-template.html"
out.write_text(skel, encoding="utf-8")
print(f"wrote {out} ({len(skel)} bytes)")
