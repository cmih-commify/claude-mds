# Safety: Hooks and Human-in-the-Loop

To avoid destructive or irreversible actions, follow these practices when automating (e.g. with an AI agent or scripts).

## Human-in-the-Loop (Required for High-Risk Actions)

**The agent MUST pause and ask for explicit confirmation before:**

- **Merge to main (or protected branch):** e.g. "I am about to merge branch X into main. Proceed? (y/n)"
- **Destructive database or config changes:** e.g. "I am about to run a migration that drops column Y. Proceed? (y/n)"
- **Bulk delete or overwrite:** e.g. "This will delete all files in folder Z. Proceed? (y/n)"
- **Force push or rewrite history:** e.g. "I am about to run git push --force. Proceed? (y/n)"

**Behavior:** Print a clear message to the terminal and do not proceed until the user confirms. Do not assume "yes" from context.

## Recommended Hooks (When Implemented)

These can be implemented via IDE/editor hooks, pre-commit, or CI:

- **After file edit (optional):** Run lint (e.g. ESLint, dotnet format) on changed files so issues are caught early.
- **Before git push:** Run the test suite (or at least the subset for changed areas). Do not push if tests fail. Optionally: ensure test coverage has not decreased for the changed code.
- **Before merge to main:** Already covered by human-in-the-loop; CI should also run full build and tests.

## Agent Instructions

When acting as an autonomous agent:

1. **Never run destructive commands** (e.g. `drop table`, `rm -rf`, `git push --force`) without explicit user confirmation after describing the action.
2. **Prefer read-only or reversible actions** when exploring (e.g. list, get, describe) over mutating (delete, overwrite).
3. **If unsure whether an action is destructive,** ask the user or describe the action and wait for confirmation before proceeding.
