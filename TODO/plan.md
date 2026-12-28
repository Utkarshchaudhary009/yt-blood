# Implementation plan

Status: P00-P39 are complete; P40 is complete; P41-P42 are pending.

Every phase is one PR off up-to-date `main`, budgeted at 1 hour or less, and ticks its
checkbox in the same PR. If a phase exceeds that budget, split it and update this file
in a planning PR before starting the work. Unplanned ideas go to `TODO/ideas.md`.

## Product contract

- One binary, `yt-blood`, built from package `app` entry `app.main`.
- Download mode is the default: `yt-blood [options] URL...`.
- Transcript mode is explicit: `yt-blood transcript [options] URL_OR_ID...`.
- One pipeline for both modes: normalize input -> resolve metadata -> select
  formats or tracks -> fetch -> postprocess or format -> render result.
- Smart defaults make the common case work with no flags. Flags stay explicit and
  reversible.
- Humans get concise terminal output. Agents get deterministic structure, stable
  exit codes, and `--json` on every command. Result data goes to stdout; progress
  and diagnostics go to stderr.
- Exit codes: `0` success, `1` expected runtime or partial failure, `2` usage or
  configuration error, `101` internal invariant failure.
- No Python or Node runtime. External media tools such as ffmpeg are optional,
  detected at runtime, and fail with actionable errors when missing.
- Loading, empty, partial, cancellable, and error states must be defined before a
  feature is coded. Failures never leave silently corrupted final files.

## Verification contract

Global gate for every implementation phase:

- `blood check`
- `blood lint`
- `blood test`
- `blood build app.main -o ./yt-blood`
- `git diff --check "$BASE...$HEAD"` for the PR range (or `git diff --cached --check`
  before committing locally)

Each phase PR must show:

1. **Behavior tests**: success, empty, malformed input, failure, and cancellation
   where those states exist. Assert observable CLI, library, file, or JSON behavior.
2. **Boundary safety**: parse URLs, config, cookies, manifests, HTML, JSON, and
   external process output at boundaries; keep internal types typed and exhaustive.
3. **Determinism and isolation**: tests use fixtures, temp directories, and injected
   time, filesystem, network, and process boundaries. No real network, real home
   directory, or external binary is required by the default test suite.
4. **Limits and secrets**: bound response, manifest, playlist, and subprocess sizes
   and durations; redact cookies, tokens, auth headers, and signed URLs from logs,
   errors, and JSON diagnostics; keep output paths traversal-safe.
5. **Parity evidence**: every supported flag or behavior cites a fixture, captured
   upstream output, or upstream source behavior. Unknown behavior is a documented
   gap, not a guess.
6. **UX evidence**: help text explains the pipeline; new states have clear human and
   `--json` output; long work is cancellable.
7. **Docs and trail**: update the README parity table and record a row in
   `decisions.tsv` with exact verification evidence. Tick the phase checkbox in the
   same PR.
8. **PR body**: state the problem, the fix, and a `Verification:` line with the exact
   commands run.

## Architecture map

Add packages only when a phase needs them; do not create empty stubs.

- `app/`: CLI entry, commands, human and JSON rendering.
- `pkg/domain`: target, metadata, format, playlist, transcript, and error models.
- `pkg/config`: options, config files, environment precedence, presets.
- `pkg/net`: HTTP, cookies, headers, proxy, TLS, retry, and bounded I/O.
- `pkg/download`: atomic writer, resume, rate limits, fragment fetching, progress.
- `pkg/extract`: extractor registry, generic extractor, site extractors.
- `pkg/js`: bounded JavaScript lexer, parser, interpreter, and challenge bridge.
- `pkg/select`: format selector, filters, sorting, playlist selection.
- `pkg/template`: output templates and path safety.
- `pkg/transcript`: track selection, fetch, parse, translate, and format.
- `pkg/postproc`: media tools, manifest planning, metadata, sidecars, hooks.
- `pkg/plugin`: extension boundary for Blood-native plugins.
- Tests live beside Blood modules; shared fixtures live under `tests/fixtures`.

## Milestones and phases

| Phase | Est | Depends | Work | Checks and done predicate |
| --- | --- | --- | --- | --- |
| [x] P00 Plan and workspace gate | 1h | - | Write `TODO/plan.md`, `README.md`, `TODO/ideas.md`, `decisions.tsv`, `.gitignore`, and minimal `package.blood` plus `app/main.blood` smoke entry. | Run all four Blood gate commands and `git diff --cached --check`. Done when docs are complete, the smoke binary builds, and `.blood/` and built binaries are ignored. |
| [x] P01 CLI contract, help, version, exits | 1h | P00 | Parse top-level modes and global flags; add `--help`, `-h`, `--version`, `capabilities --json`; implement exit mapping and pipeline help text. | Test help, version, no-arg usage error, unknown command, and JSON capability output. Done when stdout/stderr separation, exit codes, and self-explanatory pipeline help match the contract. |
| [x] P02 Typed option parser | 1h | P01 | Parse long/short flags, `--flag=value`, repeatable flags, negations, `--` separator, positional URLs/IDs, and unknown/invalid option errors without network or filesystem work. | Unit tests cover each grammar form, missing values, conflicts, and repeatable accumulation. Done when parsed options are typed and every failure is an actionable exit-2 error. |
| [x] P03 Error model, exits, redaction | 45m | P01 | Define stable error categories, human formatting, JSON error shape, internal-trap boundary, and secret redaction for headers, cookies, tokens, and query signatures. | Tests inject each category and secret-bearing inputs. Done when exits map to 0/1/2/101 and no secret reaches stdout, stderr, or JSON. |
| [x] P04 Output contract and JSON envelope | 1h | P01 | Define result versus progress streams, JSON envelope/versioning, stable field order, empty states, and single-document behavior per command. | Golden tests run human and `--json` success/empty/error paths. Done when JSON parses deterministically, progress stays on stderr, and human output is concise. |
| [x] P05 Progress and cancellation | 1h | P03 P04 | Add progress model for determinate and indeterminate work, non-TTY concise mode, cancellation handling, and cleanup reporting. | Tests drive fake clock/writer and cancellation at each state. Done when long work is cancellable, output does not interleave, and partial state is cleaned or resumable. |
| [x] P06 Test harness, fixtures, CI | 1h | P01 | Add fixture discovery, temp workspace helpers, fake clock/fs/network/process boundaries, golden helper, and CI workflow running the global gate with `git diff --check "$BASE...$HEAD"` for the PR range. | Harness self-tests prove isolation from real home/network. Done when a clean checkout runs all four Blood commands and the diff-range gate in CI and new phases can reuse fixtures without Python or Node. |
| [x] P07 URL and ID normalization | 45m | P02 | Canonicalize YouTube IDs, watch/youtu.be/shorts/live/embed URLs, playlist URLs, and non-YouTube URLs while preserving the original target. | Table tests cover canonical URLs, mixed input ordering, malformed inputs, and whitespace. Done when output is deterministic and malformed targets fail as usage errors. |
| [x] P08 Config, environment, precedence | 1h | P02 | Define config file discovery/format, environment overrides, CLI precedence, and secret-safe diagnostics. | Tests cover file < env < CLI precedence, invalid config, missing files, and redaction. Done when effective options are deterministic and `--help`/docs match. |
| [x] P09 HTTP client and retries | 1h | P06 P07 | Implement bounded HTTP transport: connect/read timeouts, redirect limits, retry with backoff and Retry-After, range requests, response size caps, and error mapping. | Fake-transport tests cover retryable/non-retryable status, redirect loop, timeout, oversize body, and cancel. Done when requests are bounded, cancellable, and deterministic. |
| [x] P10 Headers, cookies, netrc, geo/TLS | 1h | P09 | Parse Netscape cookies and netrc, merge per-request headers, add proxy/geo/IP/TLS option boundaries, and keep secrets out of logs and errors. | Tests cover cookie parsing, malformed files, header precedence, proxy/TLS validation, and redacted failures. Done when request options are explicit and unsupported TLS cases fail clearly. |
| [x] P11 Atomic download writer and resume | 1h | P09 | Write downloads to temporary files with atomic rename, validate resume ranges, enforce rate limits, handle collisions, and clean partial files on cancel/failure. | Fake-fs, injected-clock, and range-validation tests cover new file, existing complete file, resume, missing/mismatched content range, expected-size enforcement, rate limit, cancel, and collision. Done when no partial file is exposed as final and resume never corrupts data. |
| [x] P12 Output template core and path safety | 1h | P04 | Implement core template fields, sanitization, missing-field policy, path traversal prevention, collision handling, and filename length limits. | Tests cover normal names, separators, `..`, reserved names, long names, empty fields, and collisions. Done when rendered paths stay inside the output root and are deterministic. |
| [x] P13 Advanced templates and naming | 1h | P12 | Add playlist/collection fields, conditionals/alternatives, unicode and restricted-filename modes, and template error reporting. | Fixture table tests compare expected paths and failures. Done when advanced templates are bounded and every unsupported token reports a clear error and README gap if relevant. |
| [x] P14 Format selector parser and selection | 1h | P04 P06 | Define a typed format fixture model; parse selectors such as `best`, combinations, media filters, ext/protocol/id filters, and merge preference; select deterministically or explain no match. | Table tests cover selector grammar, precedence, no-match, and malformed selectors using fixture formats. Done when selection output is deterministic and errors are actionable. |
| [x] P15 Playlist filters, sorting, selection | 1h | P14 | Implement playlist item ranges, match filters, date/age/size filters, sorting, reverse, limits, and empty-result states. | Fixture tests cover each filter, combined filters, invalid values, and empty playlists. Done when selected entries and diagnostics are deterministic. |
| [x] P16 Info, print, simulate, archive | 1h | P12 P14 | Add typed metadata projection, `--dump-json`, `--print`, `--simulate`, and `--download-archive` with read/write error handling. | Golden tests cover metadata JSON, print templates, simulate with zero file writes, archive skip/write, and malformed archive lines. Done when outputs are stable and archive updates are atomic. |
| [x] P17 Extractor registry and generic extractor | 1h | P09 | Define extractor interface, URL routing, typed result/error contract, duplicate detection, and a fixture-backed generic HTML extractor. | Tests cover route selection, unknown URL, extraction failure, and generic page fixtures. Done when new extractors plug in without touching the CLI and errors are actionable. |
| [x] P18 YouTube metadata, formats, playlists | 1h | P17 | Parse player responses, videos, formats, playlists, availability/age/region errors, and map upstream fields into typed models. | Captured fixture tests cover video, playlist, unavailable video, malformed player payload, and format mapping. Done when fixtures pass and parity gaps are recorded. |
| [x] P19 JavaScript challenge parser and evaluator | 1h | P06 | Build a bounded lexer, parser, AST, and interpreter for challenge snippets with step/timeouts and explicit unsupported syntax errors. | Unit tests cover expressions, calls, strings, arrays, objects, operators, malformed input, infinite-loop timeout, and unsupported syntax. Done when evaluation is deterministic and bounded. |
| [x] P20 JS challenge bridge and decipher | 1h | P18 P19 | Add challenge native functions, signature and n-parameter transformation, fixture bridge, and timeout/error mapping into YouTube extraction. | Captured player fixtures compare outputs and bounded failures. Done when required challenge cases reproduce fixture results without external runtimes. |
| [x] P21 YouTube channels, feeds, search, live | 1h | P18 | Add pagination, search, channels, feeds, live/scheduled entries, rate/empty states, and continuation limits. | Fixture tests cover multi-page traversal, continuation loop detection, empty results, and live/scheduled mapping. Done when pagination is bounded and duplicate entries are suppressed deterministically. |
| [x] P22 Extractor auth, cookies, args, consent | 1h | P10 P18 | Thread extractor options, cookie/auth inputs, consent/age/region handling, and login-required errors through the extraction boundary. | Tests cover authenticated fixture path, missing auth, invalid extractor args, and redacted diagnostics. Done when auth failures are actionable and no secret leaks. |
| [x] P23 YouTube subtitle track mapping | 1h | P18 | Map caption tracks and timedtext metadata into a typed transcript source contract with language, kind, format, and availability. | Fixture tests cover manual/auto tracks, translations, missing captions, and malformed metadata. Done when transcript phases consume the fixture without re-parsing player data. |
| [x] P24 Transcript source and track selection | 45m | P07 P23 | Add transcript input parsing, language preference/auto fallback, case handling, missing/empty/disabled caption errors, and track selection. | Table tests cover IDs/URLs, language lists, auto preference, no tracks, and disabled transcripts. Done when selected track or typed error is deterministic. |
| [x] P25 Transcript fetch, parse, translate | 1h | P09 P24 | Fetch timedtext through the bounded HTTP client, parse XML/JSON3 transcript payloads, deduplicate overlaps, preserve timing, and support translation requests. | Fixture tests cover both payload formats, malformed XML/JSON, oversize bodies, retries, translation, and empty segments. Done when segments are ordered and malformed inputs fail at the boundary. |
| [x] P26 Transcript formatters and CLI | 1h | P04 P25 | Implement human text, timestamps, JSON, SRT, and VTT formatters plus smart defaults and transcript option help. | Golden tests cover each format, empty transcript, special characters, and timestamp precision. Done when stdout is clean and determinate, `--json` is stable, and output/exit behavior is documented. |
| [x] P27 HLS and DASH manifest planning | 1h | P09 | Parse media/master playlists and MPD manifests, resolve base URLs, enumerate variants/segments, reject unsupported encryption, and emit a typed plan. | Fixture tests cover variants, relative URLs, byte ranges, malformed manifests, and DRM rejection. Done when plans are deterministic and unsupported manifests fail clearly. |
| [x] P28 Fragment download and decryption | 1h | P11 P27 | Download fragments with bounded concurrency, retry/cancel, ordered assembly, and fixture-backed AES decryption; reject unsafe keys and oversized inputs. | Tests cover concurrency cap, out-of-order completion, retry, cancel cleanup, key errors, and decrypted fixture hashes. Done when assembly order is correct and no temp fragments leak. |
| [x] P29 ffmpeg runner and capability detection | 1h | P06 | Add executable detection/version probing, safe argv construction without shells, bounded output capture, timeout/cancel, and missing-tool errors. | Fake-process tests cover success, missing binary, nonzero exit, timeout, cancel, and argument injection attempts. Done when ffmpeg invocation is shell-free and diagnostics are actionable. |
| [x] P30 Merge, concat, remux, recode, audio extract | 1h | P28 P29 | Implement media operation plans and execution for merge/concat/remux/recode/extract-audio, preserving inputs on failure and cleaning temps. | Fake-runner tests cover each operation plan, failure cleanup, and output collision. Done when plans are deterministic and failed operations never replace existing final files. |
| [x] P31 Sidecars, metadata, chapters, sections | 1h | P12 P30 | Add thumbnail/subtitle sidecars, metadata writing/embedding, chapters, and section splitting/download planning. | Fixture tests cover sidecar names, metadata merge, chapter files, section paths, and missing metadata. Done when generated files are atomic and templates stay traversal-safe. |
| [x] P32 SponsorBlock, postprocessor pipeline, hooks | 1h | P30 | Define ordered postprocessor pipeline, SponsorBlock fixture behavior, `--exec`/hooks contracts, environment hygiene, and cancellation propagation. | Tests cover ordering, hook failure, env redaction, SponsorBlock categories, and cancel. Done when hooks never receive secrets and failures identify the failing stage. |
| [x] P33 External downloaders and advanced downloads | 1h | P11 P29 | Add capability detection and safe argument builders for supported external downloaders, fallback behavior, and advanced download option validation. | Fake-process tests cover available/missing tools, argument quoting, failure fallback, and cancel. Done when external tools are optional and every fallback/error is explicit. |
| [x] P34 Browser cookies and auth sources | 1h | P10 | Add browser cookie source abstraction, profile selection, profile-reader boundaries, auth source errors, and redacted diagnostics. | Fake reader tests cover missing browser/profile, locked store, malformed records, and secret redaction. Done when cookie import is opt-in, bounded, and never logs values. |
| [x] P35 Plugin and custom extractor boundary | 1h | P17 | Define the Blood-native plugin extension boundary, registration validation, ordering, and failure isolation without adding Python or Node loading. | Tests cover registration, duplicate names, invalid plugin output, and isolated failure. Done when extensions cannot bypass boundary limits or leak secrets. |
| [x] P36 Extractor wave protocol and wave 1 | 1h | P35 | Define fixture/captured-parity protocol for site extractors and add pilot fixtures for Vimeo, SoundCloud, and Twitter/X, including honest unsupported cases. | Each pilot has success, empty, and malformed fixtures; protocol doc lists capture source and gaps. Done when all pilots pass offline and unsupported paths error clearly. |
| [x] P37 Extractor wave 2 | 1h | P36 | Add next extractor batch fixtures and implementations for TikTok, Instagram, and Twitch following the wave protocol, with unsupported-path coverage. | Fixture tests cover each site's success, unavailable, malformed, and pagination cases. Done when wave documentation records coverage and remaining gaps. |
| [x] P38 Compatibility, batch, library, update | 1h | P01 P17 | Add compatibility aliases/presets, batch input handling, stable library facade with example usage, and explicit self-update behavior/boundaries. | Tests cover alias mapping, batch empty/error lines, library call behavior, and update refusal/error paths. Done when automation surfaces are documented and deterministic. |
| [x] P39 Final parity, security, docs, release audit | 1h | P01-P38 | Audit product and verification contracts, run the full gate, exercise help on every command, verify README parity gaps, scan for secrets, and confirm decisions log evidence. | All four Blood commands and `git diff --check "$BASE...$HEAD"` pass; parity table matches implemented behavior; no secrets or ignored artifacts are tracked. Done when the release candidate has an honest checklist and no unresolved red checks. |
| [x] P40 Live HTTP transport and YouTube transcript | 1h | P09 P25 P26 | Add shell-free live HTTP/HTTPS transport adapter (`app/live_http.blood`), live YouTube InnerTube player + watch HTML fallback (`app/live_youtube.blood`), and wire `yt-blood transcript` end-to-end with real TLS, retries, cookies, headers, proxy, and formatters. | Tests cover curl config escaping/security, watch HTML extraction, client fallback, LOGIN_REQUIRED mapping, and CLI transcript rendering. Live execution hits YouTube InnerTube cleanly and reports honest errors on datacenter bot-check. |
| [ ] P41 Live YouTube search | 1h | P40 P21 | Add `yt-blood search [--limit N] [--json] QUERY...` and `ytsearchN:` targets wired live to `youtubei/v1/search` with continuation pagination, human table output, and deterministic JSON envelope. | Tests cover CLI/JSON search parsing, pagination, empty results, and error paths. Live execution returns real YouTube video titles, IDs, and URLs. |
| [ ] P42 Live YouTube download | 1h | P40 P11 P14 P16 | Wire default download mode to fetch live player metadata, select best compatible format (progressive MP4/WebM when ffmpeg is absent), render safe output template, stream bytes to `.part` with atomic rename, support `--simulate`, `--dump-json`, `--print`, `--download-archive`, and direct media URL fallback. | Tests cover end-to-end download flow, format selection, archive updates, simulation, and error cleanup. Live download writes a real verified media file. |
