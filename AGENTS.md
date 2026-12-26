# Agent skills router

Read this file first when working with skills from https://github.com/rzjnzk/skills on branch `master`. Each skill lives in a folder under `skills/` containing a `SKILL.md`.

If pointed to this repository remotely without a local installation, ask whether to read skills remotely on demand or install them locally; if the user chooses installation, install autonomously if able or provide the relevant install command.

## Category routes

Open only the route files whose `open_when` condition matches the current task so startup token usage stays minimal. Resolve route files locally first, or fetch the matching raw path from the repository remote when reading remotely.

| route | relative_path | open_when |
|---|---|---|
| `authoring-and-style` | `.agents/routes/authoring-and-style.md` | Writing English prose to files, writing or editing POSIX `sh` scripts, designing or architecting software, or writing git commits |
| `workflow-and-interaction` | `.agents/routes/workflow-and-interaction.md` | Starting a multi-step autonomous task with unresolved choices or trade-offs, explaining proposals or reporting actions concisely in chat, or toggling terse chat reply modes |
| `skill-management` | `.agents/routes/skill-management.md` | Creating, extracting, auditing, modularising, renaming, deleting, or explicitly loading skills |
| `tools-and-usage` | `.agents/routes/tools-and-usage.md` | Checking xAI API spend, token usage, prepaid balance, invoices, limits, or Grok quotas |
| `media-generation` | `.agents/routes/media-generation.md` | Generating or editing media, such as generating, editing, outpainting, or removing backgrounds from images |

## Activation and overrides

Each route table defines an `activation` value for every skill:

- `auto`: load and apply the skill automatically whenever `trigger_condition` matches.
- `ask`: pause and ask the user whether to apply the skill whenever `trigger_condition` matches.
- `manual`: never activate proactively; apply only when explicitly invoked by the user or referenced by another active skill.

Direct user instructions, project `AGENTS.md` files, and agent memory always override any route's `trigger_condition` and `activation` setting.

## Modular skill resolution

Resolve referenced skills locally first—checking installed skills, then sibling `skills/<name>/SKILL.md`—and confirm `metadata.id` matches; fetch the fallback URL only if missing locally or the ID mismatches. Track loaded `metadata.id` values in context and never re-read an already loaded skill; simply note and apply it at each subsequent reference.

## Maintenance

Update `AGENTS.md`, the relevant `.agents/routes/<category>.md` table, and `README.md` in the same commit whenever a skill is added, renamed, deleted, split, merged, or otherwise refactored. Respect `.agents/routes/` strictly: add, remove, or update rows only to reflect actual skill additions, removals, renames, splits, merges, or refactors, alter a `trigger_condition` or toggle an `activation` value—`auto`, `ask`, or `manual`—only when explicitly instructed by the user, and always preserve the exact six-column table format.

## Skill ideas

Store new skill ideas and planned alterations to existing skills in `.agents/ideas/`—indexed in `.agents/ideas/README.md`—rather than adding them to `AGENTS.md`. Whenever any implemented skill or skill idea changes, review `.agents/ideas/` and update only the affected idea files and `.agents/ideas/README.md` so no idea assumes an outdated implementation, name, or superseded skill.
