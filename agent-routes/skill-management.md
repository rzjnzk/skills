# Skill management routes

| skill_name | metadata.id | relative_path | purpose | trigger_condition | activation |
|---|---|---|---|---|---|
| `use-skills` | `6bd67f8b-4ab5-45e7-994c-0cd0e4c49f6d` | `skills/use-skills/SKILL.md` | Load and consult the repository `AGENTS.md` routing index on demand | Explicitly invoked to load or re-consult the repository skills index | `manual` |
| `modular-skills` | `59bf2e14-34ba-4f5d-aacb-660817958eb1` | `skills/modular-skills/SKILL.md` | Pure architectural specification for modular, UUID-identified, composable skills | Explicitly requested as a reference or referenced by another active skill | `manual` |
| `create-skill` | `8f649d5a-340a-40c9-b7dd-c7534b224ad0` | `skills/create-skill/SKILL.md` | Create new skills on demand or extract workflows, schedules, and instructions into skills | User asks to create a new skill or turn a workflow, schedule, script, or instruction set into a skill | `auto` |
| `maintain-skills` | `8ddbf255-900c-4399-8852-4d9609f31da9` | `skills/maintain-skills/SKILL.md` | Audit, modularise, deduplicate, sync operational URLs, and maintain skill frontmatter and routing | User asks to audit, modularise, deduplicate, normalise, or maintain a skills repository or collection | `auto` |
| `rename-skill` | `9ab84b94-a093-4b2d-a49c-9d31d67fd899` | `skills/rename-skill/SKILL.md` | Safely rename a skill while preserving `metadata.id` and updating every exact reference | User asks to rename a skill and update references across a skills repository | `auto` |
| `delete-skill` | `86050d30-554c-42d3-90ed-108b9e57b941` | `skills/delete-skill/SKILL.md` | Audit dependencies, present exact removal plans and repercussions upfront, and safely delete skills | User asks to delete or remove one or more skills from a skills repository | `auto` |
