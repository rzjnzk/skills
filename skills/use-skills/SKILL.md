---
name: use-skills
description: >
    When: Explicitly invoked to load, install, update, or re-consult the skills
    or the repository skills index, or referenced by a skill-management skill.
    Activation manual: never activate proactively; apply only when the user
    explicitly says to use it or invokes it, or when another active skill
    references it with a `Use skill:` block per the `modular-skills`
    specification. Purpose: Install the skills from the skills repository, keep
    the local clone and the installed copies up to date in the cheapest way for
    the current agent, apply skills according to their activation rules, and
    carry out skill development in the local clone before offering to commit and
    push. Load and consult the repository `AGENTS.md` routing index on demand,
    resolving it locally first with a remote raw URL fallback, and traverse only
    relevant category routes to apply matching skills according to their
    activation rules. Use when installed without a local repository checkout or
    whenever ensuring the agent consults the full skills index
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
        Install the skills from the skills repository, keep the local clone and the
        installed copies up to date in the cheapest way for the current agent, apply
        skills according to their activation rules, and carry out skill development
        in the local clone before offering to commit and push. Load and consult the
        repository `AGENTS.md` routing index on demand, resolving it locally first
        with a remote raw URL fallback, and traverse only relevant category routes
        to apply matching skills according to their activation rules. Use when
        installed without a local repository checkout or whenever ensuring the agent
        consults the full skills index
    trigger: >-
        Explicitly invoked to load, install, update, or re-consult the skills or the
        repository skills index, or referenced by a skill-management skill
    activation: manual
---

# Install, update, and apply the skills

`metadata.id`: `3a4d047b-3d1f-4925-8514-caccedd2ec17`
`compatibility`: Requires access to a local checkout of the skills repository or outbound network access to fetch the remote `AGENTS.md` routing index.

Manual-only: use this skill only when the user explicitly says to use it or invokes it, or when another active skill references it with a `Use skill:` block per the `modular-skills` specification.

## Agent router

If you are Grok Bot, read `references/grok-bot.md`. If you are Antigravity, read `references/antigravity.md`. If another file under `references/` names your agent, read that file. An agent-specific file overrides the general instructions below where they conflict. If you cannot read extra files, or no file names your agent, follow the general instructions.

## General instructions

These instructions apply to any agent. They let the agent install the skills from `https://github.com/rzjnzk/skills` on branch `master`, keep them current, apply them conditionally, and develop them in the repository.

### Install

1. Keep one local clone of the repository, for example `~/skills` or an existing clone the user already uses. If none exists, run `git clone https://github.com/rzjnzk/skills.git`.
2. In that clone, run `sh script/setup` once so the tracked pre-commit hook regenerates descriptions and route tables.
3. Make every folder under the clone's `skills/` available to the agent in the location the agent loads skills from. Prefer registering or linking the clone's `skills/` directory, so that a later `git pull` updates the installed skills without copying. Otherwise copy each skill folder, including its `references/`, `scripts/`, and `assets/` subfolders, into that location.
4. If pointed to the repository remotely without a local installation, ask whether to read skills remotely on demand or install them locally; if the user chooses installation, install autonomously if able or provide the relevant install command.

### Keep up to date

- Keep the clone current with `git pull --ff-only`, and keep the installed copies current by overwriting older versions with the versions in the clone. Never leave an older installed copy in place beside a newer one.
- Check cheaply: at most once per session, or when a skill fails or looks outdated, and skip the check when the clone was already updated in this session. Prefer the cheapest method your agent supports, such as a background update, a scheduled job, or a link to the clone.
- If the clone has uncommitted local changes, do not discard them; tell the user instead.

### Conditional use

Each skill's frontmatter `description` states its `When:` condition and its `Activation`:

- `auto`: load and apply the skill automatically whenever the skill's When condition matches.
- `ask`: pause and ask the user whether to apply the skill whenever the skill's When condition matches.
- `manual`: never activate proactively; apply only when the user explicitly says to use it or invokes it, or when another active skill references it with a `Use skill:` block per the `modular-skills` specification.

Direct user instructions, project `AGENTS.md` files, and agent memory always override any trigger or activation setting.

### Development cycle

- Whenever you create, edit, rename, delete, or otherwise change a skill, do the work in the local clone of `rzjnzk/skills`, not only in an installed copy, so the change can reach every agent.
- Follow the repository's `AGENTS.md`: edit routing fields in frontmatter, never a generated `description` or route table, and run `sh script/sync-descriptions`.
- When the work is finished, offer to commit, following `umbrella-commit`, and to push to `master`. Push only after the user agrees. After a push, the other agents receive the change through their own update method.

### Check your agent's setup

When you use or set up the skills, at most once per session or when something fails, check cheaply whether your agent's skill setup or recommended approach has changed, such as new skill locations, new trigger or tool features, changed limits, or cheaper update methods. If it has, update your agent's file under `references/` in the clone, or add a new agent file and a router line for an agent that has none, through the development cycle above, and offer to commit and push. Keep each agent file's `Last verified:` line current.

## Consult the skills index

Consult the skills repository routing index so that every skill relevant to the current task is discovered and applied without wasting tokens on unrelated skills.

### Step 1: locate `AGENTS.md`

Resolve the root routing index in order:

1. **Local first:** Check for `AGENTS.md` at the root of the local skills repository clone—for example, two levels above `skills/use-skills/SKILL.md` or in any known local skills repository path.
2. **Remote fallback:** If `AGENTS.md` is not available locally—such as in a standalone managed skill installation—fetch it from:
    `https://raw.githubusercontent.com/rzjnzk/skills/master/AGENTS.md`
3. If neither local nor remote access succeeds, inform the user that the routing index could not be reached and ask how to proceed.

### Step 2: route selectively and apply

- When the skills are installed, each skill's frontmatter `description` already states its `When:` trigger and `Activation`, and installed skills may not include `AGENTS.md` or `.agents/routes/`. Prefer those descriptions, and use the route files below when they are available or when a description lacks routing.
- Read the category routing table in `AGENTS.md` and open **only** the `.agents/routes/<category>.md` files whose `open_when` condition matches the current task—using local files first and the matching remote raw path only as a fallback. These route files are generated from skill frontmatter.
- For each matching skill row in an opened route file, follow its `activation` rule:
    - `auto`: load and apply the skill automatically.
    - `ask`: ask the user before loading and applying the skill.
    - `manual`: do not activate proactively; apply only when explicitly invoked by the user or referenced by another active skill.
- Always honour overrides from direct user instructions, project `AGENTS.md` files, and agent memory over any route's `trigger_condition` or `activation` setting.
- Resolve any referenced skills inside activated skills according to the resolution rule in `AGENTS.md`, tracking loaded `metadata.id` values to prevent duplicate reads or loops.
