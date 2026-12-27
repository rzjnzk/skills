# Antigravity

Last verified: 2026-12-27

Sources:

- https://antigravity.google/docs/skills
- https://antigravity.google/docs/customization-discovery/
- https://antigravity.google/docs/rules/

This file overrides the general instructions in `../SKILL.md` where they conflict.

## Where Antigravity loads skills

- Workspace: `<workspace-root>/.agents/skills/<skill-folder>/`, and `.agents/skills/` in each parent folder up to the repository root. The older `.agent/skills` is still read.
- Global, Antigravity App and CLI: `~/.gemini/config/skills/<skill-folder>/`, which takes precedence over `~/.agents/skills/<skill-folder>/`.
- The standalone Antigravity IDE reads `<workspace-root>/.agents/skills/` and `~/.gemini/config/skills/`, and also the legacy `~/.gemini/antigravity/skills/`.
- The Antigravity CLI also reads `~/.gemini/antigravity-cli/skills/` and `~/.gemini/skills/`.
- Antigravity scans `skills/` one level deep. A discovery manifest, `.agents/skills.json` in a workspace or `~/.gemini/config/skills.json` globally, can load skills from another directory. Absolute and `~`-prefixed paths work, and a manifest adds to the standard folders rather than replacing them.
- Remote conversations load repository skills committed under `.agents/skills` in attached repositories. Skills installed only on the local machine are not available there. This repository's `.agents/skills.json` registers its `skills/` directory.
- On Windows, `~` is the user profile folder.

## Install

1. Clone the repository once, for example to `~/skills`:

    ```sh
    git clone https://github.com/rzjnzk/skills.git ~/skills
    ```

2. Run `sh script/setup` in the clone.
3. Register the clone's `skills/` directory in the global manifest `~/.gemini/config/skills.json`, using the absolute path of the clone:

    ```json
    {
        "entries": [
            { "path": "/home/<user>/skills/skills" }
        ]
    }
    ```

    Because Antigravity reads the clone directly, later updates need only a `git pull`, with no copying. If a manifest already exists, add the entry to its `entries` list instead of replacing the file.
4. Do not also copy the skills into `~/.gemini/config/skills/` or `~/.agents/skills/`, because duplicate names compete by precedence.
5. In the Antigravity CLI, run `/skills reload` if skills were added or changed while it was running.

## Keep up to date

- At the start of a session, at most once, run `git -C ~/skills pull --ff-only` without reading more than its result line. The registered skills then match the clone.
- If the pull fails because of local changes, do not discard them; tell the user.

## Conditional use

- On every turn, Antigravity sees each skill's name and description, and reads the full `SKILL.md` when a skill looks relevant. Each description here begins with `When:` and `Activation`, so apply the `auto`, `ask`, and `manual` rules from the general instructions using that text.
- The user can invoke a skill by typing `/<skill-name>` or by naming it. Treat that as an explicit invocation, which activates a `manual` skill.
- The documentation does not say that Antigravity honours `disable-model-invocation: true`. Rely on the manual-only line in the body of each `manual` skill.
- Global `AGENTS.md` or `GEMINI.md` files, such as `~/.gemini/GEMINI.md`, are always active. Do not copy the skills index into them, because that spends tokens on every turn.

## Development cycle

- Make skill changes in the clone, for example `~/skills`, following the repository's `AGENTS.md`.
- When finished, offer to commit, following `umbrella-commit`, and to push to `master`. Push only after the user agrees.

## Check this setup

When you use or set up the skills, at most once per session or when something fails, check cheaply against the sources above whether Antigravity's skill locations, manifests, invocation, or limits have changed, or whether a cheaper update method exists. If so, update this file in the clone through the development cycle, update the `Last verified:` line, and offer to commit and push.

TODO: see the TODO section of the repository `AGENTS.md` for per-agent activation overrides, which are not implemented.
