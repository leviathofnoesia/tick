This is a Blood package (`package.blood` + `.blood` files), built with Blood 0.0.22.
Run `blood guide` for syntax and laws, `blood guide std` for the standard library, and `blood guide list` for all topics.
Run `blood check` and `blood test` after edits.
Push with `tick`, not `git push`.

- `main.blood` is the whole tool. Every program it starts must go through `std.sys.command`: on Windows that puts the program in a job that closes with `tick`, so nothing it starts can outlive it.
- `film/` is a separate package that draws the README film. `film/render.ps1` rebuilds it. The numbers in `film/scenes.blood` and `README.md` must match.
- `skills/tick/SKILL.md` quotes the messages `tick` prints. Change them together.
