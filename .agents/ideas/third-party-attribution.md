# Idea: `third-party-attribution` Licence and Attribution Tracking Skill

- **Status:** Planned new skill
- **Related skills and ideas:** `writing-style`, [`comment-style.md`](comment-style.md)

## Purpose

Provide a repeatable, legally cautious workflow for attributing third-party excerpts, code snippets, documentation quotes, and assets inside repositories while preserving upstream licence compliance and keeping content directories uncluttered.

## Proposed Workflow

1. **Centralised licence directory:** Store each upstream source's attribution metadata and full required licence text in a dedicated subdirectory under root `licences/<source-slug>/`—indexed in `licences/README.md`—rather than scattering licence files inside content directories.
2. **Line-level excerpt boundaries:** Wrap third-party excerpts inside content files with lightweight delimiters—such as `<!-- BEGIN source: <source-slug> -->` and `<!-- END source: <source-slug> -->` in Markdown—linking cleanly to `licences/<source-slug>/README.md`.
3. **Generalised AI-assistance attribution disclaimer:** Maintain a canonical `## Attribution Disclaimer` section in `licences/README.md` noting that some attribution records, copyright statements, licence classifications, SPDX identifiers, and excerpt boundaries may have been compiled or updated with automated AI assistance, affirming zero claim of ownership over third-party material, providing notices in good faith without legal warranty, and welcoming correction or removal requests.
4. **Lean paired `TODO:` verification comments:** Place a concise imperative `<!-- TODO: ... -->` comment next to every unverified attribution pointing to both its paired record—content file or `licences/<source-slug>/README.md`—and `licences/README.md#attribution-disclaimer` so every pending human check is exhaustively searchable via `TODO:`.
5. **Automated validation hook:** Encourage pairing the layout with a CI check verifying that every `BEGIN source:` delimiter matches an existing `licences/<source-slug>/` directory and every unverified entry carries a verification `TODO:` comment.

## Open Design Questions

1. Confirm skill name and whether to cover code-file SPDX headers alongside Markdown documentation excerpts.
