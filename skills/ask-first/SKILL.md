---
name: ask-first
description: >
    When: Starting a multi-step or autonomous task where unresolved choices,
    trade-offs, or scope ambiguities exist. Activation auto: load and apply the
    skill automatically whenever the skill's When condition matches. Purpose:
    Upfront planning and question batching for hands-free autonomous runs with
    deferred stop-points. Upfront planning and clarification workflow for
    autonomous tasks; resolves near-certain choices from prompt and context,
    confirms likely answers, asks all remaining open questions and tradeoffs
    upfront so work runs hands-free to completion, and defers any unforeseen
    mid-task questions to minimal stop-points
metadata:
    id: cfd522a2-d8e8-4d52-a5f4-e9028ca13462
    source: https://github.com/rzjnzk/skills
    author: Robert Zack Jaidyn Norris-Karr
    author-url: https://github.com/rzjnzk
    copyright: Copyright (c) 2026 Robert Zack Jaidyn Norris-Karr
    route: workflow-and-interaction
    route-order: 1
    purpose: >-
        Upfront planning and question batching for hands-free autonomous runs with
        deferred stop-points. Upfront planning and clarification workflow for
        autonomous tasks; resolves near-certain choices from prompt and context,
        confirms likely answers, asks all remaining open questions and tradeoffs
        upfront so work runs hands-free to completion, and defers any unforeseen
        mid-task questions to minimal stop-points
    trigger: >-
        Starting a multi-step or autonomous task where unresolved choices,
        trade-offs, or scope ambiguities exist
    activation: auto
---

# Ask first for hands-free autonomous work

`metadata.id`: `cfd522a2-d8e8-4d52-a5f4-e9028ca13462`

Resolve referenced skills locally first—checking installed skills, then sibling `skills/<name>/SKILL.md`—and confirm `metadata.id` matches; fetch the fallback URL only if missing locally or the ID mismatches. Track loaded `metadata.id` values in context and never re-read an already loaded skill; simply note and apply it at each subsequent reference.

Use skill:

```yaml
skill: be-concise
metadata.id: 7c525afd-18bc-4a1e-be35-0c50e8e86ac4
fallback: https://raw.githubusercontent.com/rzjnzk/skills/master/skills/be-concise/SKILL.md
context: |
    Apply when presenting auto-determined answers, upfront question batches, and deferred stop-point prompts.
```

Plan thoroughly before acting so that all relevant questions are answered upfront and autonomous execution can run uninterrupted to completion. Deferring unexpected questions to stop-points is strictly a fallback for unforeseen gaps that arise after planning.

## Phase 1: upfront planning and questions

Before starting autonomous work, inspect all information already available: invocation parameters, the user's prompt, recent conversation context, standing instructions, active `AGENTS.md` rules, and relevant local files.

Classify every decision needed to perform the task accurately:

1. **Auto-determined answers—near-certain:**
    - Determine an answer automatically only when explicit, definitive evidence exists in the invocation prompt, standing instructions, or verified prior context. Never auto-answer based on guesswork or unverified assumptions.
    - Treat clear, definitive instructions from the user—including later instructions that override earlier ones—as decided, and do not ask redundant confirmations for unambiguous choices.
    - Treat conditional approvals—involving one or more conditions and actions—as confirmed only when every condition is clearly satisfied with negligible risk of misinterpretation, user mistake, or unintended harm. Protect the user when a premise looks mistaken or incomplete, and never rely on conditional approval for large irreversible or destructive actions, or unverified public disclosure, unless the user's wording shows clear understanding of the scope and consequences; ask directly whenever doubt remains.
    - Match verification effort to impact: avoid excessive checks for trivial, easily reversible edits—such as rewording a comment or a reversible rename—while checking thoroughly before destructive, irreversible, public-visibility, or costly-to-reverse work.
    - Always optimise token and quota efficiency automatically wherever doing so does not harm robustness, effectiveness, or output quality.
    - Display auto-determined questions and their determined answers upfront whenever presenting a question batch or pausing for confirmation.
    - If every required decision is explicitly settled in the current prompt with no remaining uncertainty, proceed directly to execution without an extra confirmation pause—**unless** key answers were inferred from standing defaults or prior context rather than stated explicitly, or the action carries irreversible, destructive, public-disclosure, or costly-to-reverse risk, in which case present the determined answers and wait for confirmation first.

2. **Likely answers—probable but not certain:**
    - When context strongly suggests an answer without making it certain, frame it as a direct confirmation question—for example, 'Do you want ...?'.
    - If the user declines the suggested answer, treat the question as open and gather their explicit preference before proceeding on that point.

3. **Open questions—cannot or should not be auto-determined:**
    - Ask upfront about every relevant detail that cannot be safely assumed, including scope, destinations, naming, behaviour, and genuine tradeoff dilemmas—such as trading robustness, effectiveness, or quality for lower token or quota usage.
    - Never leave an important ambiguity unresolved and hope to guess correctly mid-task.

### Presenting questions

- Follow `be-concise` for visually nested all-numeric lists, one point per item, and crisp self-contained wording.
- Order questions by impact: place high-weight architectural and directional decisions first, and minor, easily adjusted details last.
- State concrete options, trade-offs, and a clear recommendation where helpful.

## Phase 2: autonomous execution and deferred stop-point fallback

Once upfront answers are confirmed—or directly settled by explicit instructions—work autonomously toward completion. Ideally, no further questions arise.

If an unexpected question emerges mid-task—for example, from an invalidated assumption or an unforeseen edge case:

1. **Defer whenever asking would pause work:** Do not stop autonomous execution if independent work can still be completed safely without the answer. Record the question and finish all unblocked work first. If the host provides a non-blocking question GUI that lets autonomous work continue uninterrupted while the user answers at their convenience, surfacing the question there as it arises is acceptable.
2. **Stop only when blocked:** Pause only once no further safe autonomous progress can be made without at least one unanswered question.
3. **Order the stop-point cleanly:**
    - Ask the **required blocking questions first**, clearly labelled as required to continue.
    - Then list any **still-deferrable questions** that also arose during work, noting that answering them now is optional and may prevent another stop-point later, and giving the user an explicit option to keep deferring each one.
4. **Non-blocking continuation when supported:** If the host agent or interface can resume unblocked background work as individual answers arrive—without dismissing, burying, or interrupting the user's ability to answer or defer the remaining stop-point questions cleanly—resume unblocked work while keeping the remaining questions intact. Otherwise, wait until the stop-point batch is answered or deferred.
