# augmented-engineering

A Claude Code plugin implementing **[compound engineering](https://every.to/chain-of-thought/compound-engineering-how-every-codes-with-agents)** principles — the practice of making every development session leave your tools, documentation, and automation better than you found them.

> Compound engineering is a methodology developed by [Dan Shipper](https://every.to) and [Kieran Klaassen](https://x.com/kieranklaassen) at [Every](https://every.to). This plugin provides an opinionated tooling implementation of those principles. The skills, hooks, configuration system, and multi-lens review architecture are original work by Brooks Johnson.

## Prerequisites

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) >= 1.0.0
- [superpowers plugin](https://github.com/anthropics/claude-code-superpowers) (peer dependency — provides TDD, debugging, and brainstorming skills)
- `jq` (recommended — required for `.compound.json` config; hooks degrade gracefully without it)

## Installation

### Marketplace install

```bash
/plugin marketplace add Augmented-Dev72/augmented-engineering
/plugin install augmented-engineering@augmented-engineering
```

### Team auto-install

Add to your project's `.claude/settings.json`:

```json
{
  "extraKnownMarketplaces": {
    "augmented-engineering": {
      "source": {
        "source": "github",
        "repo": "Augmented-Dev72/augmented-engineering"
      }
    }
  },
  "enabledPlugins": {
    "augmented-engineering@augmented-engineering": true
  }
}
```

### Local development

```bash
claude --plugin-dir ~/augmented-engineering
```

## Quick Start

After installing, bootstrap compound engineering in any project:

```
/compound-init
```

The interactive wizard detects your stack, asks a few questions, and scaffolds a fully working system in ~2 minutes: `CLAUDE.md`, `.compound.json`, agents, docs, verification framework, and ADR templates.

## What's Included

### Skills (11)

| Skill | Command | Purpose |
|-------|---------|---------|
| Compound Init | `/compound-init` | Interactive wizard — scaffolds CLAUDE.md, agents, docs, and configuration |
| Commit | `/commit` | Emoji + conventional commit with quality gates and safe staging |
| TDD | `/tdd` | Config-driven RED→GREEN→REFACTOR test-driven development cycle |
| New ADR | `/new-adr` | Create Architecture Decision Record from conversation context |
| Verified Plan | `/write-verified-plan` | Implementation plan with AC verification matrix |
| PR | `/pr` | Create PR with auto-detected git host (Azure DevOps, GitHub, GitLab) |
| Sprint Planning | `/sprint-planning` | Two-tier sprint planning (scope sprint, then deep-dive per story) |
| Compound Review | `/compound-review` | Multi-perspective code review using 8 specialized lenses |
| Session Summary | `/session-summary` | Capture learnings to `.claude/sessions/` with compound step review |
| Consolidate Memory | `/consolidate-memory` | Weekly promotion of session learnings to `MEMORY.md` |
| Compound Audit | `/compound-audit` | Monthly system health check — inventory, gaps, recommendations |

### Hooks (6)

| Hook | Event | Purpose |
|------|-------|---------|
| Session Start | `SessionStart` | Injects compound engineering mindset reminder |
| Pre-Commit | `PreToolUse` (Bash) | Auto-prepends conventional commit emoji to git commit messages |
| Verification Gate | `PreToolUse` (Bash) | Blocks `git commit` when verification matrix has unresolved ACs |
| Post-Edit | `PostToolUse` (Edit/Write) | Runs formatting, linting, and auto-testing based on `.compound.json` |
| Agent Gate | `SubagentStop` | Warns when agents complete with unresolved verification ACs |
| Session Stop | `Stop` | Cleans temp files and prunes abandoned git worktrees |

### Agent Templates (3)

| Agent | Role | Tools |
|-------|------|-------|
| Debug Detective | Systematic bug investigation | Read, Glob, Grep, Bash |
| Code Reviewer | Thorough review with educational feedback | Read, Glob, Grep |
| Technical Architect | Architecture guidance and design decisions | Read, Glob, Grep |

### Verification Framework

Acceptance-criteria-to-test traceability with enforcement hooks:
- `/write-verified-plan` creates a `.verification/matrix.md` tracking each AC
- Commit gate blocks commits when ACs are PENDING or FAIL
- Agent gate warns when agents complete with unresolved ACs
- No matrix = no enforcement (backwards compatible)

### ADR System

Architecture Decision Records in `docs/decisions/`:
- `/new-adr` creates records from conversation context
- Template with Context, Decision, Alternatives, Consequences sections
- Auto-incrementing index at `docs/decisions/_index.md`

## Configuration

The plugin reads project-specific configuration from `.compound.json` in your project root. All configuration is optional — the plugin works out of the box with sensible defaults.

```json
{
  "version": "2.0",

  "features": {
    "tdd": true,
    "verification": true,
    "sprintPlanning": false,
    "prWorkflow": true,
    "adr": true
  },

  "project": {
    "defaultBranch": "main",
    "testCommand": "npm test",
    "buildCommand": "npm run build",
    "lintCommand": "npm run lint"
  },

  "postEdit": {
    "rules": [
      { "match": "\\.(js|ts)$", "run": "npx prettier --write $FILE" },
      { "match": "\\.(js|ts)$", "pathMatch": "/src/", "run": "npx eslint --fix $FILE" }
    ],
    "autoTest": {
      "enabled": true,
      "match": "\\.(js|ts)$",
      "excludeMatch": "__tests__|test|spec",
      "testDiscovery": "sibling-dir",
      "testDirName": "__tests__",
      "testSuffix": ".test.js",
      "testCommand": "npx jest --testPathPattern=$TEST_FILE --bail"
    }
  },

  "tdd": {
    "testCommand": "npm test -- --testPathPattern=$TEST_FILE",
    "verifyCommand": null,
    "reviewAfterGreen": true
  },

  "compoundReview": {
    "baseBranch": "main",
    "lenses": ["security", "performance", "architecture", "over-engineering",
               "error-handling", "test-quality", "data-integrity", "maintainability"],
    "lensOverrides": {
      "security": "Also check for: hardcoded secrets, API keys in source"
    }
  },

  "cleanup": {
    "tempFilePatterns": ["/tmp/compound-*"],
    "pruneWorktrees": true
  }
}
```

### Feature Flags

| Flag | Default | When `false` | When `true` |
|------|---------|-------------|-------------|
| `tdd` | `true` | `/tdd` skill still invocable manually | Full RED-GREEN-REFACTOR enforcement |
| `verification` | `true` | No verification hooks fire | Matrix enforcement + commit/agent gates |
| `sprintPlanning` | `false` | Manual story input only | Auto-pull from issue tracker |
| `prWorkflow` | `true` | `/pr` creates PR only | Full flow: review + verification + PR |
| `adr` | `true` | No ADR scaffolded by `/compound-init` | ADR template + index + guided `/new-adr` |

Feature flags gate automated behaviors only. Skills are always available for manual invocation.

### Environment Variables

| Variable | Default | Purpose |
|----------|---------|---------|
| `COMPOUND_SKIP_PRE_COMMIT` | `0` | Set to `1` to disable emoji auto-prepend |
| `COMPOUND_SKIP_POST_EDIT` | `0` | Set to `1` to disable post-edit formatting/linting |
| `COMPOUND_CONFIG_PATH` | — | Override `.compound.json` location |

## Migration from v1.1.0

Run `/compound-init` in a project with v1.1.0 scaffolding. The wizard detects the existing setup and offers a targeted upgrade:
- Adds `version`, `features`, `project`, `tdd` sections to `.compound.json`
- Adds verification framework files
- Adds ADR template and index
- Adds technical-architect agent template
- Does NOT overwrite existing CLAUDE.md, agents, or docs

## Attribution

This plugin implements [compound engineering](https://every.to/chain-of-thought/compound-engineering-how-every-codes-with-agents), a methodology developed by [Dan Shipper](https://every.to) and [Kieran Klaassen](https://x.com/kieranklaassen) at [Every](https://every.to). Their four-phase loop (Plan → Work → Review → Compound) is the philosophical foundation. The tooling implementation — config-driven hooks, multi-lens parallel review, verification framework, ADR system, TDD enforcement, and memory consolidation — is original work.

## License

MIT
