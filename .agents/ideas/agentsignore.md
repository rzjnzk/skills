# Idea: `agentsignore` Path Access Guard Skill

- **Status:** Draft idea—investigate stronger OS, filesystem, and agent-native solutions before authoring
- **Related skills and ideas:** `ask-first`, `create-skill`

## Important Pre-Authoring Prerequisite

An instruction-only skill relies on the AI agent loading and obeying it; it cannot block a process at the operating-system level or stop an agent that never reads the skill. Before refining and publishing this skill, investigate established ignore skills, per-agent native permission controls, and OS or filesystem controls across Linux, WSL, macOS, and Windows to decide whether this skill should act as a portable layer alongside stronger enforcement mechanisms.

## Proposed Purpose and Syntax

Provide a portable, gitignore-style path-exclusion convention so users can list directories, files, and glob patterns that AI agents must not read, list, search, modify, or execute unless explicitly granted scoped, single-task access.

All path examples below are dummy examples only.

### Proposed Commands

| Command | Aliases | Effect |
|---|---|---|
| `/agentsignore add <paths...>` | `/agentsignore ignore` | Add one or more relative, system-absolute, or glob paths after confirming target ignore file location |
| `/agentsignore remove <paths...>` | `/agentsignore unignore` | Remove matching rules or insert a `!` negation rule for a specific file inside an ignored directory |
| `/agentsignore enable` | | Enable enforcement for the current agent unless a native skill-toggle mechanism exists |
| `/agentsignore disable` | | Disable enforcement for the current agent unless a native skill-toggle mechanism exists |

### File Format and Locations

- **Gitignore-compatible syntax:** One pattern per line, applied top to bottom, `#` comments, `!` negation rules, `*`, `?`, `**`, `[...]`, trailing `/` for directories, and leading `/` anchored to the directory holding the ignore file.
- **System-absolute path prefix:** Use a distinct prefix—draft proposal `//`, for example `//srv/private` on Unix or `//D:/private` on Windows—so system-absolute paths do not collide with gitignore's project-root leading `/`.
- **Target locations prompted when adding:**
    1. Current working directory—default—stored as `.agentsignore`.
    2. Project root—detected via Git first, then package/project markers—stored as `.agentsignore`, showing both absolute and relative paths.
    3. A user-specified directory, stored as `.agentsignore`.
    4. Whole system—draft proposal `~/.agentsignore-env`, or optionally an XDG path matching Git's `~/.config/git/ignore` convention—applying regardless of working directory, whereas `~/.agentsignore` applies only inside the home directory and below.
- **Self-discovering header comments:** Every generated ignore file begins with comments naming the skill and its raw fallback URL so an agent encountering the file without the skill asks whether to install it as default, read it remotely, or ignore it.

### Scoped Access Override

- When an agent needs an ignored path, it must state the exact paths and exact action and wait.
- Only an all-capitals `YES` or `ALLOW` at the very start of the user's reply grants access; lowercase `'yes'` or `'allow'` denies access.
- Access applies solely to the explicitly named paths for that single task, and the agent must announce when the task finishes and access is revoked again.

## Open Design Questions

1. Confirm final skill name—candidates: `agentsignore`, `agentignore`, `aiignore`, `agent-access-guard`, or `pathguard`.
2. Confirm whether `~/.agentsignore-env` or an XDG path such as `~/.config/agentsignore/ignore` is preferred for the global file.
3. Confirm whether Windows drive-letter paths require the `//` prefix or are accepted bare.
4. Define exact precedence order across whole-system and nested directory ignore files, efficient caching or helper-script retrieval to minimise token overhead, and whether ignore files should be committed or kept untracked.
5. Determine how best to pair this portable skill with native OS sandboxes, filesystem ACLs, and per-agent ignore/permission files across CLI and GUI agents on Windows, Linux, and WSL.
