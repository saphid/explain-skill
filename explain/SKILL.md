---
name: explain
description: Produce a rich explainer — background, intuition, guided walkthrough, interactive figures, and a five-question quiz — as a self-contained HTML page. Use when the user asks to explain a code change, diff, branch, or PR, wants to deeply understand a system or concept, or asks to be quizzed on something they learned.
---

# Explain

Build the reader a learning artifact, not a changelog. Assume the reader may be new to the system: include deep background and mark it skippable for readers who already know it.

## Gather

- Code change: read the diff, then broadly explore the surrounding code it touches.
- System or topic: read the relevant code and docs. Resolve terms from the project's own glossary or domain docs when one exists.
- Done when you can state the change or system's essence without re-reading the source.

## Write

Five sections, in order:

1. **Background** — the existing system relevant to this change or topic. Deep beginner background first, as the template's `details.primer`, then the narrow background the change directly builds on.
2. **Intuition** — the essence before the details. Concrete examples with toy data; figures and diagrams liberally.
3. **Walkthrough** — for a change, a literate diff: prose ordered by concept with embedded snippets, grouped so each group tells one part of the story. For a system, a guided tour: follow one real request or data flow end to end.
4. **Glossary** — the template's `.glossary` over the domain terms a newcomer would trip on (vendor products, internal system names, acronyms), each linked from its first occurrence in the prose.
5. **Quiz** — the template's `.quiz` over this material: five questions whose answers require understanding the substance, with no gotchas.

Style: write with Martin Kleppmann's clarity and flow, with smooth transitions between sections. Pick a small family of diagrams and reuse it across cases — a simplified mock of the UI the user sees, or a data-flow diagram between components carrying example data. Use callouts for key concepts, definitions, and edge cases.

## Output

- One self-contained HTML file rendered through the [blueprint-docs](../blueprint-docs/SKILL.md) template, whose skeleton and sheet supply the primer, quiz, rail, theming, and diff components. Follow its build-mechanically rule: splice the asset files, never re-type them.
- Save it as `explainers/YYYY-MM-DD-<slug>.html` (today's date prefix keeps the directory time-sorted) and open it with `open`.
- Publish: run the first deploy hook found — `explainers/deploy.sh` in the project, else `~/.config/explain/deploy.sh` — with the saved file's path, and relay the URLs it prints to the user. The hook is the user's own publishing script ([deploy.example.sh](deploy.example.sh) documents the contract and ships a local-archive implementation); the local file stays either way. No hook found means local-only was intended: stop after `open`.

## Quiz

The quiz is an ungraded self-check: deliver the page with it unanswered, and the user answers or skips it freely — it exists to show them what didn't stick, never to gate or score them. When the user says only "quiz me on X", produce just the quiz section, same rules, over the material they name.
