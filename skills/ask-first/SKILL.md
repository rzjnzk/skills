---
name: ask-first
description: >
    Upfront planning and clarification workflow for autonomous tasks. Resolves
    near-certain choices from prompt and context, confirms likely answers, asks
    all remaining open questions and tradeoffs upfront so work runs hands-free
    to completion, and defers any unforeseen mid-task questions to minimal
    stop-points.
metadata:
    id: 112f7dc2-be25-4486-93b4-dce93da339b5
    source: https://github.com/rzjnzk/skills
    author: Robert Zack Jaidyn Norris-Karr
    author-url: https://github.com/rzjnzk
    copyright: Copyright (c) 2026 Robert Zack Jaidyn Norris-Karr
---

# Ask first for hands-free autonomous work

`metadata.id`: `112f7dc2-be25-4486-93b4-dce93da339b5`

Plan thoroughly before acting so that all relevant questions are answered upfront and autonomous execution can run uninterrupted to completion. Deferring unexpected questions to stop-points is strictly a fallback for unforeseen gaps that arise after planning.

## Phase 1: upfront planning and questions

Before starting autonomous work, inspect all information already available: invocation parameters, the user's prompt, recent conversation context, standing instructions, active `AGENTS.md` rules, and relevant local files.

Classify every decision needed to perform the task accurately:

1. **Auto-determined answers—near-certain:**
    - Determine an answer automatically only when explicit, definitive evidence exists in the invocation prompt, standing instructions, or verified prior context. Never auto-answer based on guesswork or unverified assumptions.
    - Always optimise token and quota efficiency automatically wherever doing so does not harm robustness, effectiveness, or output quality.
    - Display every auto-determined question and its determined answer upfront, before asking any remaining questions.
    - If every required question was auto-determined, still present the full list of questions and determined answers and wait for the user's confirmation before starting execution—giving the user a chance to fix any misinterpretation or override a standing default for this run.

2. **Likely answers—probable but not certain:**
    - When context strongly suggests an answer without making it certain, frame it as a direct confirmation question—for example, `'Do you want ...?'`.
    - If the user declines the suggested answer, treat the question as open and gather their explicit preference before proceeding on that point.

3. **Open questions—cannot or should not be auto-determined:**
    - Ask upfront about every relevant detail that cannot be safely assumed, including scope, destinations, naming, behaviour, and genuine tradeoff dilemmas—such as trading robustness, effectiveness, or quality for lower token or quota usage.
    - Never leave an important ambiguity unresolved and hope to guess correctly mid-task.

### Presenting questions

- Number every question clearly so the user can answer concisely by number.
- Order questions by impact: place high-weight architectural and directional decisions first, and minor, easily adjusted details last.
- Keep wording concise and direct; state concrete options, trade-offs, and a clear recommendation where helpful without bloated prose.

## Phase 2: autonomous execution and deferred stop-point fallback

Once upfront answers are confirmed, work autonomously toward completion. Ideally, no further questions arise.

If an unexpected question emerges mid-task—for example, from an invalidated assumption or an unforeseen edge case:

1. **Defer as long as possible:** Do not stop immediately if independent autonomous work can still be completed safely without the answer. Record the question and continue completing all unblocked work.
2. **Stop only when blocked:** Pause only once no further safe autonomous progress can be made without at least one unanswered question.
3. **Order the stop-point cleanly:**
    - Ask the **required blocking questions first**, clearly labelled as required to continue.
    - Then list any **still-deferrable questions** that also arose during work, noting that answering them now is optional and may prevent another stop-point later, and giving the user an explicit option to keep deferring each one.
4. **Non-blocking continuation when supported:** If the host agent or interface can resume unblocked background work as individual answers arrive—without dismissing, burying, or interrupting the user's ability to answer or defer the remaining stop-point questions cleanly—resume unblocked work while keeping the remaining questions intact. Otherwise, wait until the stop-point batch is answered or deferred.
