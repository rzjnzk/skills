# skills

Agent skills for AI coding assistants, autonomous bots, and chat agents, built to the open [Agent Skills specification](https://agentskills.io/specification). Each skill is a directory under `skills/` containing a `SKILL.md` plus optional `scripts/`, `references/`, and `assets/`.

This `README.md` is a human-readable overview and installation guide. AI agents should consult `AGENTS.md` and `.agents/routes/` instead.

## After cloning

**After cloning, run `sh script/setup` first, before any edit.** It sets `git config core.hooksPath .githooks`, which enables the tracked pre-commit hook in `.githooks/pre-commit`. Running it more than once is safe. Git cannot run anything automatically on clone, so this step is manual; `sh script/sync-descriptions` also sets `core.hooksPath` when it is unset.

Each skill's `SKILL.md` frontmatter is the single source of truth for its routing. The `metadata` fields `route`, `route-order`, `purpose`, `trigger`, and `activation` generate the frontmatter `description` and the tables under `.agents/routes/`. Edit those fields, never the generated `description` or route tables, and run `sh script/sync-descriptions` to regenerate them; the pre-commit hook does this automatically. Use `sh script/sync-descriptions --check` to verify without writing. The workflow `.github/workflows/sync-descriptions.yml` runs the same check on every push and pull request and never commits.

## Specification compliance

Original skills in this repository must carry the mandatory frontmatter fields `name`, `description`, and `metadata`, in that order, and `metadata` must carry `id`, `source`, `author`, `author-url`, `copyright`, `route`, `route-order`, `purpose`, `trigger`, and `activation`, in that order. The optional fields `license`, `compatibility`, and `allowed-tools` are also recognised. Additional fields are allowed anywhere after the mandatory fields; for example, every `manual` skill carries `disable-model-invocation: true`, which Claude Code understands and other clients ignore. The repository checks only that the mandatory fields are present and in order, and never rejects a skill for carrying further fields. Third-party skills are upstream copies that may retain client-specific frontmatter fields such as `disable-model-invocation`; this repository adds a `metadata` mapping of routing fields to them.

## Quick start and installation

Options are ordered from fastest and most widely used to specialised and local setups.

### 1. Use immediately in any AI chat

Paste this into any chat or agent with web access to start using the repository immediately without installing anything:

```text
Read https://github.com/rzjnzk/skills and follow AGENTS.md for this session.
```

If your chat surface cannot browse GitHub repository pages directly, paste the raw `AGENTS.md` link instead:

```text
Read https://raw.githubusercontent.com/rzjnzk/skills/master/AGENTS.md and follow its instructions for this session.
```

### 2. All agents CLI with `npx skills`

Works across Claude Code, GitHub Copilot, Cursor, Codex, Antigravity, Gemini CLI, OpenCode, Grok, and more:

```sh
# Install every skill globally for all detected agents without prompts
npx skills add rzjnzk/skills --all -g

# List available skills
npx skills add rzjnzk/skills --list

# Install a single skill globally
npx skills add rzjnzk/skills --skill create-skill -g
```

### 3. GitHub CLI with `gh skill`

Requires GitHub CLI v2.90 or later:

```sh
# Install every skill at user scope
gh skill install rzjnzk/skills --all --scope user

# Install a single skill for a specific agent
gh skill install rzjnzk/skills create-skill --agent claude-code --scope user

# Update all installed skills later
gh skill update --all
```

### 4. Frontier coding agents and chat platforms

- **Claude Code:** Run `npx skills add rzjnzk/skills --all -g` or `gh skill install rzjnzk/skills --all --agent claude-code --scope user`, or copy folders from `skills/` into `~/.claude/skills/`.
- **GitHub Copilot and VS Code:** Run `gh skill install rzjnzk/skills --all --agent github-copilot --scope user` or `npx skills add rzjnzk/skills --all -g`, or place skill folders in `.agents/skills/` inside a project.
- **Cursor:** Run `npx skills add rzjnzk/skills --all -g` or `gh skill install rzjnzk/skills --all --agent cursor --scope user`, or copy folders into `~/.cursor/skills/` or project `.agents/skills/`.
- **OpenAI Codex:** Run `npx skills add rzjnzk/skills --all -g` or `gh skill install rzjnzk/skills --all --agent codex --scope user`, or copy folders into `~/.agents/skills/` or project `.agents/skills/`.
- **Google Antigravity:** For automatic updates across all local projects, clone this repository and register its `skills` directory in `~/.gemini/config/skills.json`—or install snapshots into `~/.gemini/config/skills/` via `gh skill install rzjnzk/skills --all --agent antigravity --scope user`. For Remote Agents, attach this repository to a project; `.agents/skills.json` registers `skills/` natively so every new remote session loads the latest skills automatically.
- **Claude.ai web and Claude API:** Zip any individual skill folder under `skills/` and upload it via Customise, Skills, Create skill, Upload a skill. Because original skills use the standard frontmatter fields, apart from `disable-model-invocation: true` on `manual` skills, they upload without schema errors; referenced modular skills resolve via remote fallback URLs when outbound network access is enabled.
- **Grok, Grok API, and Grok Bot:** Paste the raw `AGENTS.md` link from section 1, run `gh skill install rzjnzk/skills --all --agent grok --scope user`, or copy skill folders into `.agents/skills/`.

### 5. Local models and open-source harnesses

For OpenCode, Cline, Roo Code, Continue, Goose, Ollama-backed agents, or custom local setups, install with `npx skills add rzjnzk/skills --all -g` or `gh skill install rzjnzk/skills --all --agent <agent> --scope user`, or clone the repository directly and point your harness to `AGENTS.md` and `skills/`:

```sh
git clone https://github.com/rzjnzk/skills.git
```

For managed installations that copy individual skill folders without cloning root `AGENTS.md`, invoke the `use-skills` skill whenever you want the agent to install or update the skills, follow the development cycle, or load and consult the repository routing index.

## Skills

| Skill | Source | Description |
|---|---|---|
| `writing-style` | Original | Formal Australian English prose rules for files and artefacts |
| `sh-style` | Original | Portable POSIX `sh` scripting style with 4-space layout and `sed`-based text handling |
| `general-approach` | Original | Modular, portable software architecture with a core library, OS connectors, thin CLI, and separate GUIs |
| `umbrella-commit` | Original | Imperative repository-history commit writer with a 50-character umbrella subject and 74-character paragraphs |
| `ask-first` | Original | Upfront planning and question batching for hands-free autonomous runs with deferred stop-points |
| `be-concise` | Original | Keep chat replies self-contained, plain-English, numerically nested, and high-density |
| `modular-skills` | Original | Pure architectural specification for modular, UUID-identified, composable skills |
| `create-skill` | Original | Create new skills on demand or extract workflows, schedules, and instructions into skills |
| `maintain-skills` | Original | Audit, modularise, deduplicate, sync operational URLs, and maintain skill frontmatter and routing |
| `rename-skill` | Original | Safely rename a skill while preserving `metadata.id` and updating every exact reference |
| `delete-skill` | Original | Audit dependencies, present exact removal plans and repercussions upfront, and safely delete skills |
| `use-skills` | Original | Install the skills, keep them up to date for each agent, apply them by activation, and guide skill development; routes to per-agent files under `references/` and consults the `AGENTS.md` routing index on demand |
| `xai-usage-check` | Original | Probe xAI API spend, balances, and Grok usage sources in one report |
| `minimise-image-generation-degradation` | Original | Track image generation indices, pass counts, and canonical source lineage to avoid multi-pass degradation |
| `caveman` | [JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman) | Terse chat replies that preserve every technical fact |
| `ultracave` | [JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman) | Maximum-compression variant of `caveman` |
| `megacave` | [JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman) | Classical Chinese variant of `caveman` |

## Using this repository as a template

Click **Use this template** on GitHub to create your own skills repository from this layout. On the initial template commit, `.github/workflows/init-template.yml` runs once automatically to rewrite operational repository links—installation commands in `README.md`, repository links in `AGENTS.md`, and `fallback:` raw URLs in `skills/`—to your new repository and default branch while preserving upstream attribution metadata on inherited skills. If you instead fork or rename your repository later, trigger the workflow manually under **Actions** or run `maintain-skills`.

## Third-party skills

Third-party skills are modified copies of their upstream folders. Each retains its upstream licence in `LICENSE` and records its source commit and the changes made here in `NOTICE`. On 27 December 2026, this repository added routing fields under `metadata` to `caveman`, `ultracave`, and `megacave`, regenerated their frontmatter `description` from those fields while keeping every detail of the upstream description, and added a manual-only line to the bodies of `ultracave` and `megacave`. The upstream files are licensed under the Apache License, Version 2.0, which permits modified copies provided that the licence is included, modified files carry prominent notices stating that they were changed, and upstream attribution notices are retained. This repository is not affiliated with or endorsed by their authors.
