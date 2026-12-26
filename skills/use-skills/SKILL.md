---
name: use-skills
description: >
    When: Explicitly invoked to load or re-consult the repository skills index.
    Activation manual: never activate proactively; apply only when the user
    explicitly says to use it or invokes it, or when another active skill
    references it with a `Use skill:` block per the `modular-skills`
    specification. Purpose: Load and consult the repository `AGENTS.md` routing
    index on demand, resolving it locally first with a remote raw URL fallback,
    and traverse only relevant category routes to apply matching skills
    according to their activation rules. Use when installed without a local
    repository checkout or whenever ensuring the agent consults the full skills
    index
compatibility: >
    Requires access to a local checkout of the skills repository or outbound
    network access to fetch the remote `AGENTS.md` routing index.
disable-model-invocation: true
metadata:
    id: 3a4d047b-3d1f-4925-8514-caccedd2ec17
    source: https://github.com/rzjnzk/skills
    author: Robert Zack Jaidyn Norris-Karr
    author-url: https://github.com/rzjnzk
    copyright: Copyright (c) 2026 Robert Zack Jaidyn Norris-Karr
    route: skill-management
    route-order: 1
    purpose: >-
        Load and consult the repository `AGENTS.md` routing index on demand,
        resolving it locally first with a remote raw URL fallback, and traverse only
        relevant category routes to apply matching skills according to their
        activation rules. Use when installed without a local repository checkout or
        whenever ensuring the agent consults the full skills index
    trigger: >-
        Explicitly invoked to load or re-consult the repository skills index
    activation: manual
---

# Load and apply the skills index

`metadata.id`: `3a4d047b-3d1f-4925-8514-caccedd2ec17`
`compatibility`: Requires access to a local checkout of the skills repository or outbound network access to fetch the remote `AGENTS.md` routing index.

Manual-only: use this skill only when the user explicitly says to use it or invokes it, or when another active skill references it with a `Use skill:` block per the `modular-skills` specification.

Consult the skills repository routing index so that every skill relevant to the current task is discovered and applied without wasting tokens on unrelated skills.

## Step 1: locate `AGENTS.md`

Resolve the root routing index in order:

1. **Local first:** Check for `AGENTS.md` at the root of the local skills repository clone—for example, two levels above `skills/use-skills/SKILL.md` or in any known local skills repository path.
2. **Remote fallback:** If `AGENTS.md` is not available locally—such as in a standalone managed skill installation—fetch it from:
    `https://raw.githubusercontent.com/rzjnzk/skills/master/AGENTS.md`
3. If neither local nor remote access succeeds, inform the user that the routing index could not be reached and ask how to proceed.

## Step 2: route selectively and apply

- When the skills are installed, each skill's frontmatter `description` already states its `When:` trigger and `Activation`, and installed skills may not include `AGENTS.md` or `.agents/routes/`. Prefer those descriptions, and use the route files below when they are available or when a description lacks routing.
- Read the category routing table in `AGENTS.md` and open **only** the `.agents/routes/<category>.md` files whose `open_when` condition matches the current task—using local files first and the matching remote raw path only as a fallback. These route files are generated from skill frontmatter.
- For each matching skill row in an opened route file, follow its `activation` rule:
    - `auto`: load and apply the skill automatically.
    - `ask`: ask the user before loading and applying the skill.
    - `manual`: do not activate proactively; apply only when explicitly invoked by the user or referenced by another active skill.
- Always honour overrides from direct user instructions, project `AGENTS.md` files, and agent memory over any route's `trigger_condition` or `activation` setting.
- Resolve any referenced skills inside activated skills according to the resolution rule in `AGENTS.md`, tracking loaded `metadata.id` values to prevent duplicate reads or loops.
