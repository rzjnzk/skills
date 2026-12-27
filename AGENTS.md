# Agent skills router

**After cloning, run `sh script/setup` first, before any edit.** It sets `git config core.hooksPath .githooks` so the tracked pre-commit hook regenerates skill descriptions and route tables from skill frontmatter. Running it more than once is safe. Git cannot run anything automatically on clone, so every agent and contributor must run this step.

Read this file first when working with skills from https://github.com/rzjnzk/skills on branch `master`. Each skill lives in a folder under `skills/` containing a `SKILL.md`.

If pointed to this repository remotely without a local installation, ask whether to read skills remotely on demand or install them locally; if the user chooses installation, install autonomously if able or provide the relevant install command.

## Category routes

The files under `.agents/routes/` are generated from skill frontmatter by `script/sync-descriptions`; treat them as a generated index, and prefer each skill's own frontmatter `description` when it is available. Open only the route files whose `open_when` condition matches the current task so startup token usage stays minimal. Resolve route files locally first, or fetch the matching raw path from the repository remote when reading remotely.

| route | relative_path | open_when |
|---|---|---|
| `authoring-and-style` | `.agents/routes/authoring-and-style.md` | Writing English prose to files, writing or editing POSIX `sh` scripts, designing or architecting software, or writing git commits |
| `workflow-and-interaction` | `.agents/routes/workflow-and-interaction.md` | Starting a multi-step autonomous task with unresolved choices or trade-offs, explaining proposals or reporting actions concisely in chat, or toggling terse chat reply modes |
| `skill-management` | `.agents/routes/skill-management.md` | Creating, extracting, auditing, modularising, renaming, deleting, or explicitly loading skills |
| `tools-and-usage` | `.agents/routes/tools-and-usage.md` | Checking xAI API spend, token usage, prepaid balance, invoices, limits, or Grok quotas |
| `media-generation` | `.agents/routes/media-generation.md` | Generating or editing media, such as generating, editing, outpainting, or removing backgrounds from images |

## Source of truth

Each skill's `SKILL.md` frontmatter is the single source of truth for its routing:

- `metadata.route`: the `.agents/routes/<route>.md` file that lists the skill.
- `metadata.route-order`: the row position of the skill within that route file.
- `metadata.purpose`: the short purpose shown in the route table.
- `metadata.trigger`: the condition under which the skill applies.
- `metadata.activation`: `auto`, `ask`, or `manual`.

The frontmatter `description` is generated from these fields in the form `When: <trigger>. Activation <auto|ask|manual>: <meaning>. Purpose: <purpose>`, so agents that read only `name` and `description`—such as Claude Code, Codex, GitHub Copilot, and Cursor—receive the routing directly. Every `manual` skill also carries `disable-model-invocation: true` and a generated manual-only line in its body, placed directly after its title and identity headers, for agents that ignore frontmatter. Original skills must carry the mandatory frontmatter fields `name`, `description`, and `metadata`, in that order, and the mandatory `metadata` keys in their documented order; additional fields are allowed after them and are never rejected for being extra. Edit the routing fields in frontmatter, never the generated `description` or the generated route tables, and then run `sh script/sync-descriptions`, or simply commit so the pre-commit hook runs it. Run `sh script/sync-descriptions --check` to verify that everything is in sync without writing anything.

## Activation and overrides

Each skill's `metadata.activation`, repeated in its `description` and in its generated route table, defines an `activation` value:

- `auto`: load and apply the skill automatically whenever the skill's When condition matches.
- `ask`: pause and ask the user whether to apply the skill whenever the skill's When condition matches.
- `manual`: never activate proactively; apply only when the user explicitly says to use it or invokes it, or when another active skill references it with a `Use skill:` block per the `modular-skills` specification.

Direct user instructions, project `AGENTS.md` files, and agent memory always override any route's `trigger_condition` and `activation` setting.

## Modular skill resolution

Resolve referenced skills locally first—checking installed skills, then sibling `skills/<name>/SKILL.md`—and confirm `metadata.id` matches; fetch the fallback URL only if missing locally or the ID mismatches. Track loaded `metadata.id` values in context and never re-read an already loaded skill; simply note and apply it at each subsequent reference.

## Maintenance

Whenever a skill is added, renamed, deleted, split, merged, or otherwise refactored, record its routing in its own frontmatter `metadata`, then run `sh script/sync-descriptions` to regenerate the `description` and the `.agents/routes/<category>.md` tables, and update `AGENTS.md`—only when a category route is added or removed—and `README.md` in the same commit. Never hand-edit `.agents/routes/*.md` or a generated `description`. Respect the routing fields strictly: add, remove, or update them only to reflect actual skill additions, removals, renames, splits, merges, or refactors, alter a `metadata.trigger` or toggle a `metadata.activation` value—`auto`, `ask`, or `manual`—only when explicitly instructed by the user, and always preserve the exact six-column table format that the script produces. The pre-commit hook runs the script automatically once `sh script/setup` has been run, and the check-only GitHub Actions workflow `.github/workflows/sync-descriptions.yml` fails any push or pull request that is out of sync.

## Skill ideas

Store new skill ideas and planned alterations to existing skills in `.agents/ideas/`—indexed in `.agents/ideas/README.md`—rather than adding them to `AGENTS.md`. Whenever any implemented skill or skill idea changes, review `.agents/ideas/` and update only the affected idea files and `.agents/ideas/README.md` so no idea assumes an outdated implementation, name, or superseded skill.

## TODO

- TODO, not implemented: support per-agent activation overrides, so each agent or solution can set its own `auto`, `ask`, or `manual` setting per skill instead of the single `metadata.activation` value.
