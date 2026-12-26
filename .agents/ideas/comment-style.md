# Idea: `comment-style` Modular Code Commenting Skill

- **Status:** Planned new modular skill
- **Related skills and ideas:** `writing-style`, `sh-style`, `modular-skills`

## Purpose

Extract language-agnostic code commenting conventions into a dedicated modular skill so `sh-style`, `writing-style`, and future language-specific skills can reference one shared source of truth via `modular-skills` without duplicating comment rules.

## Proposed Scope

- **Voice and prose:** Delegate English grammar, spelling, punctuation, and quoting conventions inside comments to `writing-style` via a `Use skill:` reference—applying prose quoting rules to natural-language comment text without altering code syntax.
- **Imperative, high-signal comments:** Write comments in clear imperative or concise descriptive form explaining intent, invariants, and non-obvious constraints rather than restating obvious code line by line.
- **Section delimiters:** Standardise `# BEGIN <section>.` and `# END <section>.`—or the target language's equivalent comment prefix—for clearly bounded logical regions inside longer scripts and modules.
- **Actionable task markers:** Standardise lean, grep-searchable `TODO:` and `FIXME:` comment prefixes written in imperative mood with enough context—or paired file paths—to resolve the item cleanly without bloating source files.
- **Preservation rule:** Never strip or rewrite unrelated existing comments and docstrings during targeted edits unless explicitly instructed.

## Planned Integration Once Implemented

- Reference `comment-style` from `sh-style` and `writing-style` using `modular-skills` `Use skill:` YAML blocks, trimming any duplicated generic comment instructions in those skills while keeping shell-specific header formats such as man-page blocks inside `sh-style`.
