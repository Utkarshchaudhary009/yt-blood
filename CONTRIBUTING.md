# Contributing to yt-blood

Thank you for contributing. Keep changes small, planned, and verified against
real upstream `yt-dlp` and YouTube transcript behavior.

## Stack and rules

- **Blood only** for the CLI, library, scripts, and tests. Do not add a Python
  or Node runtime.
- Work only on planned items in [`TODO/plan.md`](TODO/plan.md). Put unplanned
  ideas in [`TODO/ideas.md`](TODO/ideas.md).
- One task = one PR off up-to-date `main`. Tick its checkbox in `TODO/plan.md`
  and update `README.md` parity gaps in the same PR.
- Record non-obvious choices and verification evidence in `decisions.tsv`
  (`step`, `decision`, `why`, `evidence`, `verdict`).
- Never commit secrets, cookies, tokens, signed URLs, `.blood/`, or `./yt-blood`.

## Local verification

Install the pinned Blood toolchain (`0.0.22`, matching CI):

```sh
curl -fsSLO https://raw.githubusercontent.com/anomalyco/blood/v0.0.22/tools/install/install.sh
sh install.sh --version 0.0.22
export PATH="$HOME/.blood/bin:$PATH"
```

Run the full gate before pushing:

```sh
blood check
blood lint
blood test
blood build --release app.main -o ./yt-blood
git diff --check origin/main...HEAD
```

When touching live download, transcript, search, playlist, or media paths, run
the affected `./yt-blood` command against a live target and verify output files
with `ffprobe` / `ffmpeg -v error`.

## Pull requests

Use `.github/PULL_REQUEST_TEMPLATE.md`: state the problem, the fix, and a
`Verification:` line with the exact commands run. Standalone binaries are built
automatically on every PR and published to the rolling `nightly` release on
every push to `main`.
