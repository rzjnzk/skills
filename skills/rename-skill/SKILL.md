---
name: rename-skill
description: >
    Rename a skill directory and frontmatter `name` while preserving its
    immutable `metadata.id`, and safely update every exact reference across
    `AGENTS.md`, `.agents/routes/`, `README.md`, `modular-skills` `Use skill:`
    blocks, and other files without corrupting coincidental substring matches.
compatibility: Requires read and write access to the target skills repository or collection.
metadata:
    id: 9ab84b94-a093-4b2d-a49c-9d31d67fd899
    source: https://github.com/rzjnzk/skills
    author: Robert Zack Jaidyn Norris-Karr
    author-url: https://github.com/rzjnzk
    copyright: Copyright (c) 2026 Robert Zack Jaidyn Norris-Karr
---

# Rename a skill safely

`metadata.id`: `9ab84b94-a093-4b2d-a49c-9d31d67fd899`
`compatibility`: Requires read and write access to the target skills repository or collection.

Resolve referenced skills locally first—checking installed skills, then sibling `skills/<name>/SKILL.md`—and confirm `metadata.id` matches; fetch the fallback URL only if missing locally or the ID mismatches. Track loaded `metadata.id` values in context and never re-read an already loaded skill; simply note and apply it at each subsequent reference.

Use skill:

```yaml
skill: ask-first
metadata.id: 112f7dc2-be25-4486-93b4-dce93da339b5
fallback: https://raw.githubusercontent.com/rzjnzk/skills/master/skills/ask-first/SKILL.md
```

Use skill:

```yaml
skill: modular-skills
metadata.id: 59bf2e14-34ba-4f5d-aacb-660817958eb1
fallback: https://raw.githubusercontent.com/rzjnzk/skills/master/skills/modular-skills/SKILL.md
```

Use skill:

```yaml
skill: writing-style
metadata.id: 4d353e9b-c94d-4b3b-a839-05d3d368e9fc
fallback: https://raw.githubusercontent.com/rzjnzk/skills/master/skills/writing-style/SKILL.md
context: |
    Apply to any edited prose or descriptions touched during the rename.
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
        - `AGENTS.md` and `.agents/routes/*.md`—both `skill_name` and `relative_path`.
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
    - Run a final token-bounded search for `<old-name>` to confirm no stale references remain and verify that all updated relative paths exist.
