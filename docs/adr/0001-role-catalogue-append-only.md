# Base Roles can't be removed from the Role catalogue

Each repo has one **Role catalogue** (declared in `docs/agents/roles.md`, default preset if absent). It starts from a **Preset** chosen once at setup and never switched. The Preset's **Base Roles** can't be removed and their short names never change. Teams can add Roles, rename a Base Role's display name and extend its description, but not change what it means. We chose this because the skill's own logic (which Roles take which ticket types, who claims what) will refer to Base Roles by name, and removing one would break maps that rely on it. A team that has nobody for a Base Role doesn't need to remove it: a Role can be filled by zero people, so the Role stays in the catalogue with nobody filling it in the **Roster**.

## Considered Options

- **Fully editable catalogue** (remove anything, with a migration step for open tickets): more flexible, but every skill rule that names a Role becomes conditional. This removal-with-migration path is kept only for Roles the team added.
- **Fixed catalogue**: simplest, but it doesn't fit Kanban, Shape Up or SAFe teams, whose Roles differ from Scrum's.
