---
name: tdd
description: Config-driven RED→GREEN→REFACTOR test-driven development cycle
user_invocable: true
---

Enforce a disciplined RED → GREEN → REFACTOR TDD cycle using your project's test runner.

## Current State
- Branch: !`git branch --show-current`

## Config
This skill reads from `.compound.json`:
- `tdd.testCommand` — test runner command (`$TEST_FILE` is replaced with the test file path)
- `tdd.verifyCommand` — optional build/deploy step run at each phase transition
- `tdd.reviewAfterGreen` — whether to invoke code review between GREEN and REFACTOR
- `features.verification` — whether to update verification matrix

## Prerequisites

If `tdd.testCommand` is not configured in `.compound.json`, ask the user:
- "What command runs your tests? (e.g., `npm test`, `pytest`, `cargo test`)"
- Save the answer to `.compound.json` for future use.

## Steps

### Phase 1: RED — Write a Failing Test

1. **Identify what to test** — Ask the user what behavior they want to implement. If `.verification/matrix.md` exists, show the next PENDING AC and suggest testing it.

2. **Write the test** — Help the user write a test with strong assertions that describes the expected behavior. The test should:
   - Test one specific behavior
   - Have descriptive naming that explains what it verifies
   - Assert specific values, not just existence
   - Follow the Arrange → Act → Assert pattern

3. **Run the test** — Execute the test command with `$TEST_FILE` replaced.

4. **Verify FAIL** — The test MUST fail. If it passes:
   - Warn: "Your test passes without implementation — it's not testing anything new."
   - Ask the user to strengthen the assertion or check if the behavior already exists.
   - Do NOT proceed to GREEN until the test fails.

5. **Run verifyCommand** (if configured) — Execute `tdd.verifyCommand` (e.g., build, compile, deploy). This catches compilation errors before moving on.

### Phase 2: GREEN — Make It Pass

6. **Write minimal implementation** — Help the user write just enough code to make the test pass. No optimization, no generalization — make it work.

7. **Run the test** — Same command as step 3.

8. **Verify PASS** — The test MUST pass. If it fails, show the failure output, help debug and fix, re-run until green.

9. **Run verifyCommand** (if configured)

10. **Update verification matrix** — If `features.verification` is true and `.verification/matrix.md` exists, update the corresponding AC row from PENDING to PASS with evidence (test name + timestamp).

### Phase 3: REVIEW (if enabled)

11. **Code review** — If `tdd.reviewAfterGreen` is true, review the changed files for:
    - Code smells the test didn't catch
    - Naming clarity
    - Responsibility violations
    - Opportunities to simplify

    Present findings and let the user decide what to address.

### Phase 4: REFACTOR

12. **Refactor with confidence** — Now that tests are green, the user can safely refactor. Guide them to:
    - Extract well-named methods for complex logic
    - Remove duplication
    - Improve naming
    - Simplify conditionals

13. **Run the test** — Verify tests still pass after refactoring.

14. **Verify PASS** — If tests fail, the refactoring broke something. Revert the last change and try a different approach.

15. **Commit** — Suggest committing with `/commit` or directly.

### Repeat

Ask: "Ready for the next RED-GREEN-REFACTOR cycle, or are we done?"
