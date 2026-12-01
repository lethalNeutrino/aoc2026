# aoc2026 (Roc)

- Toolchain: `nix develop` (or direnv `use flake`) gives `roc` (new Zig compiler, nixpkgs-unstable).
- New day: `roc scripts/aoc.roc new <N>` copies `template/main.roc` to `dayN/` and fetches `input.txt` + `sample.txt`.
- Refetch: `roc scripts/aoc.roc fetch <N>` (or `input` / `sample`). Run from the repo root. Needs `AOC_SESSION` env var or `.aoc-session` file.
- `scripts/aoc.roc` uses the basic-cli platform; its own tests: `roc test scripts/aoc.roc`.
- Run a day: `cd dayN && roc main.roc`. Test the sample `expect`s: `roc test main.roc`.
- `input.txt` / `sample.txt` are embedded at compile time via `import "x.txt" as x : Str`, so both must exist to compile.
- `roc` passes a literal `--` through to the app, so don't use `roc file.roc -- args` (aoc.roc tolerates it anyway).
- Puzzle inputs are gitignored (AoC asks they not be redistributed).
