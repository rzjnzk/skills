# Idea: Clear and Concise Explanations Skill

- **Status:** Planned new skill
- **Related skills and ideas:** `ask-first`, `writing-style`, [`ask-first-gui-vs-chat-questions.md`](ask-first-gui-vs-chat-questions.md)

## Purpose

Create a reusable Agent Skill—calibrated especially for chat models that struggle to balance brevity with precision—that prevents two recurring chat-response failure modes:

1. **Ambiguous, underspecified proposals:** Proposing an idea, architecture, workflow, or choice using vague shorthand that leaves the user uncertain about what is actually being proposed, how it works, or what trade-offs apply.
2. **Wall-of-text over-correction:** Swinging to the opposite extreme when asked to clarify and dumping sprawling paragraphs of redundant prose instead of a tight, self-contained explanation.

## Core Behaviours

- **Self-contained clarity on first pass:** Whenever proposing a design, workflow, option, or architectural change, state the concrete mechanism, what changes in practice, and the main trade-off in one to three crisp sentences so the user can decide immediately without follow-up clarification rounds.
- **Plain-English grounding for unfamiliar terms:** Whenever introducing a tool, framework, standard, file format, or technical shorthand for the first time, include one brief plain-English clause explaining what it is and what role it plays—never unexplained jargon, and never a lecture.
- **No lazy backward cross-references:** Never force the user to scroll upwards to decode pointers such as 'the two filenames above', 'as mentioned earlier', or 'item 3 above'. Organise responses so every decision and its concrete details live together, or restate exact filenames, paths, and option names inline where action is requested.
- **Structured, scannable layout:** Use clear headings, bold lead-ins, short bullet points, inline backticks for paths and identifiers, and priority ordering with the highest-impact items first. Cut conversational filler, throat-clearing, and repetition.
- **One actionable point per bullet:** Never pack multiple decisions, questions, or distinct items into one bullet point so the user can reply concisely by number without quoting sub-parts.
- **No redundant state recaps:** Report only requested answers and new actions taken unless the user explicitly asks for a recap of prior state.
- **Disciplined length control:** Measure conciseness by information density per sentence rather than by stripping out essential operational details.

## Open Design Questions

1. Choose the final skill name and route category—likely `.agents/routes/workflow-and-interaction.md`.
2. Decide whether `activation` should default to `auto` for chat replies or remain opt-in, ensuring the skill body stays compact to minimise token overhead.
3. Keep its scope distinct from `writing-style`, which applies only to English prose written into files and artefacts rather than chat replies.
