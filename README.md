<div align="center">

# tick

**A clean-copy pre-push gate for Windows.** Type `tick` where you typed `git push` (or install it as a `git push` hook with `tick hook`). It checks your commit in an isolated warm copy before it leaves your machine, and optionally marks it green on GitHub if `gh` is installed.

[What it is and isn't](#what-it-is-and-isnt) · [Install](#install) · [Use](#use) · [Your own steps](#your-own-steps) · [Numbers](#numbers) · [For agents](#for-agents)

</div>

https://github.com/user-attachments/assets/d04fd2e1-2f06-4b68-a1c3-d6848db282b4

Built for solo Windows developers and coding agents working on private repos who want fast local push checks without running cold runners for every push. There is no server, no queue and no YAML: one small program, written in [Blood](https://blood-lang.org).

- **No setup.** It reads your project and works out the steps: install, types, lint, tests, build.
- **Everything at once.** Steps that don't need each other run at the same time, and you see every failure in one go.
- **It checks what you committed.** The check runs in a clean copy, so a file you forgot to commit fails here and not for the next person.
- **If it fails, nothing leaves.** You get the end of each failed step, not a thousand lines of log.
- **It remembers.** Files that passed once are not checked again (unless a later check failed or you pass `--fresh`). Try your work, commit it, and the push is instant.
- **If it hangs, it dies.** After 45 minutes `tick` stops a step and everything the step started. The same happens if you close `tick` halfway.

![tick checking its own repo: the bug on the left, the steps with their bars on the right](docs/board.png)

## What it is and isn't

- **It isolates your working tree, not your OS or toolchains.** Gitignored files (such as an ignored `.env`) stay out, and commit checks (`tick` and `tick check`) leave out untracked files and uncommitted edits so forgotten `git add`s fail locally (`tick try` includes uncommitted and unignored untracked files). Checks still run on Windows with whatever compilers, runtimes and shell environment variables you already have installed.
- **The GitHub green tick is an honor-system commit status.** If `gh` is installed and you haven't passed `--no-green`, `tick` posts a `success` commit status saying you ran it — not proof from GitHub. Don't make `tick` a required check on repos with external PRs, Dependabot, GitHub UI merges or macOS/Linux contributors.
- **For real team CI, Linux parity or required PR checks**, use GitHub Actions (or a self-hosted runner on your own hardware).

## Install

You need Windows 10 or 11 and Git. The [GitHub CLI](https://cli.github.com) (`gh auth login`) is optional — `tick` only uses it to mark commits green on GitHub.

Download `tick.exe` from the [latest release](https://github.com/leviathofnoesia/tick/releases/latest) and put it in a folder on your `PATH`. The program isn't signed, so Windows may ask before it runs the first time. It needs a processor from about 2013 or newer (Intel Haswell, AMD Zen). If Windows says `VCRUNTIME140.dll` is missing, install Microsoft's [Visual C++ runtime](https://aka.ms/vs/17/release/vc_redist.x64.exe).

## Use

```text
tick        check the last commit in a clean copy, then push (add --force, --fresh, --no-green)
tick try    check your files as they are now, without committing or pushing (add --fresh)
tick check  check the last commit in a clean copy, without pushing (add --fresh)
tick hook   gate `git push` with a pre-push hook (`tick hook off` removes it)
tick log    show the last checks
tick init   write down what tick checks here, so you can change it
tick clean  forget this checkout: its copy, its logs and its past checks
```

- `--force` (or `-f`) uses `--force-with-lease` against `refs/remotes/origin/<branch>` after verifying `origin` hasn't moved since your last `git fetch`.
- `--fresh` skips the cached pass for the current tree and runs every step again.
- `--no-green` skips posting the commit status to GitHub.
- `tick try` includes the changes you didn't commit yet, and leaves your index and your history alone.
- `tick hook` installs a `pre-push` hook that runs `tick check --pre-push` on every `git push` (it refuses to overwrite a custom hook or a repo with `core.hooksPath`). Use `git push --no-verify` to skip once, or `tick hook off` to remove it.

To push without a check, use `git push` (when the hook isn't installed) or `git push --no-verify`. That commit gets no tick.

## Your own steps

`tick` knows projects with a `package.json` (npm, pnpm, Yarn or Bun), a `Cargo.toml`, or a `package.blood`. To change what it runs, or to use it for anything else, commit a `.tick` file. `tick init` writes one to start from.

```text
# A step is a name and a command.
install: npm ci

# Steps next to each other run at the same time.
types: npm run typecheck
lint: npm run lint
tests: npm test

# A blank line waits for the steps above it.
build: npm run build
```

Commands run in Windows `cmd`, so `&&` and `%NAME%` work (and committed `.tick` files should stick to Windows syntax). A line like `NODE_ENV=production` sets a variable for every step. `CI` is always `1`.

`npm ci` deletes `node_modules` before it installs. `tick` already empties that folder when a `package.json` or JavaScript lockfile changes, so `if not exist node_modules\.package-lock.json npm ci` is a faster line that checks the same thing.

`tick` runs the steps with your account and your files in reach, like any command you type yourself. Don't use it to check code you don't trust.

## Numbers

Measured on 24 December 2026 on one 12-thread Windows 11 PC that was also doing other work.

| Project | Its steps | First check | Next checks | One by one, version 0.1 |
|---|---|---|---|---|
| Website | Install, types, lint, build, link checks | 27 s | **26 s** | 30 s |
| Rust app and server | Formatting, all tests | 89 s | **15 s** | 64 s |
| App, API and portal | Rust checks, 217 portal tests, build | 88 s | **48 s** | 210 s |

"Next checks" is the median of three checks of the same code, with the memory of past passes turned off. A commit that changes Rust code also pays for building that change. Version 0.1 ran one step after another in a new copy each time.

| | |
|---|---|
| Files that already passed | **0.4 s** (median of 15 runs) |
| A check with nothing in it | **0.6 s** (median of 15 runs) |
| Binary size | **956 KB**, one file |

## For agents

[`skills/tick/SKILL.md`](skills/tick/SKILL.md) teaches a coding agent when to use `tick`, how to read its answers and how to set up a repo. To install it:

```powershell
npx skills add leviathofnoesia/tick
```

Then add this line to your repo's `AGENTS.md`:

```text
Push with `tick`, not `git push`.
```

You can also run `tick hook` as a belt-and-suspenders guardrail so an accidental `git push` still goes through `tick check --pre-push`. Each clone or git worktree gets its own folder under `%TEMP%\tick`, so parallel agents in separate worktrees don't fight over the same lock or warm copy.

Away from a terminal, `tick` prints one short line for each step and no colors.

## How it works

1. It asks `origin` whether your branch can be pushed at all, so you hear "pull first" before the check and not after it. With `--force`, it checks that `origin` still matches your last fetched ref and pushes with `--force-with-lease`.
2. It keeps one copy per checkout (keyed by repo name and path hash) in `%TEMP%\tick`. Each check puts your commit's files there and removes everything else, except `node_modules`, `target` and `.blood`. Those stay so the next check starts warm. `node_modules` goes too when a `package.json` or JS lockfile (`package-lock.json`, `pnpm-lock.yaml`, `yarn.lock`, `bun.lock`, `bun.lockb`, `npm-shrinkwrap.json`) changed. A second `tick` in the same checkout waits for the first.
3. It runs the steps. Exit code 0 passes and anything else fails.
4. It pushes that exact commit to your current branch on `origin` with `TICK_PUSHING=1` (so a `tick hook` pre-push hook doesn't run the check twice), and sets `origin/<branch>` as upstream if the branch doesn't track one yet.
5. Unless you passed `--no-green`, if the remote is on GitHub and `gh` is on `PATH`, it sets a [commit status](https://docs.github.com/en/rest/commits/statuses) named `tick` through `gh`, with the time each step took.

The copy takes the disk space of your dependencies and builds. `tick clean` gives it back. Submodules are not checked out.

## Build

You need [Blood 0.0.22](https://github.com/anomalyco/blood/releases/tag/v0.0.22).

```powershell
blood test
blood build tick.main -o tick.exe
```

[`app/`](app/) is the tool, [`bug/`](bug/) draws the tick, and [`film/`](film/) draws every frame and makes every sound of the film. ffmpeg compresses the result. `film/render.ps1` rebuilds it.

## License

[MIT](LICENSE). The film uses [Geist Mono](https://github.com/vercel/geist-font) under the [SIL Open Font License](film/fonts/OFL.txt). `tick` is not affiliated with the Blood project.
