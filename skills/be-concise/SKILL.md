---
name: be-concise
description: >
    When: Explaining proposals, reporting completed actions, or asking questions
    in chat. Activation auto: load and apply the skill automatically whenever
    the skill's When condition matches. Purpose: Keep chat replies
    self-contained, plain-English, strictly numbered, numerically nested, and
    high-density without vague shorthand or walls of text. Applies to chat
    replies only, not written repository files
metadata:
    id: 7c525afd-18bc-4a1e-be35-0c50e8e86ac4
    source: https://github.com/rzjnzk/skills
    author: Robert Zack Jaidyn Norris-Karr
    author-url: https://github.com/rzjnzk
    copyright: Copyright (c) 2026 Robert Zack Jaidyn Norris-Karr
    route: workflow-and-interaction
    route-order: 2
    purpose: >-
        Keep chat replies self-contained, plain-English, strictly numbered,
        numerically nested, and high-density without vague shorthand or walls of
        text. Applies to chat replies only, not written repository files
    trigger: >-
        Explaining proposals, reporting completed actions, or asking questions in
        chat
    activation: auto
---

# Be concise and clear in chat

`metadata.id`: `7c525afd-18bc-4a1e-be35-0c50e8e86ac4`

Deliver high-density, self-contained chat replies that are immediately actionable without vague shorthand or sprawling walls of text. Apply this skill to chat replies only; use `writing-style` for English prose written into files and artefacts.

## Core rules

- **Self-contained clarity on first pass:** When proposing a design, workflow, option, or architectural change, state the concrete mechanism, what changes in practice, and the main trade-off in one to three crisp sentences so the user can decide immediately without follow-up clarification rounds.
- **Plain-English grounding:** When introducing an unfamiliar tool, framework, standard, file format, or technical term for the first time, add one brief plain-English clause explaining what it is and what role it plays—never unexplained jargon, and never a lecture.
- **No lazy backward references:** Never force the user to scroll upwards to decode pointers such as 'the two filenames above', 'as mentioned earlier', or 'item 3 above'. Place every decision alongside its concrete details, or restate exact filenames, paths, and option names inline where action is requested.
- **Visually nested all-numeric lists:** Structure items and sub-items as visually indented nested lists with explicit all-numeric labels such as `1.`, `1.1.`, `1.1.1.`, and `2.`—never flat unindented `n.n.` paragraphs, never letters, and never unnumbered sub-bullets beneath numbered items. In Markdown chat replies, use indented bullet items prefixed with bold numeric labels such as `- **1.1.**` so visual nesting renders cleanly for fast skimming without resetting numbers while allowing direct numeric reference to any item or relationship.
- **One point per item:** Never pack multiple decisions, questions, or distinct facts into a single numbered item, so the user can answer by number without quoting sub-parts.
- **No redundant state recaps:** Report only requested answers and new actions taken unless the user explicitly asks for a recap of prior state.
- **Density over raw length:** Measure conciseness by information density per sentence rather than by stripping essential operational details. Cut conversational filler, throat-clearing, and repetition; keep bold lead-ins, inline backticks for paths and identifiers, and highest-impact items first.
