# Idea: `update-skill` Guided Skill Update Workflow

- **Status:** Planned new skill—or focused single-skill mode inside `maintain-skills`
- **Related skills and ideas:** `maintain-skills`, `create-skill`, `rename-skill`, `delete-skill`, `modular-skills`

## Purpose

Provide a crisp, repeatable workflow whenever modifying an existing skill so routine edits never leave frontmatter, metadata, routing tables, documentation, or cross-skill references out of sync.

## Responsibilities

1. **Locate and validate the target skill:** Confirm directory name, frontmatter `name`, immutable `metadata.id`, and whether the skill is original or an unmodified third-party copy—refusing silent edits to third-party skills unless explicitly requested.
2. **Apply requested behavioural updates:** Preserve 4-space YAML and code indentation, `agentskills.io` six-key frontmatter portability, and `writing-style` compliance.
3. **Sync metadata and body headers:**
    - Keep `metadata` key order exact: `id`, `source`, `author`, `author-url`, `copyright`.
    - Update `metadata.copyright` end year to the current year when `metadata.source` belongs to the active repository.
    - Keep `compatibility` and `allowed-tools` accurate, repeating `` `compatibility`: <exact-value> `` directly below `` `metadata.id` `` in the body whenever `compatibility` is present.
4. **Sync repository surfaces:**
    - Update the skill's `metadata.purpose` in its frontmatter and its `README.md` row if its scope changed—leaving `metadata.trigger` and `metadata.activation` untouched unless the user explicitly asked to change them—then run `sh script/sync-descriptions` to regenerate the `description` and the `.agents/routes/<category>.md` tables, never editing them by hand.
    - Check whether any dependent `Use skill:` blocks across other skills need updated `arguments` or `context`, and update affected entries in `.agents/ideas/`.
5. **Run repository validation:** Run local validation tests—such as `.github/scripts/test-skills.sh`—to confirm zero regressions.

## Open Design Questions

1. Decide whether `update-skill` warrants its own dedicated skill alongside `create-skill`, `rename-skill`, and `delete-skill`, or whether adding a targeted single-skill mode to `maintain-skills` avoids unnecessary overlap.
