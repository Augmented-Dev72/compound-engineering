---
name: write-verified-plan
description: Create implementation plans with AC verification matrix — extracts acceptance criteria, classifies verification types, initializes tracking
user_invocable: true
---

Create an implementation plan with acceptance criteria traceability. Each AC maps to a verification type and test, tracked in a verification matrix that hooks enforce.

## Current State
- Branch: !`git branch --show-current`

## Config
This skill reads from `.compound.json`:
- `features.verification` — whether to create the verification matrix
- `project.testCommand` — default test command for AUTO-TEST ACs

## Steps

1. **Gather requirements** — Accept input in one of these forms:
   - A feature description from the user
   - An issue tracker reference (if Atlassian MCP or similar is available, fetch the ticket details including acceptance criteria)
   - If no clear input, ask: "What feature are you planning? What should it do when it's done?"

2. **Extract acceptance criteria** — Parse the requirements into discrete, testable acceptance criteria. If the source has explicit ACs, use them. If not, derive them from the description. Present the list and ask the user to confirm, add, or remove.

3. **Classify each AC** — For each acceptance criterion, assign a verification type:

   | Type | When to Use |
   |------|-------------|
   | `AUTO-TEST` | Behavior that can be verified by an automated test |
   | `MANUAL` | Behavior requiring human verification in a running environment |
   | `CONFIG` | Verified by inspecting configuration or declarative state |

   Present classifications and let user adjust.

4. **Write the implementation plan** — Create a plan that:
   - Lists exact file paths to create or modify
   - Provides code snippets for each change
   - Orders tasks by dependency (what must be built first)
   - References AC numbers in test descriptions (e.g., "Test for AC #1")
   - Includes specific test commands with expected outcomes
   - Follows TDD: test first, then implementation

5. **Create verification matrix** — If `features.verification` is true (or not set, defaulting to true):
   - Create `.verification/` directory if it doesn't exist
   - Write `.verification/matrix.md` with all ACs as PENDING
   - Add `.verification/` to `.gitignore` if not already present

6. **Save the plan** — Write to `docs/plans/<date>-<feature-slug>.md` or the user's preferred location.

7. **Summary** — Show:
   - Plan location
   - Matrix location (if created)
   - AC count by type
   - Remind: "Use `/tdd` to implement each AUTO-TEST AC. The verification commit gate will block commits until all ACs are resolved."
