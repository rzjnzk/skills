# Capability-adaptive authoring

Use this guidance whenever creating a skill that sets up or automates a workflow, schedule, persistent instruction set, or tool integration intended to run across different AI agents, bots, and coding harnesses.

## Agent-agnostic design with capability chains

Write the skill so any compatible agent can achieve the best possible implementation automatically using whatever tools its environment provides:

- Express clear-cut implementation paths as ordered capability chains: `'If capability A is available, do B; otherwise, if capability C is available, do D; otherwise, fall back to E and give the user exact manual steps'`.
- Examples of capability axes to adapt across:
    - **Scheduling:** native agent triggers or cron jobs, then OS schedulers such as Windows Task Scheduler, `cron`, or `systemd` timers, then CI schedules such as GitHub Actions, then manual instructions.
    - **Integrations:** connected OAuth plugins or MCP servers, then local CLIs, then direct HTTP API scripts, then manual export and paste workflows.
    - **File and shell access:** direct automated edits and verification commands when a local workspace and shell exist, versus emitting exact copy-ready files and commands in chat-only surfaces.
    - **Persistence:** repository files, agent memory, or native hooks depending on what the host supports.

## Clear-cut automation versus user decisions

- Automate autonomously whenever one option strictly dominates the others—same or better robustness, safety, and quality at equal or lower token and quota cost.
- Always optimise for minimal token and quota usage automatically whenever doing so does not degrade robustness, effectiveness, or quality.
- Surface a decision upfront through `ask-first` whenever competing implementations carry real trade-offs—for example, cutting token or quota usage at the expense of robustness, coverage, or output quality, or choosing between cloud-hosted versus local execution.

## Portability checks

- Never assume a single vendor product—such as Claude Code, Codex, Grok Bot, Cursor, or Antigravity—unless the skill is explicitly scoped to that product and declares it in `compatibility`.
- Prefer cross-platform commands and file formats, and verify Windows, Linux, and macOS differences wherever shell scripts or paths are bundled.
- Avoid hidden dependencies; state required runtimes, credentials, and network access clearly in `compatibility` and in the skill body.
