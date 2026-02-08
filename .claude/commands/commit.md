---
description: Review changes and create a git commit
allowed-tools: Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git add:*), Bash(git commit:*)
---

Follow these steps to create a git commit:

1. Run `git status` to see all changed and untracked files
2. Run `git diff` to see unstaged changes and `git diff --staged` to see staged changes
3. Run `git log --oneline -5` to check recent commit message style
4. Analyze all changes and draft a clear, concise commit message
5. Stage the relevant files (avoid .DS_Store, credentials, .env, etc.)
6. Show the user the proposed commit message and staged files for review before committing
7. After user approval, create the commit

If arguments are provided, use them as the commit message: $ARGUMENTS

Commit message rules:
- First letter must be capitalized
- Use imperative mood (e.g. "Add feature" not "Added feature")
- Keep the subject line under 72 characters
- Focus on the "why" rather than the "what"
