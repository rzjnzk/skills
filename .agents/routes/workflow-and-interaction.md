# Workflow and interaction routes

| skill_name | metadata.id | relative_path | purpose | trigger_condition | activation |
|---|---|---|---|---|---|
| `ask-first` | `cfd522a2-d8e8-4d52-a5f4-e9028ca13462` | `skills/ask-first/SKILL.md` | Upfront planning and question batching for hands-free autonomous runs with deferred stop-points | Starting a multi-step or autonomous task where unresolved choices, trade-offs, or scope ambiguities exist | `auto` |
| `caveman` | `none` | `skills/caveman/SKILL.md` | Terse chat replies that preserve every technical fact until switched off | User writes `/caveman`, `'caveman mode'`, `'talk like caveman'`, `'be brief'`, or `'less tokens'` | `auto` |
| `ultracave` | `none` | `skills/ultracave/SKILL.md` | Maximum-compression variant of `caveman` | Only when the user explicitly invokes `/ultracave` or `/caveman ultra` | `manual` |
| `megacave` | `none` | `skills/megacave/SKILL.md` | Classical Chinese variant of `caveman` preserving technical terms verbatim | Only when the user explicitly invokes `/megacave` or `/caveman wenyan` | `manual` |
