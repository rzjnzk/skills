---
name: delete-skill
description: >
    When: User asks to delete or remove one or more skills from a skills
    repository. Activation auto: load and apply the skill automatically whenever
    the skill's When condition matches. Purpose: Audit dependencies, present
    exact removal plans and repercussions upfront, and safely delete skills.
    Safely delete one or more skills from a repository or collection; audits
    external `modular-skills` references, suppresses internal-only warnings
    within multi-skill deletions, presents every exact file deletion, line
    removal, and potential repercussion upfront, and removes references cleanly
    before deleting files
compatibility: Requires read and write access to the target skills repository or collection.
metadata:
    id: 63bac592-cf14-48b2-af92-8b03d29f08f8
    source: https://github.com/rzjnzk/skills
    author: Robert Zack Jaidyn Norris-Karr
    author-url: https://github.com/rzjnzk
    copyright: Copyright (c) 2026 Robert Zack Jaidyn Norris-Karr
    route: skill-management
    route-order: 6
    purpose: >-
        Audit dependencies, present exact removal plans and repercussions upfront,
        and safely delete skills. Safely delete one or more skills from a repository
        or collection; audits external `modular-skills` references, suppresses
        internal-only warnings within multi-skill deletions, presents every exact
        file deletion, line removal, and potential repercussion upfront, and removes
        references cleanly before deleting files
    trigger: >-
        User asks to delete or remove one or more skills from a skills repository
    activation: auto
---

# Delete one or more skills safely

`metadata.id`: `63bac592-cf14-48b2-af92-8b03d29f08f8`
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
skill: use-skills
metadata.id: 3a4d047b-3d1f-4925-8514-caccedd2ec17
fallback: https://raw.githubusercontent.com/rzjnzk/skills/master/skills/use-skills/SKILL.md
context: |
    Do the skill work in the local clone of the skills repository, then offer to commit and push, following the development cycle in `use-skills`.
```

## Workflow

1. **Resolve the deletion set:**
    - Confirm the exact skill or set of skills to delete and verify each target directory and `metadata.id` exists.

2. **Audit all references across the repository:**
    - Search efficiently by both skill name—with strict token boundaries—and `metadata.id` across `skills/`, `AGENTS.md`, `.agents/routes/`, `README.md`, workflows, and scripts.
    - Partition referencing skills into two groups:
        - **External references:** Skills *outside* the deletion set that reference any skill inside the deletion set via `modular-skills` or prose.
        - **Internal-only references:** References exclusively between skills that are all inside the same deletion set. When deleting multiple skills and no external skill references any of them, do not raise an unnecessary cross-reference warning.

3. **Present exact planned actions and repercussions upfront:**
    - Before deleting or editing anything, present a complete, explicit plan via `ask-first` listing:
        - Every exact directory and file that will be deleted.
        - Every exact line or block that will be removed or edited in `AGENTS.md`, `README.md`, and any other files, noting that rows in the generated `.agents/routes/*.md` tables disappear when `script/sync-descriptions` runs after the skill directories are deleted.
        - Every potential repercussion—including external skills whose `Use skill:` dependency will break, any `.agents/routes/<category>.md` file that would become empty and whether to remove its route from `AGENTS.md`, and any broken README or workflow examples.
    - Ask the user how to handle any repercussions and wait for explicit approval before making changes.

4. **Execute in safe order and verify:**
    - First remove or update all approved references across `AGENTS.md`, `README.md`, and any other affected files.
    - Next delete the target skill directories—using `git rm -r` inside a Git repository.
    - In this repository, run `sh script/sync-descriptions` to remove the deleted skills' rows from the generated `.agents/routes/*.md` tables and any route file that becomes empty; never edit those tables by hand. If a route file is removed, remove its category row from `AGENTS.md` as approved.
    - Run `sh script/sync-descriptions --check`, then run a final search by name and `metadata.id` to verify no unintended dangling references remain.
