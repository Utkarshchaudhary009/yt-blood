# yt-blood

Blood-native rewrite of `yt-dlp` and YouTube transcripts. One binary for
downloads, transcripts, search, playlists, and channels — built for both humans
and AI agents.

## Rules

- Use Blood for the CLI, library, scripts, and tests. Never add a Python or Node runtime.
- Match upstream behavior from real `yt-dlp` and transcript use, not guesses. Document capabilities and limitations accurately in `README.md`.
- Never push red or unverified work. `blood check`, `blood lint`, `blood test`, and `blood build` must pass before pushing.
- Keep one focused task per pull request off up-to-date `main`. Never push directly to `main`.
- Use `.github/PULL_REQUEST_TEMPLATE.md` for PRs: state the problem, the fix, and a `Verification:` line with the exact commands run.
- Keep secrets, cookies, tokens, and signed URLs out of the repository and out of logs.

## UX

- One binary for downloads and transcripts. Smart defaults make the common case work with no flags; flags stay explicit and reversible.
- Humans get clean, concise, terminal-native output. Agents get deterministic structure, stable exit codes, and `--json` on every command.
- Show progress for long work, make it cancellable, and write clear, actionable errors. Define loading, empty, and error states before coding.
- Minimize choices and configuration. The help text must explain the pipeline on its own.

## Toolchain

- Blood toolchain docs: `blood guide`, `blood guide std`, `blood --help`.
- The `.blood` store is local and ignored; `package.lock` pins dependencies.
