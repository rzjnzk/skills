---
name: create-skill
description: >
    When: User asks to create a new skill or turn a workflow, schedule, script,
    or instruction set into a skill. Activation auto: load and apply the skill
    automatically whenever the skill's When condition matches. Purpose: Create
    new skills on demand or extract workflows, schedules, and instructions into
    skills. Create new Agent Skills on demand or extract workflows, schedules,
    persistent instructions, scripts, or memories from an agent, bot, or
    workspace into reusable skills; evaluates existing skills across local
    clones and remotes, applies `ask-first`, supports modular or standalone
    output, and proposes use-case-aware reverse adoption back into source setups
metadata:
    id: c359993d-8cb1-4c5b-af29-8d18c682ce5f
    source: https://github.com/rzjnzk/skills
    author: Robert Zack Jaidyn Norris-Karr
    author-url: https://github.com/rzjnzk
    copyright: Copyright (c) 2026 Robert Zack Jaidyn Norris-Karr
    route: skill-management
    route-order: 3
    purpose: >-
        Create new skills on demand or extract workflows, schedules, and
        instructions into skills. Create new Agent Skills on demand or extract
        workflows, schedules, persistent instructions, scripts, or memories from an
        agent, bot, or workspace into reusable skills; evaluates existing skills
        across local clones and remotes, applies `ask-first`, supports modular or
        standalone output, and proposes use-case-aware reverse adoption back into
        source setups
    trigger: >-
        User asks to create a new skill or turn a workflow, schedule, script, or
        instruction set into a skill
    activation: auto
---

# Create or extract a skill

`metadata.id`: `c359993d-8cb1-4c5b-af29-8d18c682ce5f`

Resolve referenced skills locally first—checking installed skills, then sibling `skills/<name>/SKILL.md`—and confirm `metadata.id` matches; fetch the fallback URL only if missing locally or the ID mismatches. Track loaded `metadata.id` values in context and never re-read an already loaded skill; simply note and apply it at each subsequent reference.

Use skill:

```yaml
skill: ask-first
metadata.id: cfd522a2-d8e8-4d52-a5f4-e9028ca13462
fallback: https://raw.githubusercontent.com/rzjnzk/skills/master/skills/ask-first/SKILL.md
```

Use skill:

```yaml
skill: writing-style
metadata.id: d0f2f2ee-bfb6-46b7-8d0e-91703067dbff
fallback: https://raw.githubusercontent.com/rzjnzk/skills/master/skills/writing-style/SKILL.md
context: |
    Apply to all English prose written into created or updated skill files, references, frontmatter routing fields, and documentation unless the target repository specifies a different style guide.
```

Use skill:

```yaml
skill: use-skills
metadata.id: 3a4d047b-3d1f-4925-8514-caccedd2ec17
fallback: https://raw.githubusercontent.com/rzjnzk/skills/master/skills/use-skills/SKILL.md
context: |
    Do the skill work in the local clone of the skills repository, then offer to commit and push, following the development cycle in `use-skills`.
```

## Step 1: determine what to create

Inspect sources in strict priority order:

1. **Invocation input:** Honour any explicit skill descriptions, names, target paths, repository links, or parameters supplied when invoking this skill.
2. **Recent context:** If invocation input does not clearly specify what to create, inspect recent conversation turns—such as a task just performed or discussed—and propose concrete candidate skills.
3. **Broader discovery:** If neither invocation input nor recent context identifies clear candidates, ask whether the user wants to specify skills directly or have you scan broader accessible context—workflows, schedules, instruction files, scripts, and memories—in a token-efficient first pass.
    - Always offer an option to scan more deeply or exhaustively.
    - Treat discovery as open-ended: let the user select specific candidates from the initial scan, attach extra instructions or questions, and request a deeper scan in the same turn.

## Step 2: check existing skills before proposing

Be aware of every location where the user keeps skills, including local clones—with any uncommitted local changes—installed skill directories, and configured remotes.

For every proposed or requested skill:

- Always present a concise list showing each proposed `skill_name` and a one-line `purpose`.
- Explicitly note if an existing skill already covers the same use case with no benefit to creating a duplicate; if a separate skill does offer a real benefit, state that benefit concisely.
- Propose expanding or improving an existing skill whenever that is cleaner than adding a new overlapping skill.

## Step 3: resolve upfront choices

Apply `ask-first` to confirm auto-determined values and ask every unresolved upfront decision before creating files:

- **Destination:** Local folder, repository clone, or remote target, plus exact `skill_name`.
- **Modularity:** Whether to create **modular** skills following `modular-skills`—reusing existing skills and extracting reusable shared pieces—or **standalone** self-contained skills.
- **Reference scope:** If modular, confirm which skills may be referenced—for example, only skills within the same repository or collection, or also external local or remote skills.
- **Routing and docs:** Ask how to route the skill—including its category `metadata.route`, its `metadata.trigger`, and its `metadata.activation` value `auto`, `ask`, or `manual`—and how to update `AGENTS.md` if a category route is added, and `README.md`.
- **Capability and quality trade-offs:** Ask upfront about any real trade-offs, such as reducing token or quota usage at the cost of robustness or output quality.

When modular mode is selected, load and follow:

Use skill:

```yaml
skill: modular-skills
metadata.id: f4b44096-8e23-4c84-bd33-969c7d8a31be
fallback: https://raw.githubusercontent.com/rzjnzk/skills/master/skills/modular-skills/SKILL.md
```

## Step 4: author the skill

- **Spec compliance:** Include the standard `agentskills.io` frontmatter fields: `name`, `description`, `license`, `compatibility`, `allowed-tools`, and `metadata`. In this repository, the mandatory fields `name`, `description`, and `metadata` must appear in that order, and additional fields are allowed after them. A `manual` skill also carries `disable-model-invocation: true` and a manual-only line in its body, both of which `script/sync-descriptions` maintains from `metadata.activation`. Validate that `name` matches the directory name and uses 1–64 lowercase alphanumeric characters and single hyphens.
- **Indentation:** Use 4-space indentation for YAML frontmatter and all code blocks unless a language or style skill explicitly specifies otherwise.
- **Metadata fields:** Generate a fresh UUIDv4 for `metadata.id` using a real cryptographic UUID generator—never model-invented hex—and populate `metadata` in order: `id`, `source`, `author`, `author-url`, and `copyright`. Derive `source`, `author`, `author-url`, and `copyright` from the target repository's Git remote and owner—never hardcode another author or assume GitHub. Ask the user if any cannot be determined. In this repository, append the routing fields `route`, `route-order`, `purpose`, `trigger`, and `activation` after `copyright`; they are the single source of truth for routing.
- **Generated description:** Do not hand-write the frontmatter `description` in this repository. `script/sync-descriptions` generates it from the routing fields as `When: <trigger>. Activation <activation>: <meaning>. Purpose: <purpose>`; a placeholder `description` is enough until the script runs.
- **Body headers:** Repeat `` `metadata.id`: `<uuid>` `` directly under `# Title`. Include `compatibility` in frontmatter only when specific environment requirements exist, and repeat `` `compatibility`: <exact-value> `` directly below `metadata.id` in the body. Include `allowed-tools` only when pre-approved tools are genuinely warranted.
- **Verbatim extraction:** When extracting from an existing agent, bot, workflow, schedule, instruction file, script, or memory store, preserve the original instruction text, memory contents, and script files verbatim in `SKILL.md` or bundled `scripts/`, `references/`, and `assets/` wherever fidelity matters.
- **Capability adaptation:** Whenever authoring a workflow, schedule, or setup skill intended to work across different agents or bots, read and apply `references/capability-adaptive-authoring.md`.
- **Progressive disclosure:** Keep `SKILL.md` concise and focused; offload large references, executable scripts, and templates into `references/`, `scripts/`, and `assets/`.

## Step 5: use-case-aware reverse adoption

Whenever a skill is extracted from—or overlaps with—an existing agent, bot, workflow, or local setup, propose how that source setup can benefit from the new skill without unnecessary verbosity:

- Weigh whether replacing the local setup with the full skill is appropriate or overkill. Offer both lightweight options—using selected parts of the skill to inform or optimise the local implementation—and full-adoption options if the user does not mind the extra weight.
- For full adoption that stays current as the skill evolves, outline concise options with their key trade-offs and safeguards:
    - Pointing to the skill's raw remote URL.
    - Pointing to a local skill installation or repository clone. Prefer an existing clean clone dedicated to skill consumption—kept up to date and free of active development churn—over a working development clone, unless token overhead or isolation favours another approach.
    - Automating remote updates—either fetching only the required skills, referenced dependencies, and routing metadata, or syncing a dedicated clone—noting any safeguards already present or worth adding.
- Let the user choose the approach before modifying any source setup.

## Step 6: update routing and documentation

In this repository, run `sh script/sync-descriptions` to generate the new skill's `description` and add its row to the relevant `.agents/routes/<category>.md` table; never add route rows by hand. Then apply the approved updates to `AGENTS.md`—only if a category route was added—and `README.md`, and run `sh script/sync-descriptions --check`. Verify programmatically that all paths, UUIDs, and fallback URLs match across every updated file.
