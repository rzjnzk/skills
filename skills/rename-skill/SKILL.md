---
name: rename-skill
description: >
    When: User asks to rename a skill and update references across a skills
    repository. Activation auto: load and apply the skill automatically whenever
    the skill's When condition matches. Purpose: Safely rename a skill while
    preserving `metadata.id` and updating every exact reference. Rename a skill
    directory and frontmatter `name` while preserving its immutable
    `metadata.id`, and safely update every exact reference across `AGENTS.md`,
    `.agents/routes/`, `README.md`, `modular-skills` `Use skill:` blocks, and
    other files without corrupting coincidental substring matches
compatibility: Requires read and write access to the target skills repository or collection.
metadata:
    id: 98bc9d6e-1d4b-44cf-9fc4-2b6a8faf25dd
    source: https://github.com/rzjnzk/skills
    author: Robert Zack Jaidyn Norris-Karr
    author-url: https://github.com/rzjnzk
    copyright: Copyright (c) 2026 Robert Zack Jaidyn Norris-Karr
    route: skill-management
    route-order: 5
    purpose: >-
        Safely rename a skill while preserving `metadata.id` and updating every
        exact reference. Rename a skill directory and frontmatter `name` while
        preserving its immutable `metadata.id`, and safely update every exact
        reference across `AGENTS.md`, `.agents/routes/`, `README.md`,
        `modular-skills` `Use skill:` blocks, and other files without corrupting
        coincidental substring matches
    trigger: >-
        User asks to rename a skill and update references across a skills repository
    activation: auto
---

# Rename a skill safely

`metadata.id`: `98bc9d6e-1d4b-44cf-9fc4-2b6a8faf25dd`
`compatibility`: Requires read and write access to the target skills repository or collection.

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
    Apply to any edited prose or descriptions touched during the rename.
```

Use skill:

```yaml
skill: use-skills
metadata.id: 3a4d047b-3d1f-4925-8514-caccedd2ec17
fallback: https://raw.githubusercontent.com/rzjnzk/skills/master/skills/use-skills/SKILL.md
context: |
    Do the skill work in the local clone of the skills repository, then offer to commit and push, following the development cycle in `use-skills`.
```

## Workflow

1. **Validate inputs upfront:**
    - Confirm the source skill, target name, and repository path via `ask-first` if not already explicit.
    - Verify the new name conforms to `agentskills.io` rules: 1–64 lowercase ASCII letters, digits, or single hyphens, with no leading, trailing, or consecutive hyphens.
    - Verify the target directory does not already exist and record the skill's immutable `metadata.id`.

2. **Locate all references efficiently:**
    - Run targeted, token-bounded searches—such as `rg` with strict non-identifier boundaries around the old name, plus a search for the skill's `metadata.id`—rather than reading unrelated files into context.
    - Enumerate every location referencing the skill:
        - The skill directory and its `SKILL.md` frontmatter `name:`.
        - `AGENTS.md`, and the generated `.agents/routes/*.md` tables—both `skill_name` and `relative_path`, which `script/sync-descriptions` regenerates from the renamed folder.
        - `README.md`—the human-readable skills table and any installation examples.
        - All `Use skill:` YAML blocks—both `skill:` and the `fallback:` raw URL path, verified against `metadata.id`.
        - Any remaining backtick references, scripts, workflows, or relative paths across the repository.

3. **Prevent accidental substring corruption:**
    - Never run a blind global find-and-replace across the repository.
    - Exclude coincidental substring matches where the old name appears inside a longer identifier, word, or unrelated path.
    - If any match is ambiguous, present it to the user via `ask-first` before editing.

4. **Apply and verify:**
    - Move `skills/<old-name>` to `skills/<new-name>`—using `git mv` inside a Git repository.
    - Update `name:` in `skills/<new-name>/SKILL.md` while keeping `metadata.id` completely unchanged.
    - Update all confirmed references cleanly.
    - In this repository, run `sh script/sync-descriptions` to regenerate the `.agents/routes/*.md` tables with the new name and path, then run `sh script/sync-descriptions --check`; never edit those tables by hand.
    - Run a final token-bounded search for `<old-name>` to confirm no stale references remain and verify that all updated relative paths exist.
