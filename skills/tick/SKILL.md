---
name: tick
description: Run a clean-copy local pre-push gate on Windows with `tick`, in place of or alongside `git push`, with an optional GitHub commit status via `gh`. Use when a repo has a `.tick` file, when its instructions say to push with `tick`, or when the user asks to push through tick, check commits or uncommitted work in a clean copy, install a tick pre-push hook, set up tick in a repo, or find out why tick refused a push.
---

# tick

`tick` checks a commit in an isolated warm copy of the repo on Windows. When run directly, it pushes the commit to the current branch on `origin` if it passes and, if `gh` is on `PATH` and `--no-green` isn't set, posts a `tick` commit status on GitHub. If it fails, nothing is pushed.

```powershell
tick        # check the last commit in a clean copy, then push (add --force, --fresh, --no-green)
tick try    # check your files as they are now, without committing or pushing (add --fresh)
tick check  # check the last commit in a clean copy, without pushing (add --fresh)
tick hook   # gate `git push` with a pre-push hook (`tick hook off` removes it)
tick log    # show the last checks
tick init   # write down what tick checks here, so you can change it
tick clean  # forget this checkout: its copy, its logs and its past checks
```

**Plain `tick` pushes.** Run it only when the user wants a push. `tick try` and `tick check` are safe at any time: they never push, and `tick try` doesn't touch the index or history.

## Work with it

1. Run `tick try` while you work. Files that passed are remembered (unless a later check failed), so after you commit them unchanged, `tick` pushes without a second check.
2. Commit, then run `tick`. It leaves uncommitted changes out, and says so. Use `--force` (or `-f`) after a rebase to push with `--force-with-lease`.
3. A check can take minutes, so give the command a long timeout or run it in the background. If `tick` is killed, everything it started stops too.
4. Read the exit code: 0 passed, 1 stopped, 2 wrong arguments, 130 interrupted. Each step prints one line, `ok types 3.2 s` or `FAILED tests 8.0 s`. After a failure you get the last 30 lines of each failed step and the path of its full log.
5. Report what happened. "Pushed and green" needs exit code 0 and the line `Pushed SHA to BRANCH, green on GitHub`. Without `gh` or with `--no-green`, expect `Pushed SHA to BRANCH`.

| Line | What to do |
|---|---|
| `NAMES failed. Nothing was pushed` | Read the output under each `--- name`, fix them all, commit, run `tick` again |
| `STUCK name` | The step ran for 45 minutes. Look for a prompt, a watch mode or a server |
| ``BRANCH on origin has commits you don't have. Pull first, or use `tick --force` after a rebase`` | Pull or rebase; use `tick --force` only when intentionally overwriting a rebased branch. Nothing was checked yet |
| ``BRANCH on origin moved since your last fetch. Run `git fetch` before using `tick --force` `` | Run `git fetch`, inspect the remote commits, and retry |
| ``BRANCH on origin was deleted since your last fetch. Run `git fetch --prune` before using `tick --force` `` | Run `git fetch --prune` if you mean to recreate the remote branch, then retry |
| `another check of REPO is running, waiting for it` | Nothing. It starts by itself |
| `The check passed, but the push failed` | Read the output under `--- push` |
| `Pushed SHA to BRANCH, but could not mark it green` | The push worked. Check `gh auth status`, then run `tick` again: it won't repeat the check |
| ``Nothing here that tick knows how to check. Commit a .tick file with lines like `tests: make test` `` | Write a `.tick` file. See below |
| ``This repo sets core.hooksPath (PATH). Add `tick check --pre-push` to its pre-push hook yourself`` | Don't override `core.hooksPath`; add the call to the existing hook if requested |
| ``A pre-push hook already exists at PATH. Add `tick check --pre-push` to it yourself`` | Leave the existing hook intact and add the call if requested |
| `PATH was not installed by tick, or was edited, leaving it alone` | `tick hook off` only removes unmodified hooks managed by tick |

Never switch to `git push` or `git push --no-verify` to get past a failed check, and never weaken `.tick` to make it pass, unless the user says so.

Note: `tick` isolates the working tree, not the OS or installed toolchains, and the GitHub green tick is an honor-system commit status. Each clone or worktree has its own folder under `%TEMP%\tick`.

## Set up a repo

It works without setup for `package.json` (npm, pnpm, Yarn, Bun), `Cargo.toml` and `package.blood`. Run `tick try` and look at the steps it chose. To change them, run `tick init` and edit `.tick`:

```text
# Runs what the project's CI runs.
NODE_ENV=test

install: npm ci

types: npm run typecheck
tests: npm test

build: npm run build
```

- A line is `name: command`. Steps next to each other run at the same time. A blank line waits for the steps above it.
- `NAME=value` sets a variable for every step. `CI` is always `1`. Commands run in Windows `cmd`.
- Don't put two steps together when both write the same files.
- The copy holds no gitignored files (such as an ignored `.env`) and no submodules. `tick` and `tick check` copy only committed files; `tick try` includes uncommitted and unignored untracked files. `node_modules`, `target` and `.blood` stay from the check before.
- `npm ci` always reinstalls. `if not exist node_modules\.package-lock.json npm ci` skips that while the lockfile is the same. Give it its own step: joined with `&&`, the second command is skipped too.
- Leave out anything that waits for a person, opens a window or never ends.
- Try it with `tick try`, commit `.tick`, and add one line to the repo's `AGENTS.md`: ``Push with `tick`, not `git push`.`` Optionally run `tick hook` so accidental `git push` calls also run `tick check --pre-push`.

If a tool outside the repo changed, run `tick try --fresh` (or `tick --fresh`) to bypass the cached pass. Use `tick clean` to delete the warm copy, logs and history.

## Needs

Windows and Git. The GitHub CLI (`gh auth login`) is optional and only used to post the `tick` commit status. Get `tick.exe` from https://github.com/leviathofnoesia/tick/releases and put it on your `PATH`.
