---
name: tick
description: Check, push and mark commits green from this PC with `tick`, a local CI command, in place of `git push`. Use when a repo has a `.tick` file, when its instructions say to push with `tick`, or when the user asks to push through tick, run CI locally, check uncommitted work the way CI would, set up tick in a repo, or find out why tick refused a push.
---

# tick

`tick` checks the last commit in a clean copy. If it passes, it pushes the commit to the current branch on `origin` and gives it a green tick on GitHub. If it fails, nothing is pushed.

```powershell
tick        # check the last commit, push, mark green
tick try    # check the files as they are now, uncommitted ones included. Never pushes
tick log    # the last checks
tick init   # write the steps tick worked out to a .tick file
tick clean  # forget this repo: its copy, its logs and its past checks
```

**Plain `tick` pushes.** Run it only when the user wants a push. `tick try` is safe at any time: it doesn't touch the index or the history.

## Work with it

1. Run `tick try` while you work. Files that passed are remembered, so after you commit them unchanged, `tick` pushes without a second check.
2. Commit, then run `tick`. It leaves uncommitted changes out, and says so.
3. A check can take minutes, so give the command a long timeout or run it in the background. If `tick` is killed, everything it started stops too.
4. Read the exit code: 0 passed, 1 stopped, 2 wrong arguments, 130 interrupted. Each step prints one line, `ok types 3.2 s` or `FAILED tests 8.0 s`. After a failure you get the last 30 lines of each failed step and the path of its full log.
5. Report what happened. "Pushed and green" needs exit code 0 and the line `Pushed SHA to BRANCH, green on GitHub`.

| Line | What to do |
|---|---|
| `NAMES failed. Nothing was pushed` | Read the output under each `--- name`, fix them all, commit, run `tick` again |
| `STUCK name` | The step ran for 45 minutes. Look for a prompt, a watch mode or a server |
| `BRANCH on origin has commits you don't have. Pull first` | Pull or rebase, then run `tick` again. Nothing was checked yet |
| `another check of REPO is running, waiting for it` | Nothing. It starts by itself |
| `The check passed, but the push failed` | Read the output under `--- push` |
| `Pushed SHA to BRANCH, but could not mark it green` | The push worked. Check `gh auth status`, then run `tick` again: it won't repeat the check |
| `Nothing here that tick knows how to check` | Write a `.tick` file. See below |

Never switch to `git push` to get past a failed check, and never weaken `.tick` to make it pass, unless the user says so.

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
- `NAME=value` sets a variable for every step. `CI` is always `1`. Commands run in `cmd`.
- Don't put two steps together when both write the same files.
- The copy holds no `.env`, no ignored files and no submodules. `node_modules`, `target` and `.blood` stay from the check before.
- `npm ci` always reinstalls. `if not exist node_modules\.package-lock.json npm ci` skips that while the lockfile is the same. Give it its own step: joined with `&&`, the second command is skipped too.
- Leave out anything that waits for a person, opens a window or never ends.
- Try it with `tick try`, commit `.tick`, and add one line to the repo's `AGENTS.md`: ``Push with `tick`, not `git push`.``

If a tool outside the repo changed and you need a check from nothing, run `tick clean` first.

## Needs

Windows, Git, and the GitHub CLI signed in (`gh auth login`). Get `tick.exe` from https://github.com/leviathofnoesia/tick/releases and put it on your `PATH`.
