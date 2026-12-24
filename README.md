# tick

Checks the last commit in a clean copy, pushes it if it passes, and gives it a green tick on GitHub. It runs on this PC and uses no GitHub Actions minutes.

```powershell
tick            # check, push, mark green
tick --no-push  # only check
```

A repo opts in with `scripts/check.ps1`. Any failing command there fails the check. A check still running after 45 minutes is stopped with everything it started.

To push without checking, use `git push`. That commit gets no tick.

## Build

Blood 0.0.22 lives in `%LOCALAPPDATA%\Blood\toolchains\v0.0.22`.

```powershell
blood test
blood build tick.main -o "$HOME\.local\bin\tick.exe"
```
