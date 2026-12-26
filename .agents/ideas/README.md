# Skill Ideas and Planned Alterations

Planned new skills and alterations to existing skills in this repository. Storing ideas here keeps root `AGENTS.md` lean while letting agents inspect related plans before implementing, renaming, or retiring any skill.

Whenever an implemented skill or an idea file changes, review this index and update only the affected idea files so none assume outdated skill names, superseded designs, or obsolete implementations.

| File | Kind | Summary | Related skills or ideas |
|---|---|---|---|
| [`ask-first-gui-vs-chat-questions.md`](ask-first-gui-vs-chat-questions.md) | Alteration | Define when `ask-first` should prefer numbered chat prompts versus non-blocking GUI question popups | `ask-first`, `be-concise` |
| [`agentsignore.md`](agentsignore.md) | New skill | Gitignore-style `.agentsignore` path access guards with all-caps `YES`/`ALLOW` overrides—evaluate OS and agent-native controls first | `ask-first`, `create-skill` |
| [`update-skill.md`](update-skill.md) | New skill or mode | Guided workflow for reviewing and updating an existing skill cleanly—deciding standalone skill versus `maintain-skills` mode | `maintain-skills`, `create-skill`, `rename-skill`, `modular-skills` |
| [`comment-style.md`](comment-style.md) | New skill | Modular code-commenting rules—imperative mood, `# BEGIN`/`# END` sections, `TODO:`/`FIXME:` markers—for reuse via `modular-skills` | `writing-style`, `sh-style`, `modular-skills` |
| [`interactive-cli-menus.md`](interactive-cli-menus.md) | New skill | Portable CLI menu UX conventions including `0. Exit.`, `1. Back.`, sticky Back-as-default navigation, strict integer and fuzzy matching, and `!` shell escapes | `sh-style`, `general-approach` |
| [`third-party-attribution.md`](third-party-attribution.md) | New skill | Structured third-party licence records under `licences/<slug>/`, excerpt delimiters, lean `TODO:` checks, and generalised attribution disclaimers | `writing-style` |
| [`command-namespace-check.md`](command-namespace-check.md) | New skill | Exhaustive cross-platform command, executable, builtin, alias, function, and package-manager collision audit with user-narrowable scope | `ask-first`, `be-concise`, `general-approach` |
