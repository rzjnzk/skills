# Idea: Exhaustive Command Namespace Collision Check Skill

- **Status:** Planned new skill
- **Related skills and ideas:** `ask-first`, `be-concise`, `general-approach`

## Purpose

Provide an exhaustive, repeatable workflow for auditing whether a proposed CLI command, executable, script, alias, or repository invocation name collides with existing names before adopting it.

## Scope and Platform Defaults

- **Cross-platform by default:** Check Windows, macOS, Linux, and BSD or Unix ecosystems together unless the user narrows the target scope.
- **User-narrowable scope:** Honour invocation parameters or clarify via `ask-first` when the user wants to restrict checks—for example, to Unix-like systems only, Linux only, Windows only, or a specific subset of package managers and shells.

## Namespace Categories to Audit

1. **Shell builtins and reserved keywords:** POSIX `sh`, `dash`, `bash`, `zsh`, `fish`, PowerShell built-ins and cmdlets, and `cmd.exe` internal commands.
2. **Standard OS and core system executables:** POSIX utilities, GNU Coreutils, BSD userland binaries, standard macOS system tools, and Windows system executables.
3. **Operating-system and distribution package managers:**
    - Linux official and community repositories: Debian and Ubuntu `apt`, Arch Linux official repositories `pacman`, Arch User Repository AUR, Fedora, RHEL, and EPEL `dnf` and `yum`, openSUSE `zypper`, Alpine `apk`, NixOS `nixpkgs`, Gentoo `portage`, Void `xbps`, Snap, and Flatpak.
    - macOS package managers: Homebrew and MacPorts.
    - Windows package managers: WinGet, Scoop, and Chocolatey.
4. **Language and developer package registries that install global binaries:** Rust `crates.io` and `cargo`, Node.js `npm`, Python PyPI and `pip` or `pipx`, Go modules, and RubyGems.
5. **Shell aliases, functions, and popular framework defaults:** Common user aliases, Oh My Zsh, Prezto, Bash-it, fish defaults, PowerShell built-in aliases, and common Git or developer aliases.
6. **Local environment checks when shell access exists:** Active `PATH` lookup, shell builtins, active aliases and functions, and locally available package-manager search indexes.
7. **Adjacent and confusable identifiers:** File extensions, sibling binaries with similar abbreviations, well-known directory conventions, and near-duplicate names.

## Classification and Output

Classify every match clearly rather than giving a flat pass or fail:

1. **Hard collisions:** Official OS binaries, shell builtins, popular CLI packages, or active global binaries in major registries.
2. **Soft or niche collisions:** Unpopular, unmaintained, superseded, or community-uploaded packages—such as obscure AUR entries—or optional shell-framework aliases, including popularity, maintenance status, and practical collision risk.
3. **Adjacent or confusable uses:** File extensions, sibling commands, or unrelated paths that do not directly collide on `PATH` yet may cause confusion.

When the user keeps a name that has only minor or adjacent overlaps, offer to draft a concise README disambiguation section recording those related extensions, commands, or packages for future reference.

## Open Design Questions

1. Choose the final `skill_name`—such as `command-namespace-check` or `check-command-name`—and target category route under `.agents/routes/`.
2. Decide whether to bundle a portable POSIX `sh` local-probe script under `scripts/` alongside the remote registry and package-manager lookup procedure.
