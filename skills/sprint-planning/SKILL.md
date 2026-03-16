---
name: sprint-planning
description: Two-tier sprint planning — scope the sprint, then deep-dive one story at a time
user_invocable: true
---

Plan a sprint using a two-tier approach: first scope the full sprint, then deep-dive individual stories in separate sessions.

## Current State
- Sprint plans: !`ls docs/plans/sprint-* 2>/dev/null | head -5 || echo "none"`

## Config
This skill reads from `.compound.json`:
- `features.sprintPlanning` — whether to auto-pull from issue tracker
- `project.defaultBranch` — for branch creation guidance

## Usage

- `/sprint-planning` — Tier 1: scope the full sprint
- `/sprint-planning ISSUE-123` — Tier 2: deep-dive a single story

## Tier 1: Sprint Scoping

When invoked without arguments:

1. **Gather stories** —
   - If `features.sprintPlanning` is true and an issue tracker MCP is available (Atlassian, etc.): ask for the sprint name or board, then pull stories automatically
   - Otherwise: ask the user to list the stories (title, estimate, priority) manually

2. **Scope the sprint** — For each story, assess:
   - Dependencies on other stories
   - Risks or unknowns
   - Whether it needs decomposition
   - Suggested order of implementation

3. **Write sprint overview** — Save to `docs/plans/sprint-YYYY-MM-DD.md`:

   ```markdown
   # Sprint Plan: YYYY-MM-DD

   ## Stories
   | # | Story | Points | Priority | Dependencies | Notes |
   |---|-------|--------|----------|-------------|-------|

   ## Recommended Order
   1. ...

   ## Risks
   - ...

   ## Session Plan
   Each story gets its own session: `/sprint-planning ISSUE-123`
   ```

4. **Summary** — Show the sprint plan location and recommend: "Run `/sprint-planning ISSUE-123` in a new session for each story's deep dive."

## Tier 2: Story Deep Dive

When invoked with an issue key (e.g., `/sprint-planning ISSUE-123`):

1. **Fetch story details** —
   - If issue tracker MCP available: fetch title, description, acceptance criteria, comments (not gated by `features.sprintPlanning` — Tier 2 auto-fetches when MCP is present)
   - If no MCP: ask user to paste story details

2. **Interactive deep dive** — Ask clarifying questions one at a time:
   - "Are these acceptance criteria complete, or are there implicit requirements?"
   - "What's the riskiest part of this story?"
   - "Are there existing patterns in the codebase we should follow?"
   - "Any cross-cutting concerns (security, performance, accessibility)?"

   **Important:** Do NOT skip questions even if refinement reports exist. Refinement defaults are suggestions, not decisions.

3. **Write implementation plan** — Invoke `/write-verified-plan` with the gathered context. This produces:
   - Detailed implementation plan with file paths and code
   - Verification matrix with classified ACs

4. **Summary** — Show plan location and remind: "Use `/tdd` to implement each AUTO-TEST AC."
