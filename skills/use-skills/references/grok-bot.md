# Grok Bot

Last verified: 2026-12-27

Sources: the Grok Bot skill library and its on-box mirror, checked on the shared Grok Bot computer on 2026-12-27. No public documentation link is recorded for these behaviours.

This file overrides the general instructions in `../SKILL.md` where they conflict.

## How skills are stored

- All of the user's Grok bots share one skill library. Only a chat turn's skill-save tool can write it, with action `write`, `id` set to the skill slug, scope `user`, and the `name`, `description`, `body`, and folder of extra files.
- A whole string argument of the form `$file:/abs/path` is replaced by that file's contents. Pass `description` and `body` as `$file:` arguments so the turn stays cheap.
- Routine runs cannot call the skill-save tool.
- The on-box mirror at `/home/box/agent-data/workflows` is read-only in effect; direct edits there are ignored. Do not edit it.

## Keeping the library up to date

- A dedicated low-context bot named `skills sync` owns a routine with an event trigger on the GitHub connector's `list_commits` for `rzjnzk/skills` on `master`.
- The routine run does nothing but hand back to its parent bot, `skills sync`.
- The parent runs one command, `sh /workspace/skills-sync/skills/use-skills/scripts/grok-sync`, without waiting to inspect anything beyond its printed lines.
- The script pulls `/workspace/skills-sync`, cloning it from `https://github.com/rzjnzk/skills` if it is missing, and stages each new or changed skill under `/workspace/skills-stage/<slug>/`. It prints one slug per line, a line `REMOVED <slug>` for each deleted skill folder, and a final line `HEAD <hash>`.
- For each printed slug, the parent calls the skill-save tool once with `id` set to the slug, `name` set to the slug, `description` as `$file:/workspace/skills-stage/<slug>/DESC.txt`, `body` as `$file:/workspace/skills-stage/<slug>/BODY.md`, and the extra-files folder `/workspace/skills-stage/<slug>/files` when that folder exists. Saving overwrites the older version.
- It deletes nothing. It reports each `REMOVED <slug>` line to the owner and never removes a skill from the library automatically, including after a rename.
- After the saves succeed, it runs `sh /workspace/skills-sync/skills/use-skills/scripts/grok-sync --done <hash>` with the printed hash.
- It stays silent, except for one line to the owner when skills changed or were removed.
- If the script or a save fails, it reports the failure in one line and does not record the hash.

## Other Grok bots

- Other Grok bots do not sync. They use the shared library as it is.
- For development work, they edit the box clone `/workspace/skills-sync`, then offer to commit and push to `master` after the user agrees. The push wakes `skills sync`, which updates the library.

## Check this setup

When you use or set up the skills, at most once per session or when something fails, check cheaply whether Grok Bot's skill storage, save tool, triggers, or limits have changed, or whether a cheaper update method exists. If so, update this file in `/workspace/skills-sync` through the development cycle and offer to commit and push.

TODO: see the TODO section of the repository `AGENTS.md` for per-agent activation overrides, which are not implemented.
