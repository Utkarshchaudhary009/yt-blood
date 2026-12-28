# Release audit checklist

This checklist records the P39 final audit for release candidate `yt-blood 0.1.0`.
It audits the planned Blood-native scope; it is not a claim of full live `yt-dlp`
parity.

## Scope and product contract

- [x] One binary (`yt-blood`) and one Blood package (`app`) provide download,
  transcript, and capabilities commands with no Python or Node runtime.
- [x] Mode routing and pipeline order match the product contract in
  `TODO/plan.md` and `README.md`.
- [x] Live download and transcript pipelines remain explicit parity gaps; both
  validate inputs and fail with actionable exit-1 errors after preflight.
- [x] Stable exit codes (`0`, `1`, `2`, `101`) and single-document JSON
  result/error/empty envelopes are documented and tested.
- [x] Diagnostics and JSON errors redact headers, cookies, userinfo, tokens, and
  query signatures.
- [x] Self-update is explicitly refused with no file writes and no network
  request.

## Help and capabilities coverage

- [x] `yt-blood --help` / `-h` exercise the top-level download pipeline and the
  documented options, aliases, presets, batch, and update boundaries.
- [x] `yt-blood transcript --help` / `-h` exercise transcript options, defaults,
  streams, exit codes, and planned gaps.
- [x] `yt-blood capabilities --help` / `-h` exercise the capability report usage.
- [x] `yt-blood capabilities --json` returns the versioned deterministic
  capability report with automation surfaces and honest feature flags.

## Parity and documentation review

- [x] `README.md` status lists P00-P39 and the parity gaps table matches the
  implemented library and CLI boundaries, including unwired live pipelines,
  extractor wave limits, plugin limits, batch stdin refusal, and update refusal.
- [x] `docs/extractor-waves.md` records fixture provenance and per-site gaps for
  both extractor waves.
- [x] `TODO/plan.md` marks P00-P39 complete.
- [x] Every phase P00-P39 has an accepted row with verification evidence in
  `decisions.tsv`.

## Repository hygiene and secrets audit

- [x] `git ls-files` contains no ignored artifacts (`.blood/`, `yt-blood`) and no
  private keys, credentials, tokens, or generated caches.
- [x] High-signal secret patterns (private key headers, cloud access keys, common
  token prefixes, and API key or password assignments) return no repository
  matches.
- [x] Test fixtures use synthetic placeholder URLs and documented fake secrets
  only for redaction tests.

## Verification commands

Run with both Blood 0.0.25 and the CI-pinned Blood 0.0.22 toolchain:

```sh
blood check
blood lint
blood test
blood build app.main -o ./yt-blood
git diff --check
git diff --check origin/main...HEAD
```

P39 verification evidence is recorded in `decisions.tsv`.
