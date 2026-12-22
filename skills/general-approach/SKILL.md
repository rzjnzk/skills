---
name: general-approach
description: >
    Use whenever designing, planning, architecting, or writing software or
    tools, starting a new project, or choosing how to structure code. Covers
    a modular, portable approach built on a strong foundation with a
    platform-agnostic core, OS connectors, a thin CLI, and separate GUIs.
metadata:
    id: 78f1a973-e8b8-44c8-b386-e662529bfc81
    source: https://github.com/rzjnzk/skills
    author: Robert Zack Jaidyn Norris-Karr
    author-url: https://github.com/rzjnzk
    copyright: Copyright (c) 2026 Robert Zack Jaidyn Norris-Karr
---

# General approach to software

`metadata.id`: `78f1a973-e8b8-44c8-b386-e662529bfc81`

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

## Milestones

- Before writing code, sketch a short milestone plan that names the modules and the boundaries between them.
- Make v1 the minimal safe slice: the core, the connectors it needs, and one thin front end, doing the essential job correctly and safely.
- Put the full modular structure in place in v1, even when some modules are still small, so that later milestones add features, GUIs, or platforms without restructuring.

## Related skills

When the project includes a shell script, apply:

Use skill:

```yaml
skill: sh-style
metadata.id: 3e830eb1-f4cd-4fb5-81cf-8a4675939a5d
fallback: https://raw.githubusercontent.com/rzjnzk/skills/master/skills/sh-style/SKILL.md
```

For documentation, comments, and other English prose written to files, apply:

Use skill:

```yaml
skill: writing-style
metadata.id: 4d353e9b-c94d-4b3b-a839-05d3d368e9fc
fallback: https://raw.githubusercontent.com/rzjnzk/skills/master/skills/writing-style/SKILL.md
```

When writing a commit, apply:

Use skill:

```yaml
skill: umbrella-commit
metadata.id: dd43114f-c2ed-427d-b895-90adc3d81fe1
fallback: https://raw.githubusercontent.com/rzjnzk/skills/master/skills/umbrella-commit/SKILL.md
```
