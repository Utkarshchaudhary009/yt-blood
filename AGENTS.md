# yt-blood

Blood-native rewrite of `yt-dlp` and YouTube transcripts. Every feature from both,
with the best possible experience for humans and agents.

## Rules

- Use Blood for the CLI, library, scripts, and tests. Never add a Python or Node runtime.
- Work only on planned work in `TODO/plan.md`. Unplanned ideas go to `TODO/ideas.md`.
- Match upstream behavior from real `yt-dlp` and transcript use, not guesses. List parity gaps in the README.
- Never push red or unverified work. `blood check`, `blood lint`, `blood test` and `blood build` must pass.
- One task is one PR off up-to-date `main`; tick its checkbox in `TODO/plan.md` in the same PR.
- The PR body states the problem, the fix, and a `Verification:` line with the exact commands run.
- `main` is protected by convention: only bootstrap the empty repository; every later change lands by PR.
- Keep secrets out of the repository and out of logs.
- Record choices and verification evidence in `decisions.tsv` (TSV: step, decision, why, evidence, verdict).

## UX

- One binary for downloads and transcripts. Smart defaults make the common case work with no flags; flags stay explicit and reversible.
- Humans get clean, concise, terminal-native output. Agents get deterministic structure, stable exit codes, and `--json` on every command.
- Show progress for long work, make it cancellable, and write clear, actionable errors. Define loading, empty, and error states before coding.
- Minimize choices and configuration. The help text must explain the pipeline on its own.

## Toolchain

- Blood toolchain docs: `blood guide`, `blood guide std`, `blood --help`.
- The `.blood` store is local and ignored; `package.lock` pins dependencies.
