---
name: open-pr
description: Use this skill when working with the `repo-workflow` skill to make a pull request.
---

# Push branch and open PR

Run all Git commands from the worktree. Never commit in `/repos/<repo>`.

## 1. Push

```sh
git push origin $(git branch --show-current)
```

## 2. Create the pull request

Check whether a PR already exists, then create one if not. Use the GitHub MCP tools from `execute`:

```js
const existing = await tools.github.search_pull_requests({
  query: "repo:<owner>/<repo> is:pr head:<branch>",
});

if (!existing.items?.length) {
  const pr = await tools.github.create_pull_request({
    owner: "<owner>",
    repo: "<repo>",
    base: "main",
    head: "<branch>",
    title: "<imperative PR title>",
    body: "<summary and verification>",
  });
  return pr;
}
```

Use `tools.github.get_me({})` first if auth context is unknown.

## Notes

- Check for a PR template under `.github/` before writing the body.
- Do not force-push or push other refs.
- The `gh` CLI may not be installed; GitHub MCP tools are sufficient.
- Only bypass hooks with `core.hooksPath=/dev/null` when the hook is broken (e.g. missing `git-lfs`), not to skip real validation.
