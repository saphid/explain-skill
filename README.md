# Explain

![Explain — blueprint-style banner](assets/banner.png)

Two agent skills that turn code changes and systems into learning artifacts: a rich HTML explainer that ends in an interactive quiz, and the blueprint document template it renders through.

Built for [Claude Code](https://claude.com/claude-code). They work in any harness that reads `SKILL.md` files.

## Why

Agents write more of the code. Verification gets automated. Understanding does not. Geoffrey Litt's AI Engineer talk ["Understanding is the new bottleneck"](https://www.youtube.com/watch?v=WkBPX-oDMnA) names the problem and a fix: have your agents teach you what they build. These skills implement his techniques:

- Explainer documents with background, intuition, and a literate code walkthrough.
- A five-question quiz at the bottom of every document. It is ungraded. You can skip it. It exists to show you what did not stick.
- A collapsed primer for readers new to the system. Everyone else skips it unopened.
- A glossary of domain terms. Each term links from its first occurrence, and hover shows the definition in place.

## What is inside

| Skill | What it does |
| --- | --- |
| [`explain`](explain/SKILL.md) | Produces a self-contained HTML explainer for a diff, PR, system, or concept: background → intuition → walkthrough → glossary → quiz. Also answers "quiz me on X". |
| [`blueprint-docs`](blueprint-docs/SKILL.md) | The document template `explain` renders through. A technical-drawing house style: hairline rules, monospace structure, dark and light themes, hand-drawn SVG charts with tooltips, [Pierre](https://diffs.com) diffs, primer, glossary, and quiz components. |

## Install

Copy both skill folders into your skills directory:

```sh
git clone https://github.com/saphid/explain-skill
cp -r explain-skill/explain explain-skill/blueprint-docs ~/.claude/skills/
```

For one project only, put them in the repo's `.claude/skills/` instead.

## Use

Say one of these to your agent:

- "Explain this PR to me"
- "/explain the ranking pipeline"
- "Quiz me on what we shipped yesterday"

Each run writes `explainers/YYYY-MM-DD-<slug>.html` and opens it in your browser. The page is one file, works offline, ships both themes, and ends with the quiz.

## The ideas behind it

- [Understanding is the new bottleneck](https://www.geoffreylitt.com/2026/07/02/understanding-is-the-new-bottleneck.html) — Litt's written version of the talk.
- [Why books don't work](https://andymatuschak.org/books/) — Andy Matuschak on how easy it is to read something and not realize you did not understand it. The quiz catches that.
- Seymour Papert's *Mindstorms* — learn a system by living in it. The template supports interactive figures for the same reason.

## Credits and license

- The `explain` skill adapts Geoffrey Litt's [explain-diff prompt](https://gist.github.com/geoffreylitt/a29df1b5f9865506e8952488eac3d524).
- The `blueprint-docs` folder is a fork of [SunkenInTime/skills](https://github.com/SunkenInTime/skills), extended with the primer, glossary, and quiz components. Upstream declares no license; that folder is redistributed with attribution.
- Everything else is [MIT](LICENSE).
