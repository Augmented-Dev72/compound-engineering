---
name: commit
description: Commit with emoji + conventional commit format, quality checks, and staging guidance
user_invocable: true
---

Create a high-quality git commit with quality gates, safe staging, and emoji + conventional commit formatting.

## Current State
- Branch: !`git branch --show-current`
- Status: !`git status --short | head -20`

## Config
This skill reads from `.compound.json`:
- `project.lintCommand` — lint command to run before committing
- `project.testCommand` — test command to run before committing
- `features.verification` — whether to check verification matrix

## Steps

1. **Run quality checks** — If `.compound.json` exists and has `project.lintCommand` set, run it. If it has `project.testCommand` set, run it. If either fails, show the errors and ask the user if they want to fix them before continuing or commit anyway.

2. **Check verification matrix** — If `features.verification` is true and `.verification/matrix.md` exists, check for PENDING or FAIL rows. If any found, warn the user with the list of unresolved ACs. Ask whether to proceed or resolve first.

3. **Analyze changes** — Run `git status` and `git diff` (staged and unstaged). Categorize changed files by type (source, test, config, docs). Never suggest `git add -A` or `git add .` — always suggest specific files by name.

4. **Stage files** — Present the list of changed files and ask which to stage. Default recommendation: all changed files that are part of the current feature. Warn about potentially sensitive files (.env, credentials, secrets).

5. **Draft commit message** — Analyze the staged changes and draft a message in emoji + conventional commit format:

   | Emoji | Prefix | When to Use |
   |-------|--------|-------------|
   | ✨ | `feat:` | New feature or capability |
   | 🐛 | `fix:` | Bug fix |
   | ♻️ | `refactor:` | Code restructuring (no behavior change) |
   | 🧪 | `test:` | Adding or updating tests |
   | 📝 | `docs:` | Documentation changes |
   | 🛠️ | `chore:` | Build, config, tooling, dependencies |
   | 🎨 | `style:` | UI/UX polish, formatting, CSS |
   | ⚡ | `perf:` | Performance improvement |
   | 🗑️ | `remove:` | Removing code or files |

   Format: `<emoji> <type>(<optional-scope>): <description>`

   Keep the message concise (1-2 sentences) focusing on "why" not "what."

6. **User approval** — Show the complete commit message and staged file list. Ask the user to approve or modify.

7. **Create commit** — Execute `git commit` with the approved message. Use a temp file for the message to avoid shell quoting issues:
   ```
   echo "<message>" > /tmp/compound-commit-msg.txt
   git commit -F /tmp/compound-commit-msg.txt
   rm /tmp/compound-commit-msg.txt
   ```

8. **Confirm** — Show the commit hash and summary. If the pre-commit hook (emoji auto-prepend) fired, note that the emoji was handled automatically.
