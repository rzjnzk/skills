---
name: delete-skill
description: >
    Safely delete one or more skills from a repository or collection. Audits
    external `modular-skills` references, suppresses internal-only warnings
    within multi-skill deletions, presents every exact file deletion, line
    removal, and potential repercussion upfront, and removes references cleanly
    before deleting files.
compatibility: Requires read and write access to the target skills repository or collection.
metadata:
    id: 86050d30-554c-42d3-90ed-108b9e57b941
    source: https://github.com/rzjnzk/skills
    author: Robert Zack Jaidyn Norris-Karr
    author-url: https://github.com/rzjnzk
    copyright: Copyright (c) 2026 Robert Zack Jaidyn Norris-Karr
---

# Delete one or more skills safely

`metadata.id`: `86050d30-554c-42d3-90ed-108b9e57b941`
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
        - Every exact line or block that will be removed or edited in `AGENTS.md`, `.agents/routes/*.md`, `README.md`, and any other files.
        - Every potential repercussion—including external skills whose `Use skill:` dependency will break, any `.agents/routes/<category>.md` file that would become empty and whether to remove its route from `AGENTS.md`, and any broken README or workflow examples.
    - Ask the user how to handle any repercussions and wait for explicit approval before making changes.

4. **Execute in safe order and verify:**
    - First remove or update all approved references across `AGENTS.md`, `.agents/routes/*.md`, `README.md`, and any other affected files.
    - Next delete the target skill directories—using `git rm -r` inside a Git repository.
    - Run a final search by name and `metadata.id` to verify no unintended dangling references remain.
