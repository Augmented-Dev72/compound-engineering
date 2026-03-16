---
name: pr
description: Create a pull request with auto-detected git host, compound review, and verification check
user_invocable: true
---

Create a pull request with quality gates: compound review, verification matrix check, and structured PR description.

## Current State
- Branch: !`git branch --show-current`
- Remote: !`git remote get-url origin 2>/dev/null || echo "no remote"`

## Config
This skill reads from `.compound.json`:
- `project.defaultBranch` — target branch for the PR
- `features.prWorkflow` — whether to run full flow (review + verification)
- `features.verification` — whether to check verification matrix

## Steps

1. **Detect git host** — Inspect `git remote get-url origin`:
   - Contains `dev.azure.com` or `visualstudio.com` → Azure DevOps (requires `az repos` CLI extension)
   - Contains `github.com` → GitHub (requires `gh` CLI)
   - Contains `gitlab.com` → GitLab (requires `glab` CLI)
   - If remote URL is ambiguous, check for `az repos` CLI → Azure DevOps; `gh` CLI → GitHub. Remote URL wins if both present.
   - If neither detected, ask the user.

2. **Pre-flight checks**:
   - Verify there are commits to push (`git log <defaultBranch>..HEAD`)
   - If no commits, warn and exit
   - Check for uncommitted changes — warn if any exist
   - If `features.verification` is true and `.verification/matrix.md` exists, check for PENDING/FAIL. Warn if found.

3. **Run compound review** (if `features.prWorkflow` is true) — Check if `/compound-review` has been run this session. If not, invoke it. If it has, skip. Present findings summary.

4. **Push branch** — If branch hasn't been pushed to remote, push with `-u` flag.

5. **Create PR** — Use the detected CLI:

   **Azure DevOps:**
   ```
   az repos pr create --source-branch <branch> --target-branch <defaultBranch> --title "<title>" --description "<body>"
   ```

   **GitHub:**
   ```
   gh pr create --title "<title>" --body "<body>"
   ```

   **PR title:** Keep under 70 characters. Format: `<type>(<scope>): <description>`

   **PR body:**
   ```markdown
   ## Summary
   - <1-3 bullet points>

   ## Test Plan
   - [ ] <testing checklist items>

   ## Verification
   <verification matrix summary if present, or "N/A">
   ```

6. **Run session summary** — After PR creation, invoke `/session-summary` to capture session learnings.

7. **Confirm** — Show the PR URL and any follow-up actions needed.
