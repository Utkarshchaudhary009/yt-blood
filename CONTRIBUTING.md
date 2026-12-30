# Contributing to yt-blood

Thank you for contributing. Keep changes small, planned, and verified against
real upstream `yt-dlp` and YouTube transcript behavior.

## Stack and rules

- **Blood only** for the CLI, library, scripts, and tests. Do not add a Python
  or Node runtime.
- Keep pull requests focused and scoped off up-to-date `main`.
- Update `README.md` if you change user-facing flags, behavior, or limitations.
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

Note: `blood-lint.json` keeps `{"allow": ["unwired_export"]}` because 55 public
library and helper functions across `app/*.blood` are exercised directly by
unit tests or exposed for library callers without being reached from
`app/main.blood`.

When touching live download, transcript, search, playlist, or media paths, run
the affected `./yt-blood` command against a live target and verify output files
with `ffprobe` / `ffmpeg -v error`.

## Pull requests

Use `.github/PULL_REQUEST_TEMPLATE.md`: state the problem, the fix, and a
`Verification:` line with the exact commands run. Standalone binaries are built
automatically on every PR and published to the rolling `nightly` release on
every push to `main`.
