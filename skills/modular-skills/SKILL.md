---
name: modular-skills
description: >
    When: Explicitly requested as a reference or referenced by another active
    skill. Activation manual: never activate proactively; apply only when the
    user explicitly says to use it or invokes it, or when another active skill
    references it with a `Use skill:` block per the `modular-skills`
    specification. Purpose: Pure architectural specification for modular,
    UUID-identified, composable skills. Specification for modular, composable
    Agent Skills: immutable UUIDv4 identities, structured `Use skill:` YAML
    references, local-first resolution with raw URL fallbacks, cycle prevention,
    deduplication principles, and host-agnostic repository conventions. Pure
    reference specification
disable-model-invocation: true
metadata:
    id: f4b44096-8e23-4c84-bd33-969c7d8a31be
    source: https://github.com/rzjnzk/skills
    author: Robert Zack Jaidyn Norris-Karr
    author-url: https://github.com/rzjnzk
    copyright: Copyright (c) 2026 Robert Zack Jaidyn Norris-Karr
    route: skill-management
    route-order: 2
    purpose: >-
        Pure architectural specification for modular, UUID-identified, composable
        skills. Specification for modular, composable Agent Skills: immutable UUIDv4
        identities, structured `Use skill:` YAML references, local-first resolution
        with raw URL fallbacks, cycle prevention, deduplication principles, and
        host-agnostic repository conventions. Pure reference specification
    trigger: >-
        Explicitly requested as a reference or referenced by another active skill
    activation: manual
---

# Modular skills specification

`metadata.id`: `f4b44096-8e23-4c84-bd33-969c7d8a31be`

Manual-only: use this skill only when the user explicitly says to use it or invokes it, or when another active skill references it with a `Use skill:` block per the `modular-skills` specification.

This skill is a pure architectural specification. By itself, it does not instruct an agent to create, edit, or delete files; any action must come from the user's prompt or from an invoking skill.

## Standard compliance and structure

- Follow the open Agent Skills specification at `agentskills.io`: each skill is a directory named `<skill-name>` containing `SKILL.md` plus optional `scripts/`, `references/`, and `assets/` subdirectories.
- Include the standard `agentskills.io` frontmatter fields—`name`, `description`, `license`, `compatibility`, `allowed-tools`, and `metadata`—so skills load cleanly across strict hosted clients as well as local agents. In this repository, the mandatory fields are `name`, `description`, and `metadata`, which must appear in that order, and additional fields are allowed after them; for example, a `manual` skill also carries the client-specific field `disable-model-invocation: true` and a manual-only line in its body for agents that ignore frontmatter.
- Use 4-space indentation for YAML frontmatter and code blocks unless a language or style skill specifies otherwise.
- Keep `SKILL.md` concise—ideally under 500 lines and 5,000 tokens—and move deep guidance, scripts, and templates into `references/`, `scripts/`, and `assets/` loaded on demand.

## Skill identity and frontmatter metadata

Every original skill carries an immutable UUIDv4 identifier so references remain verifiable even if the skill is renamed or collides with an unrelated local skill of the same name.

```yaml
---
name: example-skill
description: >
    Clear description of what the skill does and when to use it.
compatibility: Include only when specific environment requirements exist.
allowed-tools: Include only when pre-approved tools are genuinely warranted.
metadata:
    id: 00000000-0000-4000-8000-000000000000
    source: <repository-url>
    author: <author-name>
    author-url: <author-profile-url>
    copyright: Copyright (c) <year-or-range> <copyright-holder>
---
```

- Always generate new UUIDv4 values with a real cryptographic generator—such as `/proc/sys/kernel/random/uuid`, `uuidgen`, `python3 -c 'import uuid; print(uuid.uuid4())'`, or `node -e 'console.log(crypto.randomUUID())'`—never invent or hallucinate UUID strings in model output.
- Whenever placing an existing UUID across multiple files to link an identity—frontmatter, body headers, `.agents/routes/*.md`, and `Use skill:` blocks—verify programmatically that every linked copy matches identically and every distinct skill has a unique UUID.
- Order the mandatory `metadata` keys as `id`, `source`, `author`, `author-url`, and `copyright`, followed in this repository by the routing keys `route`, `route-order`, `purpose`, `trigger`, and `activation`; additional `metadata` keys may follow.
- Repeat `` `metadata.id`: `<uuid>` `` on the first line directly under `# Title` in the Markdown body so agents that strip YAML frontmatter can still verify the skill's identity.
- Include `compatibility` only when a skill has specific environment requirements; whenever present in frontmatter, repeat `` `compatibility`: <exact-value> `` directly below the `metadata.id` body line.
- Leave unmodified third-party skills untouched; do not inject `metadata.id` or attribution fields into upstream copies. This repository makes one exception: it adds a `metadata` mapping that holds only the routing fields, so third-party routing has the same source of truth as original skills.

## Reference syntax

Reference another skill using the lead-in `Use skill:` followed by a 4-space-indented `yaml` code block:

````markdown
Use skill:

```yaml
skill: example-skill
metadata.id: 00000000-0000-4000-8000-000000000000
fallback: <raw-file-url>
arguments:
    - key=value
context: |
    Optional multi-line instructions or narrowed context for this call.
```
````

- Required fields: `skill`, `metadata.id`, and `fallback`.
- Optional fields: `arguments` as a YAML list, and `context` as a YAML string or block scalar. Omit optional fields when unused.
- Referenced skills inherit the active conversation and prompt context by default unless narrowed in `context`.

## Resolution and cycle prevention

Every skill that references at least one other skill must include the following two-sentence resolution rule once near the top of its body, immediately after the `metadata.id` and optional `compatibility` lines:

```markdown
Resolve referenced skills locally first—checking installed skills, then sibling `skills/<name>/SKILL.md`—and confirm `metadata.id` matches; fetch the fallback URL only if missing locally or the ID mismatches. Track loaded `metadata.id` values in context and never re-read an already loaded skill; simply note and apply it at each subsequent reference.
```

Resolution rules in full:

1. **Local first:** Search installed skills, then sibling paths such as `skills/<skill>/SKILL.md` in the current repository. Verify that `metadata.id` in frontmatter or the body header matches the reference's `metadata.id`.
2. **Remote fallback:** Fetch `fallback` only when the skill is absent locally, cannot be read due to directory sandboxing, or has a mismatched `metadata.id`.
3. **Graceful degradation:** If neither local resolution nor the fallback URL succeeds—for instance in an offline sandbox—explicitly inform the user which referenced skill could not be loaded rather than silently ignoring it.
4. **Loop and duplicate protection:** Maintain the set of `metadata.id` values already loaded into context. If a reference matches a loaded ID—whether repeated in the same skill or encountered transitively in a cycle—do not re-read the file; simply acknowledge that the skill applies at the new reference point as well.

## Host-agnostic remote URLs

- Never hardcode a specific user, repository, or Git hosting provider into generic skill workflows or specifications.
- When generating `fallback` URLs inside a local Git repository, derive the raw file base URL from `git remote get-url origin` and the active default branch—supporting GitHub, GitLab, Codeberg, Gitea, Forgejo, Bitbucket, or any custom host.
- If a remote URL cannot be determined automatically, ask the user how to proceed before inventing a placeholder.
- Preserve existing attribution metadata—`source`, `author`, `author-url`, and `copyright`—on inherited upstream skills when a repository is cloned, forked, or created from a template, while updating operational `fallback` URLs to the new repository.

## Deduplication and modularity principles

- Extract shared instructions into a separate reusable skill—or replace them with a `Use skill:` reference to an existing skill—only when two or more skills share instructions with an identical effect.
- Never discard nuance, edge cases, or context-specific constraints when deduplicating; pass call-specific variations through `arguments` or `context`, or keep genuinely distinct instructions separate.
- Keep each skill a coherent, maintainable unit; avoid fragmenting a single focused workflow into trivial micro-skills that add loading overhead without reuse value.

## Repository routing layout

- Each skill's `SKILL.md` frontmatter is the single source of truth for routing. Its `metadata` records `route`, `route-order`, `purpose`, `trigger`, and `activation`, and `script/sync-descriptions` generates the frontmatter `description`—in the form `When: <trigger>. Activation <auto|ask|manual>: <meaning>. Purpose: <purpose>`—and the route tables from those fields. Agents that read only `name` and `description` therefore receive the routing directly.
- `AGENTS.md` at the repository root acts as a lightweight category router pointing to `.agents/routes/<category>.md`, keeping startup token overhead low as a repository grows.
- Each generated `.agents/routes/<category>.md` table uses the columns `skill_name`, `metadata.id`, `relative_path`, `purpose`, `trigger_condition`, and `activation`.
- Valid `activation` values are `auto`—apply automatically when `trigger_condition` matches, `ask`—ask the user before applying when `trigger_condition` matches, and `manual`—use only when explicitly invoked by the user or referenced by another skill.
- Direct user instructions, project `AGENTS.md` files, and agent memory always override any `trigger_condition` or `activation` setting.
- `README.md` at the repository root serves as a flat human-readable overview and is not required reading for AI agents.
