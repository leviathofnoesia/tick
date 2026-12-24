This is a Blood workspace (`workspace.blood`, one `package.blood` per folder), built with Blood 0.0.22.
Run `blood guide` for syntax and laws, `blood guide std` for the standard library, and `blood guide list` for all topics.
Run `blood check` and `blood test` after edits. `tick try` runs everything in `.tick`.
Push with `tick`, not `git push`.

- `app/` is the tool. `plan` decides what to run, `repo` owns the clean copy, `work` runs steps, `view` and `pet` draw, `diary` remembers.
- Every step must start through `std.sys.spawn_io` with `own_group`, and end with `abort`: on Windows that puts it in a job, so nothing it starts can outlive `tick`.
- Programs that take a branch name or commit text start with an argument list, never through `cmd`. A branch name may hold shell characters.
- `tick try` must not touch the person's index, history or objects. It works on a copy of the index and stores into the clean copy.
- `bug/` draws the tick for both the terminal and the film. Check both after a change.
- `film/render.ps1` rebuilds the README film. The numbers in `film/scenes.blood` and `README.md` must match, and the film's board must look like the real one.
- `skills/tick/SKILL.md` quotes the messages `tick` prints. Change them together.
