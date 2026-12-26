---
name: umbrella-commit
description: >
    When: Asked to write or make a git commit, commit staged changes, or on
    `/commit` or `/umbrella-commit`. Activation auto: load and apply the skill
    automatically whenever the skill's When condition matches. Purpose:
    Imperative repository-history commit writer with a 50-character umbrella
    subject covering every change in the diff and 74-character paragraphs.
    Repo-history commit writer; body uses 74-character imperative-mood
    paragraphs with no bullets or indentation where each paragraph covers
    exactly one change or area of change; stages via `git add -A` from the repo
    root, writes to a temporary file, commits with `git commit -F`, and appends
    the `Is-ai-assisted-commit-message: true` trailer
compatibility: Requires `git` and a shell environment to stage and commit changes.
metadata:
    id: d6e70695-d3d1-40cd-a701-ce3826d0e0d6
    source: https://github.com/rzjnzk/skills
    author: Robert Zack Jaidyn Norris-Karr
    author-url: https://github.com/rzjnzk
    copyright: Copyright (c) 2026 Robert Zack Jaidyn Norris-Karr
    route: authoring-and-style
    route-order: 4
    purpose: >-
        Imperative repository-history commit writer with a 50-character umbrella
        subject covering every change in the diff and 74-character paragraphs.
        Repo-history commit writer; body uses 74-character imperative-mood
        paragraphs with no bullets or indentation where each paragraph covers
        exactly one change or area of change; stages via `git add -A` from the repo
        root, writes to a temporary file, commits with `git commit -F`, and appends
        the `Is-ai-assisted-commit-message: true` trailer
    trigger: >-
        Asked to write or make a git commit, commit staged changes, or on `/commit`
        or `/umbrella-commit`
    activation: auto
---

# Umbrella commit writer

`metadata.id`: `d6e70695-d3d1-40cd-a701-ce3826d0e0d6`
`compatibility`: Requires `git` and a shell environment to stage and commit changes.

Write commit messages that read like repository history, not chat. The whole message—subject and body—is in **imperative mood**. The subject is a single umbrella description that encapsulates absolutely all changes in the diff. The body is composed of blank-line-separated paragraphs where each paragraph covers exactly one individual change or one area of change, so the message gives a concise high-level view of every change in the commit with no blind spots. Stage, write, and commit without using `git commit -m`.

## Workflow

Perform these steps in order:

1. Resolve the repository root with `git rev-parse --show-toplevel` and work from it. All subsequent `git` commands run from the repository root.
2. Run `git status -sb` and `git diff --stat HEAD` to enumerate every changed file. Read the actual diffs of any non-trivial files before writing the message—the message must reflect the diff, not the conversation.
3. Run `git add -A` from the repository root unless the user explicitly requested partial staging.
4. Compose the message according to the rules below. Verify that every changed file or area appears in either the subject umbrella or one of the body paragraphs.
5. Write the message to `/tmp/commitmsg.txt` using a single-quoted heredoc or `printf`-style write. Never use `echo` for a multi-line message with unquoted `!`—shell history expansion will corrupt it.
6. Run `git commit -F /tmp/commitmsg.txt`.
7. Confirm with `git log -1 --stat` and report the resulting subject back to the user.

Never use `git commit -m` for multi-line messages. Never bypass hooks with `--no-verify` unless the user explicitly asks.

## Subject line

- Hard cap **50 characters**.
- An **umbrella** description that encapsulates absolutely all changes in the diff—reading only the subject must leave no relevant change unmentioned.
- **Imperative mood**: `'Add'`, `'Improve'`, `'Wire'`, `'Restructure'`, `'Fix'`. Never `'Added'`, `'Adding'`, or `'Adds'`.
- Capitalised first word, no trailing period, and no Conventional Commits prefix unless the repository already uses one.
- If a tight specific subject will not fit in 50 characters, use generic umbrella language. Example: `'Improve admin edit, client cart, and server logic'`.

## Blank line

A single blank line separates the subject from the body. Always include it when there is a body.

## Body

- Hard cap **74 characters per line**. Wrap at the full 74-character limit—do **not** wrap prematurely.
- **Imperative mood throughout**. Write each paragraph as a directive describing what the commit does to the codebase: `'Add'`, `'Move'`, `'Replace'`, `'Tighten'`, `'Wire'`, `'Drop'`, `'Rename'`.
- **One paragraph per change or area of change**, separated by a single blank line. Each paragraph is a self-contained high-level summary of one logical change. Together the paragraphs cover every changed file or area in the diff with no blind spots.
- **No bullets, no dashes, no asterisks, no numbered lists, and no indentation as a list marker.** Use plain flowing prose only.
- Wrap file paths in backticks, e.g. `` `src/apps/server/src/index.mjs` ``.
- Mention paths inside natural sentences. Never write bracketed list forms such as `[src/x.mjs, src/y.mjs]`.
- Pure repository-history voice. Never mention the chat process or iteration—no `'as discussed'`, `'fix typo from previous attempt'`, `'iterated'`, `'refined'`, `'user requested'`, `'I'`, `'we'`, `'now'`, or `'currently'`.

## Trailers

After the body, append a blank line and the trailer:

```text
Is-ai-assisted-commit-message: true
```

Combine with other trailers—such as `Co-authored-by:` or `Closes #N`—in the same trailer block, separated from the body by a single blank line.

If the diff is a one-file trivial change with no body, still emit the trailer block on its own after a blank line.

## What never goes in

- Bullets, dashes, asterisks, or indentation as list markers.
- Bracketed path lists such as `[file1, file2]`.
- `'This commit'`, `'Now'`, `'Currently'`, or first-person pronouns.
- Conversational refinement language such as `'as requested'` or `'after discussion'`.
- AI tool attribution beyond the required trailer.
- Past-tense or progressive verbs in subject or body.

## Examples

When a diff touches admin Edit modal SCSS, MenuItem decrement logic, a new server route, and the route registry:

Subject:

```text
Improve admin edit, cart UX, and orders routes
```

Body—each paragraph covering one area, wrapped at 74 characters:

```text
Tighten Remove Choice and Remove Group corner morphing on the admin
Edit modal in
`src/apps/client/src/components/pages/Menu/Content/MenuItem/Edit/Edit.module.scss`
so the buttons sit flush in the option group card corners. Split out
a dedicated `.buttonAddChoice` class so Add Choice keeps its 25% width
while Add Group fills its row.

Open the Selection view in manage mode when the cart minus button is
pressed on an item with option groups in
`src/apps/client/src/components/pages/Menu/Content/MenuItem/MenuItem.jsx`.
Skip the confirm-remove modal for pending instances inside the
Selection view via the new `onInstanceRemoveSkipConfirm` prop.

Add a `DELETE /v1/orders/clear-history` endpoint in
`src/apps/server/src/routes/v1/orders/clear-history/index.mjs` and
register it in the manual route table at
`src/apps/server/src/routes/index.mjs` for the Cloudflare Workers
build path.

Is-ai-assisted-commit-message: true
```

When a diff is a single typo fix in one file:

```text
Fix typo in admin edit validation message

Is-ai-assisted-commit-message: true
```

The subject alone covers the whole change, so no body paragraphs are needed. The trailer block still appears after a blank line.

## Boundaries

This skill writes the message and runs the commit. It does not push, force push, amend published commits, or rewrite history. If the user asks for any of those, confirm explicitly before proceeding.

If `git status` shows merge conflicts or a detached HEAD, stop and surface that to the user before staging or committing.
