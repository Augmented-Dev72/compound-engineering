---
name: compound-init
description: Bootstrap compound engineering in any project — interactive wizard that detects your stack, scaffolds CLAUDE.md, agents, docs, and configuration
user_invocable: true
---

Bootstrap compound engineering scaffolding into the current project via an interactive wizard.

## Template Location

Find the augmented-engineering plugin's template files. Search these locations in order:
1. `${CLAUDE_PLUGIN_ROOT}/template/` (plugin-relative, preferred)
2. `~/.claude/plugins/marketplaces/augmented-engineering/template/`
3. Any path matching `*/augmented-engineering/template/CLAUDE.md` found via Glob

Store the resolved template directory path — you'll need it for every file copy below.

## Step 1: Idempotency Check

Read `CLAUDE.md` in the project root (if it exists).

**If it contains "About This Documentation":**
- Check `.compound.json` for a `version` field
- If `version` is present and >= "2.0": warn "This project already has v2.0 scaffolding." Ask to overwrite or exit.
- If `version` is missing or < "2.0": this is a v1.1.0 project. Offer **targeted upgrade** (see Upgrade Flow below).

**If no CLAUDE.md or no marker:** proceed with full wizard.

### Upgrade Flow (v1.1.0 → v2.0)

If v1.1.0 scaffolding detected:

1. Inform: "Found v1.1.0 compound engineering scaffolding. I can upgrade to v2.0 without overwriting your existing customizations."
2. Present what will be added:
   - Add `version`, `features`, `project`, `tdd` sections to `.compound.json`
   - Add `docs/decisions/` directory with `_index.md` and `TEMPLATE.md`
   - Add `.claude/agents/technical-architect.md` agent
   - Add `.verification/` to `.gitignore`
3. Will NOT touch: CLAUDE.md, existing agents, existing docs, existing `.compound.json` postEdit/compoundReview/cleanup sections
4. If user confirms: apply additions, skip to Step 6 (Summary)
5. If user declines: exit

## Step 2: Detect Stack

Run the detection script:
```
bash "${CLAUDE_PLUGIN_ROOT}/lib/detect-stack.sh" "$CLAUDE_PROJECT_DIR"
```

Parse the JSON output to get: languages, frameworks, packageManager, testRunner, linter, formatter, buildTool, defaultBranch, projectFiles.

Present results:
```
I detected:
  Language(s): TypeScript, JavaScript
  Framework:   React
  Package mgr: npm
  Test runner: Jest
  Linter:      ESLint
  Formatter:   Prettier
  Default branch: main

Is this correct? Anything I missed?
```

If multiple languages detected (monorepo), ask which is primary.
If nothing detected, ask the user to describe their stack manually.

## Step 3: Feature Selection

Present the feature checklist:
```
Which features do you want to enable?

  ✓ TDD cycle (/tdd)                          [recommended]
  ✓ Verification framework                     [recommended]
  ✓ PR workflow (/pr)                          [recommended]
  ✓ Architecture Decision Records (/new-adr)   [recommended]
  ○ Sprint planning (/sprint-planning)         [requires issue tracker]

Toggle any you'd like to change, or press Enter to accept defaults.
```

Auto-detect issue tracker availability: check if Atlassian MCP tools are available in the current session. If yes, recommend enabling sprint planning.

## Step 4: Configure Commands

Pre-fill from detection results. Ask for confirmation:
```
Project commands (pre-filled from detection):
  Test command:   npm test
  Lint command:   npx eslint .
  Format command: npx prettier --write
  Default branch: main

Adjust any of these, or press Enter to accept.
```

For each command, the user can override or confirm. Store answers for `.compound.json`.

Also ask:
```
Post-edit auto-formatting rules:
  When you edit a source file, should I auto-run the formatter? [Y/n]
  When you edit a source file, should I auto-run the linter? [Y/n]
  When you edit a source file, should I auto-run the nearest test? [Y/n]
```

## Step 5: Scaffold Files

Create the directory structure:
```
.claude/agents/
.claude/hooks/
.claude/skills/
.claude/sessions/
docs/architecture/
docs/reference/
docs/plans/
docs/strategic/
docs/decisions/          (if adr feature enabled)
.verification/           (if verification feature enabled)
```

Write files by reading from the plugin's `template/` directory and customizing:

### .compound.json
Build from the template `compound.json`, filling in:
- `features` from Step 3
- `project.defaultBranch`, `testCommand`, `lintCommand`, `buildCommand` from Step 4
- `postEdit.rules` from Step 4 auto-formatting answers
- `postEdit.autoTest` config from Step 4
- `tdd.testCommand` from Step 4 test command
- `compoundReview.baseBranch` from detected default branch

### CLAUDE.md
Read `template/CLAUDE.md`. Auto-populate the TODO sections:
- **Project Overview**: Read `package.json` description (or equivalent), `README.md` first paragraph, and infer from detected stack
- **Development Commands**: Fill from detected commands (test, lint, build)
- **Project Structure**: Scan top-level directories and describe each
- **Naming Conventions**: Infer from existing files if possible, otherwise leave TODOs
- **Architecture Quick Reference**: Leave TODO (requires human domain knowledge)

Mark any sections that couldn't be auto-filled with `<!-- TODO: ... -->` comments.

### Other files
Copy directly from template (no customization needed):
- `CLAUDE.local.md.example`
- `docs/INDEX.md`
- `docs/compound-engineering-guide.md`
- `docs/reference/known-gotchas.md`
- `docs/plans/WorkingMemory.md`
- `docs/decisions/_index.md` (if adr enabled)
- `docs/decisions/TEMPLATE.md` (if adr enabled)
- `.verification/matrix-template.md` (if verification enabled)

### Agent templates
Copy from `template/agents/`, customizing the TODO stubs with the detected stack name:
- `debug-detective.md` — replace generic TODO with stack-specific hint
- `code-reviewer.md` — replace generic TODO with stack-specific hint
- `technical-architect.md` — replace generic TODO with stack-specific hint

### .gitignore
Read `template/gitignore-entries`. If project has no `.gitignore`, create one. If it has one, append only lines not already present. Key entries:
```
# Compound Engineering
.verification/
.claude/sessions/
docs/plans/WorkingMemory.md
CLAUDE.local.md
```

## Step 6: Summary

```
Compound engineering scaffolding complete!

  .compound.json                         <- Configuration (start here)
  CLAUDE.md                              <- Project rules (auto-populated)
  CLAUDE.local.md.example                <- Personal preferences template
  .claude/agents/debug-detective.md      <- Debugging agent
  .claude/agents/code-reviewer.md        <- Code review agent
  .claude/agents/technical-architect.md  <- Architecture advisor
  docs/compound-engineering-guide.md     <- System guide
  docs/reference/known-gotchas.md        <- Gotcha tracker
  docs/decisions/_index.md               <- ADR index
  .verification/matrix-template.md       <- Verification template

Remaining TODOs (marked with <!-- TODO --> in CLAUDE.md):
  1. Architecture Quick Reference — describe your architecture patterns
  2. Naming Conventions — document your naming patterns (if not auto-detected)

Copy CLAUDE.local.md.example to CLAUDE.local.md and personalize.
Run /session-summary at the end of each session to start compounding.
```

Then ask: "Want me to commit this scaffolding now?"

If yes:
```bash
git add .compound.json CLAUDE.md CLAUDE.local.md.example .claude/ docs/ .gitignore
git commit -m "🧩 compound(init): bootstrap compound engineering v2.0"
```
