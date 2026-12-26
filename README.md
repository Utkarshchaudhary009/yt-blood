# yt-blood

A Blood-native rewrite of `yt-dlp` and YouTube transcript tooling: one binary,
`yt-blood`, for downloads and transcripts, built for both humans and agents.

The target is feature parity with real `yt-dlp` and transcript use. Behavior is
verified against captured upstream fixtures, not guessed. Current gaps are listed
below and updated in every phase PR.

## Status

P00 (plan and workspace gate), P01 (CLI contract), P02 (typed option parser),
P03 (error model, exits, redaction), P04 (output contract), P05 (progress and
cancellation model), P06 (test harness, fixtures, CI), P07 (URL and ID
normalization), P08 (config, environment, precedence), P09 (bounded HTTP
client and retries), P10 (headers, cookies, netrc, geo/IP/TLS boundaries), and
P11 (atomic download writer and resume), P12 (output template core and path safety),
P13 (advanced templates and naming), P14 (format selector parser and selection),
P15 (playlist filters, sorting, selection), P16 (metadata projection, print,
simulate, archive), P17 (extractor registry and generic HTML extractor),
P18 (YouTube metadata, formats, and playlists), P19 (bounded JavaScript
challenge parser and evaluator), P20 (JS challenge bridge and decipher), P21
(YouTube channels, feeds, search, and live pagination), P22 (extractor auth,
cookies, args, consent, age, region, and login-required boundary), P23
(YouTube subtitle track mapping), and P24 (transcript input and track
selection) are implemented. The binary `yt-blood` provides pipeline-oriented
help, version output,
deterministic `capabilities --json`, top-level download/transcript routing, typed
parsing for long/short flags, `--flag=value`, repeatable headers, negations, and
the `--` separator, plus stable exit codes and structured JSON errors. Each
`--json` command emits one versioned result envelope (`schema_version`, `ok`,
`command`, `empty`, `data`) or one error envelope on stdout; progress and
diagnostics stay on stderr. Error text and JSON redact headers, cookies, tokens,
userinfo, and query signatures. Media download and transcript pipelines are
still planned; invoking them now fails with a clear gap error after targets are
normalized and validated. The P09 HTTP engine implements bounded retries,
redirects, ranges, body caps, timeout mapping, and cancellation over an injected
transport boundary; no live socket/TLS adapter is wired into the CLI yet. P10 adds
explicit request-option boundaries: Netscape cookie and netrc parsing, case-insensitive
header precedence, Basic authorization, proxy/geo/IP validation, and clear failure
for unsupported disabled TLS verification. P11 adds an atomic download writer with
temporary-file renames, validated resume offsets, Content-Range checks,
expected-size enforcement, collision handling, rate-limit delays, and cancellation
cleanup. P12 adds core output templates with %(field)s/%% parsing, sanitization,
missing-field policy, traversal prevention, lexical and filesystem-resolved
containment checks, extension-preserving length limits, and deterministic bounded
collision suffixes. P13 adds playlist/collection fields, alternatives, defaults,
conditionals/replacements, Unicode and restricted filename modes, bounded template
limits, and table-driven fixture coverage; P14 adds a typed format fixture model and
a bounded selector parser/evaluator covering `best`/`worst`, media/index forms,
`all`/`mergeall`, extension/ID fallback, comma/slash/plus precedence, grouping,
merge planning, global filter limits, and numeric/text filters with fractional
numeric precision, using a fixture ordered by upstream `FormatSorter` while the
selector preserves supplied format order. P15 adds bounded playlist selection with
upstream-compatible item ranges, ASCII case-insensitive literal title filters,
date/age/view/size/duration filters, stable sorting, reverse, limits, skip
diagnostics, and explicit empty/error states. P16 adds typed metadata projection
and deterministic JSON output, raw print-template rendering with WHEN stages and
missing-field policies, read-only simulate results, and strict archive parsing,
deduplicating, and atomic rewrite with skip-on-record. P17 adds a typed extractor
interface, priority-based registry with duplicate detection and bounded entries,
URL routing, actionable extraction errors, and a fixture-backed generic HTML
extractor for title/description/poster/duration metadata and video/source/meta
formats. P18 parses YouTube player/playlist metadata, formats, and availability;
P19 and P20 add bounded JavaScript challenge parsing, evaluation, and YouTube
deciphering. P21 adds bounded YouTube feed, search, and channel parsing with
live/scheduled mapping, empty/rate-limit states, deterministic duplicate
suppression, continuation loop detection, and page/entry/token limits through a
caller-driven pager. P22 adds typed extraction options and auth threading:
per-extractor args (`--extractor-args`, config, and environment), parsed
Netscape cookie/netrc/header request inputs, consent cookies, age confirmation
and region controls, authenticated fixture extraction, actionable login-required
errors, YouTube auth/age/region error mapping, and redacted extractor diagnostics.
P23 adds typed transcript source, language, format, kind, and availability models
plus bounded YouTube caption-track and timedtext metadata mapping. P24 adds
transcript input normalization for IDs and URLs with case-insensitive scheme handling, bounded case-insensitive language
preference parsing, deterministic manual-first/auto preference with auto fallback,
and typed missing, empty, disabled, and no-match errors over available, empty,
disabled, and missing caption sources. Templates, format selection, playlist
selection, transcript selection/fetch/format helpers, P16 metadata-output helpers,
P17 extractor helpers, and the P18-P24 YouTube helpers are not wired into the
download or transcript pipelines yet; the CLI validates P16 options, print
templates, and P22 extractor args before reaching the pipeline gap.

- Implementation plan: [`TODO/plan.md`](TODO/plan.md)
- Unplanned ideas: [`TODO/ideas.md`](TODO/ideas.md)
- Decision and verification log: [`decisions.tsv`](decisions.tsv)

## Requirements

- Blood toolchain, verified with `blood 0.0.22`.
- No Python or Node runtime is used for the CLI, library, scripts, or tests.
- ffmpeg and external download helpers are optional runtime tools with explicit
  capability detection and actionable errors.

## Build and checks

```sh
blood check
blood lint
blood test
blood build app.main -o ./yt-blood
git diff --check
```

The built binary and the local `.blood` store are ignored. `package.lock` is kept
when dependencies are added. CI installs pinned Blood 0.0.22 and runs the same
check, lint, test, and build gate plus `git diff --check "$BASE...$HEAD"` for the
PR range.

## Target usage

```sh
yt-blood URL...                         # download with smart defaults
yt-blood transcript URL_OR_ID...        # fetch transcript with smart defaults
yt-blood --json ...                     # deterministic JSON on stdout
yt-blood --help                         # pipeline-oriented help
yt-blood --version                      # print version
yt-blood capabilities --json            # machine-readable feature report
```

Result data goes to stdout; progress, diagnostics, and human-mode errors go to
stderr. With `--json`, the single result or error envelope goes to stdout so
automation can parse one deterministic document. Stable exit codes are `0`
success, `1` expected runtime or partial failure, `2` usage or configuration
error, and `101` internal invariant failure. The P01 CLI shell and P04 output
contract implement these streams, exits, help, version, and capabilities; the
download and transcript pipelines are planned and currently fail with an explicit
gap error.

## Parity gaps

Parity status is tracked honestly until each feature lands. Anything not listed as
implemented is a gap.

| Area | Status | Gaps and risks |
| --- | --- | --- |
| Download CLI and options | P01-P17 implemented; P33, P38 planned | Top-level modes, global flags, help, version, capabilities JSON, exit codes, structured JSON errors, and a versioned single-document result/empty/error envelope exist. Typed option parsing covers long/short flags, `--flag=value`, repeatable headers, boolean negations, conflicts, numeric validation, geo/IP options, and `--`. Config/env layering, target normalization, and request-option validation (cookies, netrc, headers, proxy, geo, IP, TLS boundary) exist; error categories map to exits 1/2/101 and redact secrets. Progress and diagnostics stay on stderr. P11 adds an atomic download writer with temporary-file renames, resume-offset and Content-Range validation, expected-size enforcement before rename, collision suffixes, rate-limit delays, and cancellation cleanup. P12 adds core output template rendering with typed contexts, sanitization of separators/control/reserved names, missing-field policy, traversal and root-containment checks, UTF-8-safe filename and path limits, and deterministic collision suffixes. P13 adds playlist/collection fields, comma alternatives, pipe defaults, ampersand conditionals/replacements applied after alternative selection, Unicode and restricted filename modes, and bounded template validation including sanitized literals, oversized raw field values bounded before rendering with head/tail preservation, and replacement expansion capped independently of path truncation. P14 adds a typed format model and bounded selector parser/evaluator with upstream parity fixture coverage for selector grammar, precedence, fallbacks, merge planning, filters with fractional numeric precision, global filter caps, no-match errors, and malformed input. P15 adds a typed playlist model and bounded selection pipeline covering upstream item-range grammar, title/date/age/view/size/duration filters, stable sorting with missing values last, reverse, limits, skip diagnostics, and empty/error states. P16 adds typed metadata projection (`--dump-json`), raw print templates with WHEN stages (`-O`/`--print` repeatable), read-only `--simulate`, and strict `--download-archive` parsing, dedupe, skip-on-record, and atomic rewrite. P17 adds an extractor interface and registry with priority routing, duplicate detection, bounds, typed extraction errors, and a fixture-backed generic HTML extractor. The template renderer, format selection, playlist selection, P16 metadata-output helpers, and P17 extractor helpers are not wired into the download or transcript pipelines yet; P16 CLI options and print templates are validated before the pipeline gap. The download pipeline is not implemented; invoking a download target fails with a clear gap error. |
| Config, environment, precedence | P08 config; P22 extractor args | Key = value config discovery (`--config-location`, `YT_BLOOD_CONFIG_LOCATION`, XDG/HOME default), `YT_BLOOD_*` environment overrides, and CLI precedence are deterministic. `--ignore-config` skips the file; missing default files are ignored; missing explicit files and invalid keys/values fail as redacted config errors. Secret values never appear in diagnostics. Repeatable `extractor-args` config keys, `YT_BLOOD_EXTRACTOR_ARGS`, and CLI `--extractor-args` values layer through the same precedence and are validated as extractor arguments. |
| URL and ID normalization | P07 targets | Normalizes YouTube video IDs and watch/youtu.be/shorts/live/embed URLs, playlist URLs and list parameters, and non-YouTube http(s) URLs to deterministic canonical targets while preserving the original input and order. Malformed targets fail as usage errors before the pipeline gap. Host extraction and metadata resolution remain planned. |
| Progress and cancellation | P05 model + P11 writer cleanup | A determinate/indeterminate progress model with TTY throttling, non-TTY concise transition lines, cancellation states, cleanup reporting, and fake-clock tests exists. P11 uses cancellation callbacks to remove temporary files, validates response ranges before append, enforces expected sizes before rename, and never exposes partial files as final. It is not wired into the download or transcript pipelines yet because those pipelines are still planned. |
| Test harness and CI | P06 fixtures, workspaces, boundaries, CI | Fixture discovery, exact golden comparison, temp workspace helpers, and fake clock/filesystem/network/process boundaries have self-tests proving no real home or network dependency. CI runs the global gate and PR diff-range check. Simulators are focused boundaries; later phases extend them for HTTP retries, extraction, and subprocess runs. |
| HTTP client and retries | P09 engine + P10 request options; live transport/TLS gap | Bounded client engine maps options to timeouts/retries/redirects/body caps, adds User-Agent and Range headers, retries retryable statuses and transient failures with capped exponential backoff and Retry-After, resolves relative redirects, stops on redirect loops/limits, and returns typed timeout/network/status/oversize/cancel errors. P10 parses Netscape cookies (including HttpOnly domain, path, secure, expiry filtering) and netrc entries, merges default/option/per-request headers case-insensitively, derives Cookie and Basic Authorization headers, validates proxy/geo/IP boundaries, and fails clearly when TLS certificate verification is disabled. Tests are offline and deterministic. A live socket/TLS transport adapter is not implemented or wired into the CLI yet; P11/P25 extend the boundary. |
| Networking, geo, IP, TLS | P10 request boundaries; live adapter planned P11/P25/P34 | Config/env layering, bounded HTTP engine, cookie/netrc parsing, header precedence, proxy URL validation, geo country/IP-block validation, IPv4/IPv6 selection flags, and the TLS verification boundary exist. No live HTTP/TLS adapter, proxy dialing, geo bypass request behavior, or browser cookie import is implemented. Blood TLS/crypto APIs are pre-alpha and unaudited in the 0.0.22 docs; a live TLS adapter must validate them before depending on them. |
| Format selection, filtering, templates, playlists | P12-P15 implemented | Core output template parsing/rendering (`%(field)s`, `%%`), playlist/collection fields, comma alternatives, pipe defaults, ampersand conditionals/replacements, Unicode/restricted filename modes, sanitization, missing-field policy, path-safety checks, length limits, and collision suffixes exist in `app/template.blood`, with table-driven fixtures in `tests/fixtures/templates/advanced_cases.tsv`. P14 adds a typed format model and bounded selector parser/evaluator in `app/formats.blood`, with upstream-generated fixtures in `tests/fixtures/formats/` using upstream `FormatSorter` order and covering `best`/`worst`, media filters and indexes, `all`/`mergeall`, ext/id fallbacks, comma/slash/plus precedence, groups, merge planning, numeric/text filters with fractional precision, global filter caps, no-match errors, malformed selectors, and complexity bounds. P15 adds `app/playlist.blood` and `tests/fixtures/playlists/`, covering upstream `PlaylistEntries` item-range grammar, strict absolute/relative dates with calendar clamping, inclusive date ranges, age/view/size/duration filters, ASCII case-insensitive literal title filters, stable sorting with missing values last in both ascending and descending directions and fixed selection-order tie-breaks, reverse, limits, skip diagnostics, and explicit empty/error states. `SelectedEntry.selection_position` records the position in the expanded selection before sorting/reversing, while `index` is the 1-based playlist index. Templates, format selection, and playlist selection are not wired into the CLI. Parity gaps: regex format filters (`~=`) are rejected explicitly instead of evaluated; upstream `FormatSorter` ranking is not implemented, so the selector preserves supplied format order like upstream `_select_formats` and callers must pass ranked formats; optional `allow_multiple_video_streams`/`allow_multiple_audio_streams` merge flags are not modeled (default upstream deduplication matches); selector evaluation uses the typed format field subset in `Format` (other upstream numeric/text fields are treated as missing); no-match returns an actionable `NoMatch` error rather than an empty selection; malformed selectors are stricter than upstream in places (for example trailing `)` and invalid type/operator combinations report explicit parse errors); nested field paths, slicing, strftime/date modifiers, arithmetic, width/precision conversions, JSON/quoted/list/byte conversions, Unicode normalization, escaped delimiters in defaults/replacements (rejected as UnsupportedSyntax), and live output/print wiring remain planned and currently fail with clear template errors where parsed. Playlist gaps and extensions: no regex `--matchtitle`/`--rejecttitle` or general `--match-filter` expression support (literal ASCII-only case-insensitive title substring only; non-ASCII case variants compare by UTF-8 bytes); `--playlist-random` is not modeled; upstream min/max filesize is enforced by the HTTP downloader on transfer size rather than `_match_entry`, while P15 applies it deterministically to entry metadata; upstream has no generic playlist content sort, and `--max-downloads` aborts after successful downloads while P15 `limit` caps selected entries in the selection pipeline; duration filters, skip diagnostics, out-of-range skipping, and occurrence/entry/spec/filter/title/id/uploader/date-offset caps are explicit deterministic extensions; missing metadata passes each typed filter; absolute dates require four-digit YYYYMMDD years (1000-9999) and relative offsets that resolve outside that year range are rejected. |
| Metadata projection, print, simulate, archive | P16 helpers implemented; pipeline wiring planned | `app/info.blood` defines typed `MediaInfo`/`InfoProjection`, deterministic compact metadata JSON with `Option::None` encoded as `null`, bounded text/ID/extractor/date/playlist validation and strict `YYYYMMDD` calendar dates, raw print-template rendering with `[WHEN:]TEMPLATE`, known WHEN stages, missing-field `NA`/empty/error policies, read-only simulate results, and strict archive parsing with lowercase `<extractor> <id>` lines, CRLF tolerance, blank-line skipping, duplicate suppression, entry/line/file bounds with pre-read bounded file reads, skip-on-record, pre-write byte/entry checks, a persistent `<archive>.lock` advisory lock, and unique atomic staging via `Fs.write_atomic`. `app/options.blood`, `app/config.blood`, and `app/main.blood` add `--dump-json`/`--no-dump-json`, `--simulate`/`--no-simulate`, repeatable `-O`/`--print`, and `--download-archive` with config/env layering and pre-pipeline print validation. Goldens/fixtures live under `tests/fixtures/info/`. The CLI still hits the existing pipeline gap after option parsing because extractor wiring and download wiring are planned P18/P33. Parity gaps and extensions: upstream archive loading strips permissive lines and appends after download, while P16 validates lines (reporting line-numbered malformed-line errors), dedupes on load, serializes updates through a persistent `<archive>.lock` sidecar, and atomically rewrites with a trailing newline; upstream preserves existing file bytes/formatting more loosely and has no equivalent `--no-dump-json` negation; metadata projection exposes only the typed P16 field subset and rejects invalid calendar dates or out-of-range playlist indexes; print rendering supports only the documented field subset and WHEN parsing (no live per-stage playlist/video event loop yet); archive recording is a helper and not called by a download pipeline yet. |
| Extractors | P17 registry + generic HTML extractor; P18 YouTube parser; P22 auth/options boundary; P35-P37 planned | `app/extractors.blood` defines `Extractor`, `ExtractionInput`, `ExtractionOptions`, `ExtractorArgs`, `ExtractConsent`, `ExtractedFormat`, `ExtractedMedia`, typed `ExtractError`/`ExtractErrorKind`, and a bounded `ExtractorRegistry` with validated keys/names, duplicate detection, priority ordering, deterministic tie-breaking, a public registration/routing/extraction API, and a built-in generic extractor. The generic HTML extractor parses bounded HTML with detached/script/style/comment/title handling, `<meta>` title/description/author/duration/image and Open Graph/Twitter video fields, `<video>`/`<source>` URLs, relative URL resolution with case-insensitive HTTP(S) scheme normalization, named/numeric entity decoding with replacement of out-of-range code points, scheme/HLS protocol derivation, MIME/duration/dimension parsing, duplicate format suppression, and actionable malformed-input/length/missing-media errors. P22 adds bounded `--extractor-args` parsing, config/env layering, request auth/cookie/netrc/header resolution, consent cookies, age/region controls, `extract_with_options`, `extraction_authenticated`, actionable `LoginRequired`/`AgeRestricted`/`RegionBlocked`/`InvalidAuth` errors, YouTube error mapping, and redacted extractor/plugin diagnostics. Fixture tests cover routing, registry validation/limits, full and minimal pages, entity decoding, malformed HTML, validation, plugin failure mapping, authenticated extraction, missing auth, invalid args, and secret redaction under `tests/fixtures/extractors/`. Not wired into the CLI yet. Parity gaps: no site-specific extractors are wired yet (the P18 YouTube parser is library-only and not registered as an extractor); generic extraction intentionally covers a bounded HTML subset rather than upstream `GenericIE` (no JSON-LD, embedded player/KVS/JWPlayer extraction, arbitrary link scanning, or full HTML5/Python entity table); no live network fetch in the extractor boundary yet; auth inputs are explicit request/cookie/netrc inputs and browser cookie import remains planned P34; unsupported or unknown routes fail with typed errors. Only pilot extractor waves are scheduled so far; the long-tail catalog must be added wave by wave with offline fixtures and documented gaps. |
| YouTube metadata, formats, playlists, captions | P18 parser helpers + P23 subtitle mapping implemented; pipeline wiring planned | `app/youtube.blood` defines typed `YoutubeThumbnail`, `YoutubeFormat`, `YoutubeVideo`, and `YoutubePlaylist` models, bounded `parse_player_response` and `parse_playlist_initial_data`, `format_to_generic` mapping, MIME/codec parsing, quality/format-note mapping, date/count/duration parsing, playability classification, thumbnail collection, modern `lockupViewModel` and classic `playlistVideoRenderer` traversal, and availability/age/region/login/live classification. `app/youtube_tests.blood` 16 tests cover `player_video`, `player_metadata`, `player_unavailable`, `player_malformed`, `player_captions`, `player_malformed_captions`, `playlist`, and `playlist_classic` fixtures plus inline manifest-only, caption metadata precedence and host validation, exact-limit caption bounds, malformed-caption precedence, and age/region/login/live playability cases; sanitized fixtures live under `tests/fixtures/youtube/`. P20 adds `decipher_format`, `decipher_formats`, and `decipher_video` to apply signature and `n` transformations through the bounded JS bridge with typed cipher/timeout/unsupported/failed errors, reusing one prepared challenge program across formats and marking deciphered formats idempotently. P23 adds `app/transcript.blood` typed `TranscriptSource`, `TranscriptTrack`, `TranscriptLanguage`, `TranscriptKind`, `TranscriptFormat`, and `TranscriptAvailability` models plus `app/youtube_transcripts.blood` bounded `parse_transcript_source` mapping manual/auto/unknown tracks, explicit and query timedtext formats (with `srv1` default), scheme-normalized host-validated caption URLs, strict text labels, `translationLanguages`, track availability, and missing captions into `YoutubeVideo.transcript`; malformed caption metadata fails as `InvalidPayload`, including before the no-formats check. Not wired into extractors or CLI yet. Parity gaps: deciphered URL transformation is library-only and downloads remain planned (P33); P18 playlist parsing does not itself traverse continuations (P21 provides a generic caller-driven pager); P22 adds auth/cookies/consent/age/region threading and login-required mapping at the extraction boundary (YouTube parser pipelines remain unwired); transcript fetch, parsing, translation, and formatters remain planned P25-P26; generic extraction does not yet call the YouTube parser; raw captures were sanitized; age/region/login/live classification is unit-tested through inline playability payloads; some modern lockups in raw captures lack title/channel and fall back to `contentId`. |
| YouTube channels, feeds, search, live | P21 library helpers implemented; pipeline wiring planned | `app/youtube_feeds.blood` defines typed `YoutubeFeedEntry`/`YoutubeFeedPage`/`YoutubeChannelPage`/`FeedPager` models, `FeedEntryKind`, `FeedPaginationOptions`, `FeedStopReason`, and public `parse_feed_response`, `parse_search_response`, `parse_continuation_response`, `parse_channel_response`, `feed_pager_new`, `feed_pager_accept`, `feed_pager_has_next`, `feed_pager_next_token`, and `feed_pager_page` helpers. Parsing maps video, live, scheduled, channel, playlist, classic, and lockup renderers; overlay/badge/upcoming live and scheduled markers; channel metadata, counts, handle, and thumbnails; rate-limit alerts; and empty-result notices. Limits cover response bytes (`MAX_FEED_BYTES`), entries (`MAX_FEED_ENTRIES`), pages (`MAX_FEED_PAGES`), and continuation bytes (`MAX_FEED_CONTINUATION_BYTES`), with per-pager options, deterministic first-occurrence duplicate suppression, continuation loop detection, and typed stop reasons (`Complete`, `Empty`, `MaxPages`, `MaxEntries`, `ContinuationLoop`, `ContinuationTooLarge`, `RateLimited`). `app/youtube_feeds_tests.blood` 7 tests cover sanitized search/feed/channel/alternate-renderer fixtures, multi-page traversal with duplicate suppression, continuation loops, first-token selection, page/entry/token bounds, empty, root/nested rate-limited states, channel metadata/counts/thumbnails, video descriptions, overlay/badge live and scheduled mapping for video and lockup renderers, classic/lockup channel IDs and thumbnails, microformat channel fallback, and error mapping. Fixtures live under `tests/fixtures/youtube/`. Not wired into extractors or CLI yet. Parity gaps: no live network feed fetch or extraction boundary integration; parser covers the documented modern/classic renderer and alert/empty subset rather than every YouTube UI variant; localized subscriber/video count labels are not parsed; continuation paging is caller-driven and not wired into P18 playlist extraction or CLI; search filters/sorting and channel tab selection are not implemented. |
| JavaScript challenges | P19 bounded parser/evaluator + P20 bridge implemented; extraction wiring planned | `app/js.blood` defines a bounded JavaScript lexer, recursive-descent parser, typed AST, and step-limited interpreter with explicit `InvalidToken`/`MalformedInput`/`UnsupportedSyntax`/`TooComplex`/`Timeout`/`RecursionLimit`/`UnknownIdentifier`/`RuntimeError`/`TypeError` errors and configurable source/token/AST/string/step/call/array/object limits. The supported subset covers literals, identifiers, arrays, objects, member/index access, arithmetic/comparison/logical/assignment/update operators, conditional expressions, functions and calls, `var`/`let`/`const`, `if`/`else`, `while`, `for`, `return`, `break`, `continue`, comments, and simple string escapes; unsupported keywords/operators/template literals/arrows fail explicitly. `app/js_tests.blood` 21 tests cover lexer/parser structure, precedence, numeric/boolean/string/array/object evaluation, mutations, single-evaluation assignment targets, evaluated assignment references across RHS rebinds, calls/recursion/arguments, hoisting, line-terminated `return` and postfix updates, loops/updates, malformed input, runtime failures, deterministic timeout/recursion/limit errors, bounded runtime string conversion, configurable token/AST/string bounds, unsupported syntax, determinism, and P20 native globals/methods, `evaluate_function`, edge-case base-36 `parseInt`/URI/split/splice/`fromCharCode` behavior, step-bounded native searches, and prepared-program step preservation. `app/challenge.blood` adds bounded cipher parsing, challenge function execution, signature and `n` transformation, and a fixture bridge; `app/challenge_tests.blood` 9 tests cover fixture cipher outputs, direct URL `n` transformation, malformed/oversized cipher input, form/URL encoding and `sp` validation, fragment-preserving query edits, prepared-program reuse, lazy preparation, URL authority/size validation, unsupported syntax, script errors, invalid results, timeouts, YouTube error mapping, and idempotent decryption using sanitized `tests/fixtures/youtube/challenge_player.js` and `challenge_player.json`. Parser token checks were also hardened so string literals such as `"-"`, `"!"`, and `"?"` are not mistaken for operators. Library-only: not yet registered as an extractor or wired into the CLI pipeline. Parity gaps: no lexical closures (`this`, `new`, and prototypes are unsupported; calls inherit a cloned caller environment), native built-ins are limited to `parseInt`, `decodeURIComponent`, `encodeURIComponent`, `String.fromCharCode`, and selected string/array methods, query-string cipher inputs only (JSON cipher form unsupported), no regex/template literals/arrow functions/`switch`/`try`/bitwise/async/await, strings are byte-indexed with byte lengths rather than UTF-16 code units, arrays/objects are value-copied and compare structurally rather than by reference (no mutation visibility through aliases), only simple string escapes are accepted, and timeouts use a deterministic step budget rather than wall-clock time. |
| Transcripts | P01 transcript shell + P23 mapping + P24 selection; planned P25-P26 | The `transcript` mode and help exist. P23 maps YouTube caption tracks and timedtext metadata into typed transcript source, track, language, kind, format, and availability models exposed on `YoutubeVideo.transcript`, with fixture coverage for manual/auto tracks, translations, missing captions, malformed metadata, and query fallbacks. P24 adds transcript input parsing for IDs/URLs, bounded case-insensitive comma-separated language preference lists, deterministic language-order selection with manual preference/auto fallback or `prefer_auto`, and typed missing/empty/disabled/no-match errors; `app/transcript_tests.blood` has 11 tests covering input/URL tables, language lists and bounds, selection preferences, caption states, and player-response availability mapping. Fetch, parsing, translation, and formatters are not implemented; invoking `transcript` fails with a clear gap error. Parity gap: language preferences are exact code matches (case-insensitive, `_` folded to `-`), not yt-dlp regex language patterns. |
| HLS, DASH, fragments, media processing | Planned P27-P33 | No manifest parsing, fragment fetching, ffmpeg integration, sidecars, or postprocessing exists yet. |
| Plugins, library facade, automation, updates | Planned P35, P38 | No extension boundary, library usage, batch mode, compatibility aliases, or update behavior exists yet. |

When upstream behavior is not reproduced, the CLI must fail with a clear error and
the gap must be added to this table in the same PR.

## Repository rules

See [`AGENTS.md`](AGENTS.md). Work only on planned phases, land one phase per PR,
run all four Blood checks before pushing, and record decisions and verification
evidence in `decisions.tsv`.
