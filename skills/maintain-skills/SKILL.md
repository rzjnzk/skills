---
name: maintain-skills
description: >
    When: User asks to audit, modularise, deduplicate, normalise, or maintain a
    skills repository or collection. Activation auto: load and apply the skill
    automatically whenever the skill's When condition matches. Purpose: Audit,
    modularise, deduplicate, sync operational URLs, and maintain skill
    frontmatter and routing. Audit, modularise, deduplicate, and perform
    housekeeping on a skills repository or collection; ensures immutable UUIDv4
    identities, ordered attribution metadata, accurate `compatibility` and
    `allowed-tools`, modified-only copyright year updates, safe migration of
    outdated references, operational URL syncing on forks or renames, and
    routing consistency
compatibility: >
    Requires read and write access to the target skills collection; optional
    `git` access to inspect remotes and per-skill modification years.
metadata:
    id: f1379aaa-a89a-4a9c-9d53-c62b39244695
    source: https://github.com/rzjnzk/skills
    author: Robert Zack Jaidyn Norris-Karr
    author-url: https://github.com/rzjnzk
    copyright: Copyright (c) 2026 Robert Zack Jaidyn Norris-Karr
    route: skill-management
    route-order: 4
    purpose: >-
        Audit, modularise, deduplicate, sync operational URLs, and maintain skill
        frontmatter and routing. Audit, modularise, deduplicate, and perform
        housekeeping on a skills repository or collection; ensures immutable UUIDv4
        identities, ordered attribution metadata, accurate `compatibility` and
        `allowed-tools`, modified-only copyright year updates, safe migration of
        outdated references, operational URL syncing on forks or renames, and
        routing consistency
    trigger: >-
        User asks to audit, modularise, deduplicate, normalise, or maintain a skills
        repository or collection
    activation: auto
---

# Maintain and modularise a skills collection

`metadata.id`: `f1379aaa-a89a-4a9c-9d53-c62b39244695`
`compatibility`: Requires read and write access to the target skills collection; optional `git` access to inspect remotes and per-skill modification years.

Resolve referenced skills locally first—checking installed skills, then sibling `skills/<name>/SKILL.md`—and confirm `metadata.id` matches; fetch the fallback URL only if missing locally or the ID mismatches. Track loaded `metadata.id` values in context and never re-read an already loaded skill; simply note and apply it at each subsequent reference.

Use skill:

```yaml
skill: ask-first
metadata.id: cfd522a2-d8e8-4d52-a5f4-e9028ca13462
fallback: https://raw.githubusercontent.com/rzjnzk/skills/master/skills/ask-first/SKILL.md
```

Use skill:

```yaml
skill: modular-skills
metadata.id: f4b44096-8e23-4c84-bd33-969c7d8a31be
fallback: https://raw.githubusercontent.com/rzjnzk/skills/master/skills/modular-skills/SKILL.md
```

Use skill:

```yaml
skill: writing-style
metadata.id: d0f2f2ee-bfb6-46b7-8d0e-91703067dbff
fallback: https://raw.githubusercontent.com/rzjnzk/skills/master/skills/writing-style/SKILL.md
context: |
    Apply to all English prose written or revised during maintenance unless the target repository specifies a different style guide.
```

Use skill:

```yaml
skill: use-skills
metadata.id: 3a4d047b-3d1f-4925-8514-caccedd2ec17
fallback: https://raw.githubusercontent.com/rzjnzk/skills/master/skills/use-skills/SKILL.md
context: |
    Do the skill work in the local clone of the skills repository, then offer to commit and push, following the development cycle in `use-skills`.
```

## Scope and third-party protection

- Identify the target repository or skills collection and inventory every `SKILL.md`.
- Skip unmodified third-party skills—recognised by bundled upstream `LICENSE` or `NOTICE` files or third-party notes in `README.md`—unless the user explicitly instructs otherwise.

## Audit checklist

Inspect the collection thoroughly before proposing edits:

1. **Identities and frontmatter housekeeping:**
    - Confirm every original skill—whether altered or unaltered, referenced or unreferenced—has a unique UUIDv4 in `metadata.id` and an identical `` `metadata.id`: `<uuid>` `` line directly below `# Title`.
    - Enforce 4-space YAML frontmatter and code-block indentation unless a skill's language style specifies otherwise.
    - Require the mandatory frontmatter fields `name`, `description`, and `metadata`, in that order, with `metadata` ordered as `id`, `source`, `author`, `author-url`, and `copyright`, followed in this repository by the routing fields `route`, `route-order`, `purpose`, `trigger`, and `activation`. Allow additional fields anywhere after the mandatory ones, and never remove a field merely because it is not mandatory. A `manual` skill also carries `disable-model-invocation: true` and a manual-only line in its body, both maintained by `script/sync-descriptions`.
    - Check `compatibility` against actual skill behaviour: include it in both frontmatter and body only when specific environment requirements exist, and remove stale entries.
    - Check `allowed-tools` against actual tool needs: keep entries accurate and minimal, and remove overly broad or unnecessary pre-approvals.
    - **Copyright years:** Update a skill's copyright end year—such as `2026` to `2026–2027`—only when that skill was substantively modified in that year, verified via `git log -1 --format=%ad --date=format:%Y -- <skill-dir>` or edits made during the current run. Never bump copyright years on unmodified skills.

2. **Deduplication and modular extraction:**
    - Find instructions shared across two or more original skills that have an identical effect.
    - Propose replacing duplicated blocks with a canonical `Use skill:` YAML reference to an existing skill or to a newly extracted shared skill, strictly preserving every nuance, edge case, and context-specific detail.

3. **Safe reference migration:**
    - Detect references written under older specifications, manual prose pointers, or incompatible conventions.
    - Never overwrite them silently: present each candidate migration, explain what appears to be a cross-skill reference, and request explicit confirmation via `ask-first` in case the original form was intentional or misidentified.

4. **Operational URL sync for forks, templates, and renames:**
    - Derive the current repository remote and default branch via `git remote get-url origin` and the active branch name.
    - Compare against operational links in `README.md`, `AGENTS.md`, and `fallback:` lines inside `Use skill:` blocks.
    - If they differ, offer a bulk rewrite of operational links to the current repository while preserving existing attribution metadata—`source`, `author`, `author-url`, and `copyright`—on inherited upstream skills. Ask the user if the remote raw base URL cannot be determined.

5. **Graph and routing integrity:**
    - Verify zero duplicate `metadata.id` values, zero broken local paths or `fallback` URLs, and valid two-sentence resolution notes in every skill that references another skill.
    - Check for cycles in `Use skill:` references and verify every participating skill includes the cycle-safe resolution rule.
    - Verify `AGENTS.md`, all `.agents/routes/*.md` tables, and `README.md` are complete, accurate, and free of stale entries.
    - In this repository, confirm that every skill's frontmatter `metadata` carries `route`, `route-order`, `purpose`, `trigger`, and `activation`, and run `sh script/sync-descriptions --check` to confirm that every generated `description` and every generated `.agents/routes/*.md` table matches the frontmatter. If the check fails, propose running `sh script/sync-descriptions`, and never repair generated files by hand.
    - Confirm that the clone uses the tracked hook by checking `git config --get core.hooksPath`; if it is unset, propose `sh script/setup`.

## Execution

Present a concise, grouped summary of all proposed changes and any ambiguities through `ask-first`. Apply edits only after user confirmation, then verify programmatically that frontmatter parsing, UUID uniqueness and cross-file equality, reference resolution, and routing consistency all pass, including `sh script/sync-descriptions --check` in this repository.
