---
name: general-approach
description: Use whenever you design, plan, architect, or write software or tools for rzjnzk, start a new project for him, or choose how to structure code. Covers his general approach to writing software, so that he need not explain it again for each new project.
---

# rzjnzk's general approach to software

rzjnzk wants software written once, kept modular and portable, and built on a foundation that later work can extend without large rewrites. Apply the guidance below to any software or tool you design, plan, architect, or write for him, and to any choice of project structure.

## Platforms

- Windows is his primary platform. Linux and Mac are secondary.
- Make the Windows build and behaviour correct first, then confirm that Linux and Mac work.

## Principles

- Write one thing once. Make it highly performant and resource efficient, and keep as much of the code cross-platform as possible.
- Separate concerns strictly, and keep every part modular.
- Prefer small, self-contained, low-profile executables that do one thing and do it well, in the spirit of POSIX and Unix tools, and that stay out of the user's way.
- Architect for change. The code may later be merged into another program, turned into something else, shipped as a dependency of other applications, given a different install or integration method, or ported to new platforms. Each of these should need only a minimal rewrite.
- Make the first version the simplest functional and safe version, but place it on a strong, flexible foundation, so that later milestones build on it without large refactors.

## Structure

- Put all platform-agnostic logic in a core library. The core holds the behaviour, the data model, and the public API, and makes no operating-system calls of its own.
- Reach each operating system through a connector module for that platform. Define the boundary as an interface or adapter that the core depends on, and let each connector implement it, so that a new platform means a new connector rather than a change to the core.
- Keep every GUI in its own module, separate from the core and the connectors. Offer a native-integration GUI for each platform, and an optional platform-agnostic GUI for those who prefer it. A GUI talks to the core only through the core's public API.
- Give the core a thin command-line interface, so that the same library serves the command line, each GUI, another program, or a dependent application.
- Keep dependencies minimal, so that the result stays small, self-contained, and easy to embed or reuse.
- Keep install, packaging, and integration code outside the core, so that changing how the software is installed or integrated does not touch its logic.

## Milestones

- Before writing code, sketch a short milestone plan that names the modules and the boundaries between them.
- Make v1 the minimal safe slice: the core, the connectors it needs, and one thin front end, doing the essential job correctly and safely.
- Put the full modular structure in place in v1, even when some modules are still small, so that later milestones add features, GUIs, or platforms without restructuring.

## Related skills

- Follow `rzjnzk-posix-sh` when the project includes a shell script.
- Follow `rzjnzk-writing-style` for documentation, comments, and other English prose written to files.
- Follow `umbrella-commit` when writing a commit.
