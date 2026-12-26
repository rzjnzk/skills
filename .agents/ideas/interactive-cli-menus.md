# Idea: `interactive-cli-menus` Portable CLI Menu UX Skill

- **Status:** Planned new skill
- **Related skills and ideas:** `sh-style`, `general-approach`

## Purpose

Capture a consistent, portable interaction standard for interactive terminal menus, REPL prompts, and multi-step command-line workflows across POSIX `sh`, Rust, Go, Python, and other languages.

## Proposed Conventions

1. **Consistent escape and navigation numbering:**
    - Reserve `0. Exit.` at the top of menus for immediate, clean exit—saving resumable state where applicable.
    - Place `1. Back.` directly after `0. Exit.` on every submenu that has a parent screen or previous step.
2. **Sticky Back-as-default navigation:**
    - Whenever the user arrives at a menu by selecting `Back`, make `Back` the temporary default on pressing Enter so repeated Enter presses walk cleanly back through an entire menu chain.
    - As soon as the user picks any forward action, restore each menu's original default option.
3. **Predictable input matching:**
    - Empty input—pressing Enter—executes the clearly marked `[default]` option when safe.
    - Numeric-only input matches option indices strictly; invalid integers report an error rather than fuzzy-matching labels.
    - Non-numeric input matches option labels using case-insensitive ordered fuzzy subsequence matching—selecting automatically only when the match is unique, and listing candidates when ambiguous.
4. **Optional `!` shell escape:** In interactive developer REPLs, allow `!<command>` to run a shell command inside the working context and return straight to the current menu without losing session state.
5. **Graceful non-TTY degradation:** Never hang waiting for interactive prompts when standard input or standard output is not a terminal; support direct subcommands, flags, and clear exit codes for scripted use.

## Open Design Questions

1. Confirm whether this belongs under `.agents/routes/authoring-and-style.md` or `.agents/routes/workflow-and-interaction.md`, and whether `activation` should be `ask` or `manual`.
