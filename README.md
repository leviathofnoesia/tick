<div align="center">

# tick

**CI on your own machine.** It checks your last commit in a clean copy, pushes it if it passes, and gives it a green tick on GitHub.

[Install](#install) · [Set up a repo](#set-up-a-repo) · [Numbers](#numbers) · [For agents](#for-agents)

</div>

https://github.com/user-attachments/assets/c7281707-5c62-4aaf-bfb8-f5aafec2b168

```text
> tick
tick: checking 4e1c0de on main
...your own check runs here...
tick: passed in 30 s
tick: pushed 4e1c0de to main
tick: marked green on GitHub
```

Private repos get a fixed number of GitHub Actions minutes each month. `tick` uses none. There is no server, no queue and no YAML: one small program, written in [Blood](https://blood-lang.org).

- **It checks what you committed.** The check runs in a fresh copy, so a file you forgot to commit makes it fail here and not for the next person.
- **If it fails, nothing leaves.** The push happens only after a pass, and it pushes the exact commit that was checked.
- **If it hangs, it dies.** After 45 minutes `tick` stops the check and everything the check started. The same happens if you close `tick` halfway.

## Install

You need Windows 10 or 11, [PowerShell 7](https://aka.ms/powershell), Git, and the [GitHub CLI](https://cli.github.com) signed in with `gh auth login`.

Download `tick.exe` from the [latest release](https://github.com/leviathofnoesia/tick/releases/latest) and put it in a folder on your `PATH`. The program isn't signed, so Windows may ask before it runs the first time. It needs a processor from about 2013 or newer (Intel Haswell, AMD Zen). If Windows says `VCRUNTIME140.dll` is missing, install Microsoft's [Visual C++ runtime](https://aka.ms/vs/17/release/vc_redist.x64.exe).

## Set up a repo

Commit a `scripts/check.ps1` that runs your checks:

```powershell
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true

npm ci
npm test
npm run build
```

Keep the first two lines. They make PowerShell stop at the first command that fails.

Then use `tick` where you used `git push`:

```powershell
tick            # check, push, mark green
tick --no-push  # only check
```

To push without a check, use `git push`. That commit gets no tick.

`tick` runs the script with your account and your files in reach, like any script you start yourself. Don't use it to check code you don't trust.

## Numbers

Measured on 24 December 2026 on one 12-thread Windows 11 PC that was also doing other work.

| Project | Its check | Median | Range | Runs |
|---|---|---|---|---|
| Website | Install, types, lint, build, link checks | **30 s** | 27–39 s | 5 |
| Rust app and server | Formatting, all tests | **64 s** | 44–89 s | 4 |
| App, API and portal | Rust checks, 217 portal tests, build | **210 s** | 134–240 s | 3 |

These are the times `tick` prints. They depend on your PC and your script, so they say little about `tick` itself. This is its own share:

| | |
|---|---|
| GitHub Actions minutes | **0** |
| Added to an empty check | **0.4 s** (662 ms against 254 ms, median of 15 runs) |
| Deleting the copy afterwards | About **8 s** for the 26,000 files a web project installs. Your commit is already pushed by then |
| Source | **156 lines** of Blood, two tests included |
| Download | **567 KB**, one file |

## For agents

[`skills/tick/SKILL.md`](skills/tick/SKILL.md) teaches a coding agent when to use `tick`, how to read its answers and how to set up a repo. To install it:

```powershell
npx skills add leviathofnoesia/tick
```

Then add this line to your repo's `AGENTS.md`:

```text
Push with `tick`, not `git push`.
```

## How it works

1. It clones your repo into `%TEMP%\tick\OWNER-REPO` and checks out the last commit there. The path stays the same, so tools like Cargo can reuse earlier builds. A lock keeps two runs apart.
2. It runs `scripts/check.ps1`. Exit code 0 passes and anything else fails.
3. It pushes that commit to your current branch on `origin`.
4. It sets a [commit status](https://docs.github.com/en/rest/commits/statuses) named `tick` through `gh`.

The green tick means that whoever pushed ran the check. It's a promise from you, not a proof from GitHub.

It works with GitHub remotes only. Submodules are not checked out.

## Build

You need [Blood 0.0.22](https://github.com/anomalyco/blood/releases/tag/v0.0.22).

```powershell
blood test
blood build tick.main -o tick.exe
```

The film is a Blood program too. [`film/`](film/) draws every frame and makes every sound, and ffmpeg compresses the result. `film/render.ps1` rebuilds it.

## License

[MIT](LICENSE). The film uses [Geist Mono](https://github.com/vercel/geist-font) under the [SIL Open Font License](film/fonts/OFL.txt). `tick` is not affiliated with the Blood project.
