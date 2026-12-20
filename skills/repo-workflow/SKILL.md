---
name: repo-workflow
description: Use when asked to make a code change in a repository under /repos, or to work on a branch or pull request for one of those repositories. Covers checking for existing PR worktrees, creating branches and worktrees, commit messages, pushing, and PR titles.
---

# Work on repositories under /repos

## Repository checkout

`/repos/<repo>` is the primary checkout for `<repo>`. It must stay on `main`. Never edit files, commit, or switch branches there.

Before doing any work on a repository, check:

```sh
git -C /repos/<repo> branch --show-current
```

If the repository is missing or this does not print `main`, stop and ask the user to fix it. Do not repair it yourself.

## Branches and worktrees

Name PR branches `pull/<slug>`, where `<slug>` is a short, lowercase, hyphen-separated description of the goal, such as `pull/fix-login-timeout`.

Give every branch its own worktree at:

```text
/worktrees/<repo>/<branch-name>/<repo>
```

For example, `pull/fix-login-timeout` in `configs` uses `/worktrees/configs/pull/fix-login-timeout/configs`.

To start new work, after checking for existing candidates:

1. From the primary checkout, create the branch on top of local `main` without fetching or updating `main`:

   ```sh
   git -C /repos/<repo> branch pull/<slug>
   ```

2. Add its worktree:

   ```sh
   git -C /repos/<repo> worktree add /worktrees/<repo>/pull/<slug>/<repo> pull/<slug>
   ```

3. Do all edits and Git commands inside that worktree.

Before adding a worktree, run `git -C /repos/<repo> worktree list --porcelain`. If the branch already has a worktree, even at a different path, use that worktree instead of adding another. If the intended path is occupied by something else, stop and report it. Never overwrite, remove, prune, or clean up a worktree.

## Check for existing work

Run this search before starting any new task. Do not run it when the user explicitly names a branch or PR.

List the directories directly under `/worktrees/<repo>/pull`:

```sh
find /worktrees/<repo>/pull -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>/dev/null
```

Each directory is the `<slug>` of a `pull/<slug>` branch. Cross-check the list with `git worktree list --porcelain` and ignore entries that are not active worktrees.

A branch is a possible candidate if its name, commits, changed files, or PR describe the same goal or overlapping work. Inspect candidates with commands such as:

```sh
git -C /repos/<repo> log --oneline main..pull/<slug>
git -C /repos/<repo> diff --stat main...pull/<slug>
```

If any branch might cover the requested work, stop before creating a branch, adding a worktree, or editing anything. Show the user the candidate branches, worktree paths, and a short summary of each, then ask whether to proceed in one of them.

If the user confirms, use that candidate's worktree. If the user declines, is unavailable, or the session cannot accept an answer, create a new branch with a distinct slug and leave every candidate untouched. Never treat silence as permission to reuse an existing branch.

## Explicit branch or PR

When the user names a branch or PR, use it directly and skip the candidate search.

If given a PR without a branch name, resolve its head branch with the available forge tooling. For example, use `gh pr view <number-or-url> --json headRefName`, or the equivalent GitHub integration.

Check `git -C /repos/<repo> worktree list --porcelain` for a worktree on that branch. If one exists, use it. Otherwise:

- If the branch exists locally, add its worktree with `git -C /repos/<repo> worktree add /worktrees/<repo>/<branch>/<repo> <branch>`.
- If it exists only on a remote, fetch it from the remote that owns it and create a local tracking branch, then add its worktree. For `origin`:

  ```sh
  git -C /repos/<repo> fetch origin refs/heads/<branch>:refs/remotes/origin/<branch>
  git -C /repos/<repo> branch --track <branch> origin/<branch>
  git -C /repos/<repo> worktree add /worktrees/<repo>/<branch>/<repo> <branch>
  ```

- If the named branch does not exist locally or on a remote, create it from local `main` as described above, then add its worktree.

If the PR branch cannot be resolved, fetched, or checked out, stop and report why.

## Commit messages

The header is required. Make it a concise, plain imperative summary of the change that completes the sentence “If this commit is applied, it will ___.” Do not use a type or scope prefix. Keep the header at 50 characters or fewer.

Add a body or footer only when it is appropriate and necessary. Separate the header, body, and footer with blank lines. Wrap body and footer lines at 72 characters. If a line contains something unbreakable, such as a URL or a long path, that line may exceed 72 characters; wrap the surrounding text so only the line containing that item overflows.

Example:

```text
Add repo worktree workflow skill

Document branch, worktree, candidate, commit, and PR rules
for repositories under /repos.

Refs: https://github.com/example/repo/issues/123
```

If a header would exceed 50 characters, shorten it and move the details to the body.

## Push and pull request

From the worktree, push with:

```sh
git push origin $(git branch --show-current)
```

This is the only push form to use. Do not force-push or push other refs. If the push is rejected, stop and report it.

If the branch has no PR, open one against `main` using the available forge CLI or integration. Give it a concise, imperative title summarizing the PR goal, such as `Add repo worktree workflow skill`. Use the same convention when a PR title needs updating. If a PR already exists, the push updates it.
