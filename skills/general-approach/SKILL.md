---
name: general-approach
description: >
    When: Designing, planning, architecting, or writing software or tools,
    starting a new project, or choosing how to structure code. Activation auto:
    load and apply the skill automatically whenever the skill's When condition
    matches. Purpose: Modular, portable software architecture with a core
    library, OS connectors, thin CLI, and separate GUIs. Covers a modular,
    portable approach built on a strong foundation with a platform-agnostic
    core, OS connectors, a thin CLI, and separate GUIs
metadata:
    id: 648bc0b5-a882-4d81-9469-c80d127a8e32
    source: https://github.com/rzjnzk/skills
    author: Robert Zack Jaidyn Norris-Karr
    author-url: https://github.com/rzjnzk
    copyright: Copyright (c) 2026 Robert Zack Jaidyn Norris-Karr
    route: authoring-and-style
    route-order: 3
    purpose: >-
        Modular, portable software architecture with a core library, OS connectors,
        thin CLI, and separate GUIs. Covers a modular, portable approach built on a
        strong foundation with a platform-agnostic core, OS connectors, a thin CLI,
        and separate GUIs
    trigger: >-
        Designing, planning, architecting, or writing software or tools, starting a
        new project, or choosing how to structure code
    activation: auto
---

# General approach to software

`metadata.id`: `648bc0b5-a882-4d81-9469-c80d127a8e32`

Resolve referenced skills locally first—checking installed skills, then sibling `skills/<name>/SKILL.md`—and confirm `metadata.id` matches; fetch the fallback URL only if missing locally or the ID mismatches. Track loaded `metadata.id` values in context and never re-read an already loaded skill; simply note and apply it at each subsequent reference.

Write software once, keep it modular and portable, and build it on a foundation that later work can extend without large rewrites. Apply the guidance below to any software or tool you design, plan, architect, or write, and to any choice of project structure.

## Platforms

- Treat Windows as the primary platform, and Linux and macOS as secondary platforms.
- Make the Windows build and behaviour correct first, then confirm that Linux and macOS work.

## Principles

- Write one thing once. Make it highly performant and resource efficient, and keep as much of the code cross-platform as possible.
- Separate concerns strictly, and keep every part modular.
- Prefer small, self-contained, low-profile executables that do one thing and do it well, in the spirit of POSIX and Unix tools, and that stay out of the user's way.
- Architect for change. The code may later be merged into another program, turned into something else, shipped as a dependency of other applications, given a different installation or integration method, or ported to new platforms. Each of these should require only a minimal rewrite.
- Make the first version the simplest functional and safe version, while placing it on a strong, flexible foundation so that later milestones build on it without large refactors.

## Structure

- Put all platform-agnostic logic in a core library. The core holds the behaviour, the data model, and the public API, and makes no operating-system calls of its own.
- Reach each operating system through a connector module for that platform. Define the boundary as an interface or adapter that the core depends on, and let each connector implement it, so that a new platform means a new connector rather than a change to the core.
- Keep every GUI in its own module, separate from the core and the connectors. Offer a native-integration GUI for each platform, and an optional platform-agnostic GUI for those who prefer it. A GUI talks to the core only through the core's public API.
- Give the core a thin command-line interface, so that the same library serves the command line, each GUI, another program, or a dependent application.
- Keep dependencies minimal, so that the result stays small, self-contained, and easy to embed or reuse.
- Keep installation, packaging, and integration code outside the core, so that changing how the software is installed or integrated does not touch its logic.
- Prefer the term `utils` over `helpers` when naming shared utility modules, directories, and concepts.
- For shared utilities—`utils`—specifically, avoid monolithic, multi-purpose catch-all utility files. Give each utility its own focused file with a self-explanatory filename that states what it does, grouping utility functions into one file only when they are tightly coupled around a single responsibility.

## Milestones

- Before writing code, sketch a short milestone plan that names the modules and the boundaries between them.
- Make v1 the minimal safe slice: the core, the connectors it needs, and one thin front end, doing the essential job correctly and safely.
- Put the full modular structure in place in v1, even when some modules are still small, so that later milestones add features, GUIs, or platforms without restructuring.

## Related skills

When the project includes a shell script, apply:

Use skill:

```yaml
skill: sh-style
metadata.id: 36658fff-7e55-423b-b3c7-f864d1d42402
fallback: https://raw.githubusercontent.com/rzjnzk/skills/master/skills/sh-style/SKILL.md
```

For documentation, comments, and other English prose written to files, apply:

Use skill:

```yaml
skill: writing-style
metadata.id: d0f2f2ee-bfb6-46b7-8d0e-91703067dbff
fallback: https://raw.githubusercontent.com/rzjnzk/skills/master/skills/writing-style/SKILL.md
```

When writing a commit, apply:

Use skill:

```yaml
skill: umbrella-commit
metadata.id: d6e70695-d3d1-40cd-a701-ce3826d0e0d6
fallback: https://raw.githubusercontent.com/rzjnzk/skills/master/skills/umbrella-commit/SKILL.md
```
