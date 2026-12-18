# Urban Drive — notes for Claude

Godot 4.4 (GL Compatibility) arcade racer, 1280×720 base, `canvas_items` stretch.
Godot executable: `C:\Users\admin\OneDrive\Desktop\Godot_v4.4.1-stable_win64.exe\Godot_v4.4.1-stable_win64_console.exe`
The cleanup plan is `docs/ROADMAP.md`; work it top to bottom unless told otherwise.

## Workflow: one roadmap item at a time

1. Start from an up-to-date `master`: `git switch master` then `git pull`.
2. Branch: `git switch -c <type>/<short-name>`, e.g. `chore/clean-project-folder`,
   `refactor/car-data`, `fix/lan-validation`. Types: `feat`, `fix`, `refactor`, `chore`, `docs`, `perf`.
3. Make the change. Keep it to that one item; note anything else in the roadmap instead.
4. Check: run `powershell -ExecutionPolicy Bypass -File tools\check_project.ps1` (exit 0 = passed;
   it lists each problem as a `FAIL` line), and read `git diff`.
5. The user playtests in Godot (Reload when Godot asks) and confirms it works.
   Say exactly what to test.
6. Commit with a Conventional Commit message: `<type>: <what changed>` (imperative, ≤ 72 chars),
   then a short body saying why. Several small commits per item are fine. Never "fgg"-style messages.
7. Tick the item in `docs/ROADMAP.md` and add a line to `CHANGES.md` in the same branch.
8. Merge and push: `git switch master`, `git merge --no-ff <branch>`, `git push origin master`,
   then `git branch -d <branch>`. `--no-ff` keeps each item visible as one merge in the history.
9. Releases: tag playable milestones (`git tag -a v0.2.0 -m "..."`, `git push origin v0.2.0`) and
   attach the exported builds to a GitHub Release. Builds never go in the repo or the project folder.

`master` must always open and run in Godot. No `gh` CLI on this machine yet, so merges are local.

## Godot rules

- Never commit `.godot/` (cache) or builds; `.gitignore` covers them.
- Moving or renaming files: prefer the editor's FileSystem dock (it updates references). If done
  from the shell, update every `res://` path and keep the `.uid` / `.import` sidecar files next to
  their file.
- Editing a `.tscn` the user has open: tell them to choose **Reload**, or the editor's copy
  overwrites the change on save.
- Builds export with `all_resources`, so every file in the project ships; don't leave unused assets.
- `print()` is silenced in release builds (`run/disable_stdout.template_release`).
