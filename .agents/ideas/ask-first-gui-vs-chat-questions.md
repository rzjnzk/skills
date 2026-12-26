# Idea: `ask-first` GUI Popups Versus Numbered Chat Questions

- **Status:** Planned alteration to `ask-first`—or optional modular companion skill; `ask-first` already permits non-blocking mid-run GUI questions, while the full initial-batch and blocking-popup policy remains open
- **Related skills and ideas:** `ask-first`, [`clear-and-concise-explanations.md`](clear-and-concise-explanations.md)

## Problem Statement

Many AI interfaces provide interactive GUI question modals with selectable options and a write-in box alongside standard chat prompts. GUI modals can improve ergonomics during live work, yet they can also interrupt flow or obscure context compared with plain numbered questions answered in the chat box.

## Proposed Behaviour

Unless prior context or user instructions specify a different preference:

1. **Initial upfront batch before autonomous work begins:** Prefer numbered questions directly in chat so the user can review all auto-determined answers, likely defaults, and open choices together and reply concisely by number—for example `1: B, 2: use your recommendation`—in a single message.
2. **Unexpected questions arising during autonomous work:**
    - If the agent host offers a non-blocking GUI question widget that lets the agent continue independent work—or prevents questions from being buried while progress messages stream into chat—GUI questions are acceptable mid-run so the user can answer at their convenience without wasting wall-clock time.
    - Never abruptly close or replace an open mid-run GUI question prompt with chat text while the user may be answering it.
    - Where the GUI modal blocks execution anyway and provides no concurrency or visibility advantage over chat, prefer numbered chat questions at minimal stop-points.

## Open Design Questions

1. Decide whether these rules belong directly inside `ask-first` or in a small standalone skill referenced from `ask-first` via `modular-skills`.
2. Verify how common agent hosts—such as Antigravity, Claude Code, Copilot, Cursor, and Codex—expose non-blocking versus blocking question UIs so capability-adaptive branches stay accurate.
