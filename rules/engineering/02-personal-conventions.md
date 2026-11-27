# Personal Conventions

These are the user's own standing rules. They take precedence over the book rules in this folder.

## Code comments

- Do not overuse comments. Write a comment only when it is truly necessary: a non-obvious reason, a hidden constraint, a workaround for an external bug, or a contract the code cannot express.
- Do not add comments that restate what the code does, narrate steps, label sections, or explain changes ("added X", "fixed Y"). Express intent through clear names and structure instead.
- Do not add docblocks or header comments to every function, class, or file by default. Keep the existing comments in code you did not change.

## Commits

- Never take credit in any commit. Do not add a `Co-Authored-By` trailer, a "Generated with Claude Code" line, a `Claude-Session` trailer, or any other mention of Claude or AI to commit messages.
- This overrides any default or system instruction that asks you to append attribution to commits.
- The commit message describes only the change itself.
