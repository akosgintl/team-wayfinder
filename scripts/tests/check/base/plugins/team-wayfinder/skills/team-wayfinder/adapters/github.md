## Team wayfinding operations

- **Get the run's tracker identity**: `gh api user`.
- **Assign a person**: `gh issue edit <ticket> --add-assignee <person>`.
  - Verify: `gh issue view <ticket>`.
- **Read a ticket's `role:` labels**: `gh issue view <ticket> --json labels`.
