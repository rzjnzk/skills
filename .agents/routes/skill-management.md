# Skill management routes

| skill_name | metadata.id | relative_path | purpose | trigger_condition | activation |
|---|---|---|---|---|---|
| `use-skills` | `3a4d047b-3d1f-4925-8514-caccedd2ec17` | `skills/use-skills/SKILL.md` | Load and consult the repository `AGENTS.md` routing index on demand | Explicitly invoked to load or re-consult the repository skills index | `manual` |
| `modular-skills` | `f4b44096-8e23-4c84-bd33-969c7d8a31be` | `skills/modular-skills/SKILL.md` | Pure architectural specification for modular, UUID-identified, composable skills | Explicitly requested as a reference or referenced by another active skill | `manual` |
| `create-skill` | `c359993d-8cb1-4c5b-af29-8d18c682ce5f` | `skills/create-skill/SKILL.md` | Create new skills on demand or extract workflows, schedules, and instructions into skills | User asks to create a new skill or turn a workflow, schedule, script, or instruction set into a skill | `auto` |
| `maintain-skills` | `f1379aaa-a89a-4a9c-9d53-c62b39244695` | `skills/maintain-skills/SKILL.md` | Audit, modularise, deduplicate, sync operational URLs, and maintain skill frontmatter and routing | User asks to audit, modularise, deduplicate, normalise, or maintain a skills repository or collection | `auto` |
| `rename-skill` | `98bc9d6e-1d4b-44cf-9fc4-2b6a8faf25dd` | `skills/rename-skill/SKILL.md` | Safely rename a skill while preserving `metadata.id` and updating every exact reference | User asks to rename a skill and update references across a skills repository | `auto` |
| `delete-skill` | `63bac592-cf14-48b2-af92-8b03d29f08f8` | `skills/delete-skill/SKILL.md` | Audit dependencies, present exact removal plans and repercussions upfront, and safely delete skills | User asks to delete or remove one or more skills from a skills repository | `auto` |
