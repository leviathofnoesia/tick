---
name: tick
description: Check, push and mark commits green from this PC with `tick`, a local CI command, in place of `git push`. Use when a repo has `scripts/check.ps1`, when its instructions say to push with `tick`, or when the user asks to push through tick, run CI locally, set up tick in a repo, or find out why tick refused a push.
---

# tick

`tick` checks the last commit in a clean copy with the repo's `scripts/check.ps1`. If that passes, it pushes the commit to the current branch on `origin` and gives it a green tick on GitHub. If it fails, nothing is pushed.

```powershell
tick            # check, push, mark green
tick --no-push  # only check
```

**Plain `tick` pushes.** Run it only when the user wants a push. Use `tick --no-push` to prove that a commit is good.

## Push with it

1. Commit first. `tick` reads the last commit, so uncommitted changes are not checked. It says so when there are any.
2. Run `tick` from the repo. A check can take minutes and the limit is 45, so give the command a long timeout or run it in the background. If `tick` is killed, everything it started stops too, and nothing is left half-pushed.
3. Read the exit code: 0 passed, 1 stopped, 2 wrong arguments. The last `tick:` line gives the reason.
4. Report what happened. "Pushed and green" needs exit code 0 and the line `marked green on GitHub`.

| Last line | What to do |
|---|---|
| `failed after N s, nothing pushed` | Read the check's output above it, fix the cause, commit, run `tick` again |
| `was still running after N s, so it was stopped` | Find the command that hangs. Look for a prompt, a watch mode or a server |
| `another tick is checking OWNER/REPO` | Wait for that run. Don't delete its lock file |
| `commit SHA has no scripts/check.ps1` | The script is missing or not committed. See below |
| `git push failed` | The check passed. Usually the remote has newer commits: pull, then run `tick` again |
| `gh api failed` | The push worked and only the green mark is missing. Check `gh auth status` |

Never switch to `git push` to get past a failed check, and never weaken `scripts/check.ps1` to make it pass, unless the user says so.

## Set up a repo

Commit a `scripts/check.ps1` that runs what the project's CI runs:

```powershell
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true

npm ci
npm run typecheck
npm test
npm run build
```

- Keep the first two lines. Without them, PowerShell carries on after a failed command and the check can pass by mistake.
- The copy holds committed files only: no `node_modules`, no `.env`, no build output and no submodules. Install what the check needs.
- Leave out anything that waits for a person, opens a window or never ends.
- Try it with `tick --no-push`. Then break something on purpose in a throwaway commit and see it fail.
- Add one line to the repo's `AGENTS.md`: ``Push with `tick`, not `git push`.``

## Needs

Windows, PowerShell 7 (`pwsh`), Git, and the GitHub CLI signed in (`gh auth login`). `origin` must be on GitHub. Get `tick.exe` from https://github.com/leviathofnoesia/tick/releases and put it on your `PATH`.
