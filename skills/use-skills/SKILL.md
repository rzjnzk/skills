---
name: use-skills
description: >
    Load and consult the repository `AGENTS.md` skill routing index on demand,
    resolving it locally first with a remote raw URL fallback, and traverse
    only relevant category routes to apply matching skills according to their
    activation rules. Use when installed without a local repository checkout
    or whenever ensuring the agent consults the full skills index.
compatibility: >
    Requires access to a local checkout of the skills repository or outbound
    network access to fetch the remote `AGENTS.md` routing index.
metadata:
    id: 6bd67f8b-4ab5-45e7-994c-0cd0e4c49f6d
    source: https://github.com/rzjnzk/skills
    author: Robert Zack Jaidyn Norris-Karr
    author-url: https://github.com/rzjnzk
    copyright: Copyright (c) 2026 Robert Zack Jaidyn Norris-Karr
---

# Load and apply the skills index

`metadata.id`: `6bd67f8b-4ab5-45e7-994c-0cd0e4c49f6d`
`compatibility`: Requires access to a local checkout of the skills repository or outbound network access to fetch the remote `AGENTS.md` routing index.

Consult the skills repository routing index so that every skill relevant to the current task is discovered and applied without wasting tokens on unrelated skills.

## Step 1: locate `AGENTS.md`

Resolve the root routing index in order:

1. **Local first:** Check for `AGENTS.md` at the root of the local skills repository clone—for example, two levels above `skills/use-skills/SKILL.md` or in any known local skills repository path.
2. **Remote fallback:** If `AGENTS.md` is not available locally—such as in a standalone managed skill installation—fetch it from:
    `https://raw.githubusercontent.com/rzjnzk/skills/master/AGENTS.md`
3. If neither local nor remote access succeeds, inform the user that the routing index could not be reached and ask how to proceed.

## Step 2: route selectively and apply

- Read the category routing table in `AGENTS.md` and open **only** the `.agents/routes/<category>.md` files whose `open_when` condition matches the current task—using local files first and the matching remote raw path only as a fallback.
- For each matching skill row in an opened route file, follow its `activation` rule:
    - `auto`: load and apply the skill automatically.
    - `ask`: ask the user before loading and applying the skill.
    - `manual`: do not activate proactively; apply only when explicitly invoked by the user or referenced by another active skill.
- Always honour overrides from direct user instructions, project `AGENTS.md` files, and agent memory over any route's `trigger_condition` or `activation` setting.
- Resolve any referenced skills inside activated skills according to the resolution rule in `AGENTS.md`, tracking loaded `metadata.id` values to prevent duplicate reads or loops.
