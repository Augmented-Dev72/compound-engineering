---
name: new-adr
description: Create an Architecture Decision Record from the current conversation context
user_invocable: true
---

Create a new Architecture Decision Record (ADR) capturing a significant architectural decision from the current session.

## Current State
- Existing ADRs: !`ls docs/decisions/ADR-*.md 2>/dev/null | wc -l | tr -d ' '`
- Latest ADR: !`ls -t docs/decisions/ADR-*.md 2>/dev/null | head -1 || echo "none"`

## Steps

1. **Check prerequisites** — Verify `docs/decisions/` directory exists. If not, create it along with `_index.md` and `TEMPLATE.md`.

2. **Determine next ADR number** — Read `docs/decisions/_index.md` and find the highest existing ADR number. Increment by 1. If no ADRs exist, start at 0001.

3. **Gather context** — Ask the user:
   - "What decision was made?" (or infer from conversation context)
   - "What alternatives were considered?"
   - "Why was this option chosen over alternatives?"
   - If the context is clear from conversation, pre-fill and ask for confirmation rather than asking from scratch.

4. **Draft the ADR** — Using the template structure:

   ```markdown
   # ADR-NNNN: <Title>

   **Date:** YYYY-MM-DD
   **Status:** Accepted

   ## Context
   <Why this decision was needed>

   ## Decision
   <What was decided>

   ## Alternatives Considered
   1. **Alternative** — description. Rejected because...

   ## Consequences
   <What becomes easier or harder>
   ```

5. **User review** — Present the draft. Ask for edits. The user MUST approve before writing.

6. **Write the file** — Save to `docs/decisions/ADR-NNNN-<slug>.md` where `<slug>` is a kebab-case version of the title.

7. **Update the index** — Add a row to `docs/decisions/_index.md`.

8. **Commit** — Offer to commit:
   ```
   git add docs/decisions/ADR-NNNN-<slug>.md docs/decisions/_index.md
   git commit -m "📝 docs(adr): ADR-NNNN <title>"
   ```
