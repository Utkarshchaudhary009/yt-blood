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
(YouTube subtitle track mapping), P24 (transcript input and track
selection), P25 (transcript fetch, parsing, and translation), P26
(transcript formatters, options, and help), P27 (HLS and DASH manifest
planning), P28 (fragment download and AES-128-CBC decryption), P29 (ffmpeg
runner and capability detection), P30 (merge, concat, remux, recode, and
audio-extract media operations), P31 (thumbnail/subtitle sidecars, metadata
and chapter files, and section and metadata-embedding plans), P32 (ordered
postprocessor pipeline, SponsorBlock editing, and hook contracts), P33
(external downloader specs, safe argv builders, probing, explicit fallback,
and advanced download option validation), and P34 (browser cookie source
parsing, profile selection, reader boundary, and redacted diagnostics) are
implemented. The binary `yt-blood` provides pipeline-oriented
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
disabled, and missing caption sources. P25 adds bounded timedtext fetching
through the P09 HTTP boundary, XML srv1/srv2/srv3 and JSON3 parsing, overlap
ordering and deduplication, translation request validation, and typed
fetch/timing/payload errors. P26 adds deterministic text, timestamps, JSON
(`schema_version: 1` envelope), SRT, and VTT formatters with golden fixtures,
smart defaults (`text`, or `json` with `--json`), `--lang`/`--prefer-auto`/
`--no-prefer-auto`/`--translate`/`--transcript-format` CLI/config/env options,
and updated transcript help documenting output streams and exit codes. P27 adds
HLS/DASH manifest planning with URL resolution, byte ranges, and DRM rejection,
and P28 adds bounded concurrent fragment downloading, retry/backoff/cancel
cleanup, streamed ordered assembly, and pure-Blood AES-128-CBC decryption. P29
adds shell-free ffmpeg/ffprobe version and `-encoders` capability probing,
validated argv builders (path builders reject every ffmpeg protocol prefix and
all builders reject control bytes), bounded output capture, timeout/cancel
handling, and redacted diagnostics. P30 adds deterministic merge, concat,
remux, recode, and extract-audio plans plus staged fake-runner execution:
exclusive 0700 sibling work directories with staging files reserved via
`ReadWriteCreateNew`, no-replace hard-link publication, collision suffixes,
escaped concat lists with working-directory-resolved inputs, input
preservation, and temporary cleanup attempted on failure or cancellation, with
cleanup failures surfaced as errors. P31 adds traversal-safe sidecar path
planning for thumbnails, subtitles, descriptions, info JSON, and chapters;
atomic sidecar writes; metadata TSV parsing/merge and FFmetadata rendering;
chapter validation; section range parsing and section plans; and metadata
embedding plans with tag or chapter-file arguments. P32 adds an ordered
postprocessor pipeline with deterministic hook slots (`before_dl`, `after_dl`,
`after_move`, `after_video`) around SponsorBlock, media, metadata, and sidecar
stages; SponsorBlock category validation (`all`, deduplication, mark/remove
conflict rejection), bounded JSON segment parsing, and sorted edit selection;
shell-free hook tokenization and placeholder validation; filtered and redacted
hook environments; and typed stage failures with cancellation propagation.
P33 adds external downloader specs and protocol/path selection for native,
aria2c, curl, wget, httpie, and axel; shell-free `--downloader-args`
tokenization; safe argv builders with protocol and argument validation; HTTP
chunk-size and fragment-concurrency bounds; fake-process capability probing;
and explicit missing/failure fallback policies with cancellation never falling
back. P34 adds bounded `BROWSER[+KEYRING][:PROFILE][::CONTAINER]` source
parsing, deterministic profile selection, a typed reader boundary for
profiles/cookies, conversion to bounded `CookieJar` records, and redacted
auth-source diagnostics; browser cookie import remains opt-in and is not
wired into live extraction. P35 adds a Blood-native plugin boundary with bounded
plugin metadata and extractor-contribution validation, deterministic
priority/name ordering, atomic registration, isolated failures, and redacted
diagnostics; plugins are Blood callbacks and no Python or Node loading is
supported. P36 adds the extractor wave fixture/captured-parity protocol in
[`docs/extractor-waves.md`](docs/extractor-waves.md) and offline Vimeo,
SoundCloud, and Twitter/X pilot extractors registered above the generic
extractor, with success, empty, malformed, and unsupported-path fixture coverage.
P37 adds the second wave with offline TikTok, Instagram, and Twitch extractors,
paginated API/GraphQL page parsing through `extract_page_list`, and synthetic
success, unavailable/empty, malformed, pagination, and unsupported-path fixtures.
P38 adds compatibility aliases (`--skip-download`, `-j`, `--no-check-certificate`),
deterministic presets (`--preset agent|audio|best|metadata|transcript`, with the
last preset winning and explicit commands overriding ambient transcript presets),
bounded `-a`/`--batch-file` target input, an explicit `--update` refusal boundary
with no writes or network, and a stable `app.library` facade for request planning
and offline extraction. P39 completes the final parity, security, documentation,
and release audit; the release-candidate checklist is in
[`docs/release-audit.md`](docs/release-audit.md). P40 wires live YouTube
transcript extraction end-to-end (`yt-blood transcript <URL_OR_ID>`) using a
shell-free `curl` transport in `app/live.blood` over YouTube's Innertube player
API and timedtext endpoints; P41 adds live YouTube search (`yt-blood search
"<query>"`) over Innertube `/youtubei/v1/search` reusing P21 parsing; and P42
wires live progressive video+audio YouTube downloads (`yt-blood <URL_OR_ID>`)
over Innertube `/youtubei/v1/player` + P18 parsing + atomic temp-to-final
`curl` download. The fresh 6-phase plan in [`TODO/plan.md`](TODO/plan.md)
(with prior P00-P42 archived in [`docs/plan-archive-p00-p42.md`](docs/plan-archive-p00-p42.md))
starts at Phase 1: live `-F`/`--list-formats`, `--list-subs`,
`transcript --list`, `search --limit N`, and `ytsearchN:`/`ytsearchall:` with
Innertube continuation pagination.
Templates, format selection, playlist selection, P16 metadata-output
helpers, P17 extractor helpers, P18-P22 YouTube helpers, P27-P30
manifest/fragment/ffmpeg/media helpers, P31 sidecar/metadata
helpers, P32 postprocessor/hook helpers, P33 external downloader/advanced
option helpers, P34 browser cookie helpers, P35 plugin helpers, P36-P37 pilot
extractor helpers, and P38 library planning/extraction helpers are not wired to live download extraction yet; the CLI validates P16 options, print templates, P22 extractor
args, P26 transcript options, P32 SponsorBlock/hook options, P33
downloader/chunk/fragment options, P34 browser cookie source specs, and P38
compatibility, batch-file, and update inputs; P42 handles live progressive YouTube video+audio downloads directly.

- Implementation plan: [`TODO/plan.md`](TODO/plan.md)
- Unplanned ideas: [`TODO/ideas.md`](TODO/ideas.md)
- Decision and verification log: [`decisions.tsv`](decisions.tsv)

## Requirements

- Blood toolchain, verified with `blood 0.0.25`.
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
yt-blood --preset agent URL...          # JSON output, no progress (agent preset)
yt-blood -a targets.txt                 # read targets from a bounded batch file
yt-blood --update                       # explicit refusal; no writes or network
```

## Library usage

The stable library facade lives in `app/library.blood` without a Python or Node
runtime. It plans requests deterministically and runs offline extractor fixtures:

```blood
let info = app.library.info()
let plan = app.library.plan_request(["--preset", "agent", "dQw4w9WgXcQ"], [])?
let media = app.library.extract_offline("https://vimeo.com/123456789", .Some("text/html"), body)?
let page = app.library.extract_page_offline("tiktok", .Some("application/json"), body)?
```

`plan_request` applies aliases/presets, loads `-a`/`--batch-file` paths in
addition to supplied batch text, validates batch content, refuses update
requests, and returns canonical targets. Batch files are bounded UTF-8 line
lists; blank lines and `#` comments are skipped, stdin (`-`) is rejected, and
errors report file index and line number without echoing target text. `--update`
always fails with an actionable refusal: it performs no file writes and makes no
network request. Live network extraction remains a pipeline gap.

Result data goes to stdout; progress, diagnostics, and human-mode errors go to
stderr. With `--json`, the single result or error envelope goes to stdout so
automation can parse one deterministic document. Stable exit codes are `0`
success, `1` expected runtime or partial failure, `2` usage or configuration
error, and `101` internal invariant failure. The P01 CLI shell and P04 output
contract implement these streams, exits, help, version, and capabilities;
P40-P42 wire live YouTube transcript, search, and progressive video+audio
download end-to-end.

## Parity gaps

Parity status is tracked honestly until each feature lands. Anything not listed as
implemented is a gap.

| Area | Status | Gaps and risks |
| --- | --- | --- |
| Download CLI and options | P01-P17, P32-P34, and P38 preflight implemented | Top-level modes, global flags, help, version, capabilities JSON, exit codes, structured JSON errors, and a versioned single-document result/empty/error envelope exist. Typed option parsing covers long/short flags, `--flag=value`, repeatable headers, boolean negations, conflicts, numeric validation, geo/IP options, and `--`. Config/env layering, target normalization, and request-option validation (cookies, netrc, headers, proxy, geo, IP, TLS boundary) exist; error categories map to exits 1/2/101 and redact secrets. Progress and diagnostics stay on stderr. P11 adds an atomic download writer with temporary-file renames, resume-offset and Content-Range validation, expected-size enforcement before rename, collision suffixes, rate-limit delays, and cancellation cleanup. P12 adds core output template rendering with typed contexts, sanitization of separators/control/reserved names, missing-field policy, traversal and root-containment checks, UTF-8-safe filename and path limits, and deterministic collision suffixes. P13 adds playlist/collection fields, comma alternatives, pipe defaults, ampersand conditionals/replacements applied after alternative selection, Unicode and restricted filename modes, and bounded template validation including sanitized literals, oversized raw field values bounded before rendering with head/tail preservation, and replacement expansion capped independently of path truncation. P14 adds a typed format model and bounded selector parser/evaluator with upstream parity fixture coverage for selector grammar, precedence, fallbacks, merge planning, filters with fractional numeric precision, global filter caps, no-match errors, and malformed input. P15 adds a typed playlist model and bounded selection pipeline covering upstream item-range grammar, title/date/age/view/size/duration filters, stable sorting with missing values last, reverse, limits, skip diagnostics, and empty/error states. P16 adds typed metadata projection (`--dump-json`), raw print templates with WHEN stages (`-O`/`--print` repeatable), read-only `--simulate`, and strict `--download-archive` parsing, dedupe, skip-on-record, and atomic rewrite. P17 adds an extractor interface and registry with priority routing, duplicate detection, bounds, typed extraction errors, and a fixture-backed generic HTML extractor. The template renderer, format selection, playlist selection, P16 metadata-output helpers, and P17 extractor helpers are not wired into the download or transcript pipelines yet; P16 CLI options and print templates are validated before the pipeline gap. P32 adds repeatable `--sponsorblock-mark`/`--sponsorblock-remove` and `--exec`/`--exec-before-download` flags with config/env layering, validated before the pipeline gap. P33 adds repeatable `--downloader` specs (`[PROTO:][NAME][:PATH]`, protocol-specific selection, path inference, native/aria2c/curl/wget/httpie/axel validation), repeatable `--downloader-args NAME:ARGS` shell-free tokenization and argv builders with user-argument validation, `--http-chunk-size` parsing with K/M/G/T suffixes, and `-N`/`--concurrent-fragments` bounds (1-64) with config/env layering, all validated before the pipeline gap. P34 adds `--cookies-from-browser` (`BROWSER[+KEYRING][:PROFILE][::CONTAINER]`) with config/env layering and pre-gap source-spec validation. P38 adds compatibility aliases (`--skip-download` -> `--simulate`, `-j` -> `--dump-json`, `--no-check-certificate` -> `--no-check-certificates`), presets (`agent`, `audio`, `best`, `metadata`, `transcript`), bounded repeatable `-a`/`--batch-file` input, and `-U`/`--update`/`--no-update` refusal boundaries with config/env layering and pre-gap validation. The P42 live download pipeline handles single progressive video+audio YouTube downloads; adaptive muxing, JS cipher deciphering, playlists, and non-YouTube live extractors remain parity gaps. |
| Config, environment, precedence | P08 config; P22 extractor args; P38 preset/batch/update keys | Key = value config discovery (`--config-location`, `YT_BLOOD_CONFIG_LOCATION`, XDG/HOME default), `YT_BLOOD_*` environment overrides, and CLI precedence are deterministic. `--ignore-config` skips the file; missing default files are ignored; missing explicit files and invalid keys/values fail as redacted config errors. Secret values never appear in diagnostics. Repeatable `extractor-args` config keys, `YT_BLOOD_EXTRACTOR_ARGS`, and CLI `--extractor-args` values layer through the same precedence and are validated as extractor arguments. P38 adds `preset`, repeatable `batch-file`, and boolean `update` config keys plus `YT_BLOOD_PRESET`, `YT_BLOOD_BATCH_FILE`, and `YT_BLOOD_UPDATE`. |
| URL and ID normalization | P07 targets | Normalizes YouTube video IDs and watch/youtu.be/shorts/live/embed URLs, playlist URLs and list parameters, and non-YouTube http(s) URLs to deterministic canonical targets while preserving the original input and order. Malformed targets fail as usage errors before the pipeline gap. Host extraction and metadata resolution remain planned. |
| Progress and cancellation | P05 model + P11 writer cleanup | A determinate/indeterminate progress model with TTY throttling, non-TTY concise transition lines, cancellation states, cleanup reporting, and fake-clock tests exists. P11 uses cancellation callbacks to remove temporary files, validates response ranges before append, enforces expected sizes before rename, and never exposes partial files as final. It is not wired into the P42 live curl download path yet. |
| Test harness and CI | P06 fixtures, workspaces, boundaries, CI | Fixture discovery, exact golden comparison, temp workspace helpers, and fake clock/filesystem/network/process boundaries have self-tests proving no real home or network dependency. CI runs the global gate and PR diff-range check. Simulators are focused boundaries; later phases extend them for HTTP retries, extraction, and subprocess runs. |
| HTTP client and retries | P09 engine + P10 request options; live transport/TLS gap | Bounded client engine maps options to timeouts/retries/redirects/body caps, adds User-Agent and Range headers, retries retryable statuses and transient failures with capped exponential backoff and Retry-After, resolves relative redirects, stops on redirect loops/limits, and returns typed timeout/network/status/oversize/cancel errors. P10 parses Netscape cookies (including HttpOnly domain, path, secure, expiry filtering) and netrc entries, merges default/option/per-request headers case-insensitively, derives Cookie and Basic Authorization headers, validates proxy/geo/IP boundaries, and fails clearly when TLS certificate verification is disabled. Tests are offline and deterministic. A live socket/TLS transport adapter is not implemented or wired into the CLI yet; P11/P25 extend the boundary. |
| Networking, geo, IP, TLS | P10 request boundaries + P34 browser cookie reader boundary; live adapter planned P11/P25 | Config/env layering, bounded HTTP engine, cookie/netrc parsing, header precedence, proxy URL validation, geo country/IP-block validation, IPv4/IPv6 selection flags, and the TLS verification boundary exist. P34 adds browser cookie source parsing, profile selection, bounded profile/cookie reader boundary, `CookieJar` conversion, and redacted auth-source errors, exposed through `--cookies-from-browser` preflight. No live HTTP/TLS adapter, proxy dialing, geo bypass request behavior, or live browser cookie store reader is implemented or wired into extraction yet. Blood TLS/crypto APIs are pre-alpha and unaudited in the 0.0.22 docs; a live TLS adapter must validate them before depending on them. |
| Format selection, filtering, templates, playlists | P12-P15 implemented | Core output template parsing/rendering (`%(field)s`, `%%`), playlist/collection fields, comma alternatives, pipe defaults, ampersand conditionals/replacements, Unicode/restricted filename modes, sanitization, missing-field policy, path-safety checks, length limits, and collision suffixes exist in `app/template.blood`, with table-driven fixtures in `tests/fixtures/templates/advanced_cases.tsv`. P14 adds a typed format model and bounded selector parser/evaluator in `app/formats.blood`, with upstream-generated fixtures in `tests/fixtures/formats/` using upstream `FormatSorter` order and covering `best`/`worst`, media filters and indexes, `all`/`mergeall`, ext/id fallbacks, comma/slash/plus precedence, groups, merge planning, numeric/text filters with fractional precision, global filter caps, no-match errors, malformed selectors, and complexity bounds. P15 adds `app/playlist.blood` and `tests/fixtures/playlists/`, covering upstream `PlaylistEntries` item-range grammar, strict absolute/relative dates with calendar clamping, inclusive date ranges, age/view/size/duration filters, ASCII case-insensitive literal title filters, stable sorting with missing values last in both ascending and descending directions and fixed selection-order tie-breaks, reverse, limits, skip diagnostics, and explicit empty/error states. `SelectedEntry.selection_position` records the position in the expanded selection before sorting/reversing, while `index` is the 1-based playlist index. Templates, format selection, and playlist selection are not wired into the CLI. Parity gaps: regex format filters (`~=`) are rejected explicitly instead of evaluated; upstream `FormatSorter` ranking is not implemented, so the selector preserves supplied format order like upstream `_select_formats` and callers must pass ranked formats; optional `allow_multiple_video_streams`/`allow_multiple_audio_streams` merge flags are not modeled (default upstream deduplication matches); selector evaluation uses the typed format field subset in `Format` (other upstream numeric/text fields are treated as missing); no-match returns an actionable `NoMatch` error rather than an empty selection; malformed selectors are stricter than upstream in places (for example trailing `)` and invalid type/operator combinations report explicit parse errors); nested field paths, slicing, strftime/date modifiers, arithmetic, width/precision conversions, JSON/quoted/list/byte conversions, Unicode normalization, escaped delimiters in defaults/replacements (rejected as UnsupportedSyntax), and live output/print wiring remain planned and currently fail with clear template errors where parsed. Playlist gaps and extensions: no regex `--matchtitle`/`--rejecttitle` or general `--match-filter` expression support (literal ASCII-only case-insensitive title substring only; non-ASCII case variants compare by UTF-8 bytes); `--playlist-random` is not modeled; upstream min/max filesize is enforced by the HTTP downloader on transfer size rather than `_match_entry`, while P15 applies it deterministically to entry metadata; upstream has no generic playlist content sort, and `--max-downloads` aborts after successful downloads while P15 `limit` caps selected entries in the selection pipeline; duration filters, skip diagnostics, out-of-range skipping, and occurrence/entry/spec/filter/title/id/uploader/date-offset caps are explicit deterministic extensions; missing metadata passes each typed filter; absolute dates require four-digit YYYYMMDD years (1000-9999) and relative offsets that resolve outside that year range are rejected. |
| Metadata projection, print, simulate, archive | Phase 2 live CLI wiring implemented | `app/info.blood` (`--dump-json`, `-O`/`--print`, `--download-archive`), `app/template.blood` (`-o` template rendering with automatic parent directory creation), and multi-target/`-a`/`--batch-file` loops are wired live into `app/live.blood` and `app/main.blood`. `--dump-json` emits `InfoProjection` JSON without downloading; `-O`/`--print` emits rendered lines without downloading; `--download-archive` checks `youtube <id>` before fetching/downloading and records atomically via `<archive>.lock` after download so re-runs skip cleanly with exit `0`. Live `curl` transport also forwards `--header` (merged case-insensitively), `--proxy`, `--cookies`, `-4`/`-6`, and `--max-filesize`, and retries once on a validated YouTube `mn=` GGC cache fallback host when the primary cache refuses TCP connection (`curl` exit code 7). Parity gaps: upstream archive loading strips permissive lines and appends after download, while `app/info.blood` validates lines, dedupes on load, and atomically rewrites; metadata projection and print templates expose the typed P16/P13 subsets rather than every yt-dlp field or WHEN stage event loop. |
| Extractors | P17 registry + generic HTML extractor; P18 YouTube parser; P22 auth/options boundary; P35 plugin boundary; P36 wave 1 pilots; P37 wave 2 pilots | `app/extractors.blood` defines `Extractor`, `ExtractionInput`, `ExtractionOptions`, `ExtractorArgs`, `ExtractConsent`, `ExtractedFormat`, `ExtractedMedia`, typed `ExtractError`/`ExtractErrorKind`, and a bounded `ExtractorRegistry` with validated keys/names, duplicate detection, priority ordering, deterministic tie-breaking, a public registration/routing/extraction API, and a built-in generic extractor. The generic HTML extractor parses bounded HTML with detached/script/style/comment/title handling, `<meta>` title/description/author/duration/image and Open Graph/Twitter video fields, `<video>`/`<source>` URLs, relative URL resolution with case-insensitive HTTP(S) scheme normalization, named/numeric entity decoding with replacement of out-of-range code points, scheme/HLS protocol derivation, MIME/duration/dimension parsing, duplicate format suppression, and actionable malformed-input/length/missing-media errors. P22 adds bounded `--extractor-args` parsing, config/env layering, request auth/cookie/netrc/header resolution, consent cookies, age/region controls, `extract_with_options`, `extraction_authenticated`, actionable `LoginRequired`/`AgeRestricted`/`RegionBlocked`/`InvalidAuth` errors, YouTube error mapping, and redacted extractor/plugin diagnostics. Fixture tests cover routing, registry validation/limits, full and minimal pages, entity decoding, malformed HTML, validation, plugin failure mapping, authenticated extraction, missing auth, invalid args, and secret redaction under `tests/fixtures/extractors/`. Not wired into the CLI yet. Parity gaps: no site-specific extractors are wired yet (the P18 YouTube parser is library-only and not registered as an extractor); generic extraction intentionally covers a bounded HTML subset rather than upstream `GenericIE` (no JSON-LD, embedded player/KVS/JWPlayer extraction, arbitrary link scanning, or full HTML5/Python entity table); no live network fetch in the extractor boundary yet; auth inputs are explicit request/cookie/netrc inputs; the P34 browser cookie reader is a bounded library boundary not wired into extraction yet; P35 adds a Blood-native plugin registration boundary over this registry (see the Plugins row); unsupported or unknown routes fail with typed errors. P36 adds the fixture/captured-parity wave protocol in `docs/extractor-waves.md` and three offline pilot extractors in `app/extractors.blood` for Vimeo, SoundCloud, and Twitter/X, registered above the generic extractor and covered by `app/extractor_waves_tests.blood` with synthetic success, empty, malformed, and unsupported-path fixtures under `tests/fixtures/extractor_waves/`. Pilot gaps are documented per site: Vimeo lacks auth/API fallback and HLS variant ranking; SoundCloud lacks `client_id` discovery and set/playlist support; Twitter/X lacks guest-token/API fetch and nested media traversal. P37 adds wave 2 offline TikTok, Instagram, and Twitch extractors registered above generic routing, with synthetic success, unavailable/empty, malformed, pagination, and unsupported-path fixtures under `tests/fixtures/extractor_waves/`. `extract_page_list` parses one bounded API/GraphQL page (`ExtractedPage`/`ExtractedPageEntry`) with explicit cursor/has-more metadata and no network fetch. Wave 2 gaps are documented per site: TikTok lacks short-link redirects, signed URL refresh, live/photo posts, and cookies; Instagram lacks login/cookie handling, share-link resolution, image/carousel/audio formats, and caption tracks; Twitch clips require an offline GraphQL JSON response, HTML clip pages are rejected, and VODs report the playback access-token gap. The long-tail catalog remains to be added wave by wave with offline fixtures and documented gaps. |
| YouTube metadata, formats, playlists, captions | P18 parser helpers + P23 subtitle mapping implemented; pipeline wiring planned | `app/youtube.blood` defines typed `YoutubeThumbnail`, `YoutubeFormat`, `YoutubeVideo`, and `YoutubePlaylist` models, bounded `parse_player_response` and `parse_playlist_initial_data`, `format_to_generic` mapping, MIME/codec parsing, quality/format-note mapping, date/count/duration parsing, playability classification, thumbnail collection, modern `lockupViewModel` and classic `playlistVideoRenderer` traversal, and availability/age/region/login/live classification. `app/youtube_tests.blood` 16 tests cover `player_video`, `player_metadata`, `player_unavailable`, `player_malformed`, `player_captions`, `player_malformed_captions`, `playlist`, and `playlist_classic` fixtures plus inline manifest-only, caption metadata precedence and host validation, exact-limit caption bounds, malformed-caption precedence, and age/region/login/live playability cases; sanitized fixtures live under `tests/fixtures/youtube/`. P20 adds `decipher_format`, `decipher_formats`, and `decipher_video` to apply signature and `n` transformations through the bounded JS bridge with typed cipher/timeout/unsupported/failed errors, reusing one prepared challenge program across formats and marking deciphered formats idempotently. P23 adds `app/transcript.blood` typed `TranscriptSource`, `TranscriptTrack`, `TranscriptLanguage`, `TranscriptKind`, `TranscriptFormat`, and `TranscriptAvailability` models plus `app/youtube_transcripts.blood` bounded `parse_transcript_source` mapping manual/auto/unknown tracks, explicit and query timedtext formats (with `srv1` default), scheme-normalized host-validated caption URLs, strict text labels, `translationLanguages`, track availability, and missing captions into `YoutubeVideo.transcript`; malformed caption metadata fails as `InvalidPayload`, including before the no-formats check. Not wired into extractors or CLI yet. Parity gaps: deciphered URL transformation is library-only and downloads remain planned and are not wired to P33 yet; P18 playlist parsing does not itself traverse continuations (P21 provides a generic caller-driven pager); P22 adds auth/cookies/consent/age/region threading and login-required mapping at the extraction boundary (YouTube parser pipelines remain unwired); transcript fetch, parsing, and translation are implemented in P25 while formatters remain planned P26; generic extraction does not yet call the YouTube parser; raw captures were sanitized; age/region/login/live classification is unit-tested through inline playability payloads; some modern lockups in raw captures lack title/channel and fall back to `contentId`. |
| YouTube channels, feeds, search, live | P41 live `yt-blood search` wired; feeds/channels/continuations library-only | `app/live.blood` connects `yt-blood search "<query>"` (human lines and `--json` envelope) to YouTube's Innertube `/youtubei/v1/search` endpoint through the shell-free `curl` transport, reusing `app/youtube_feeds.blood` `parse_search_response` with duplicate suppression and canonical watch/channel/playlist URLs. `app/youtube_feeds.blood` also provides typed feed/channel/continuation parsers and `FeedPager`. Parity gaps: live CLI search returns the first page only (requires `curl` on `PATH`); search filters, sorting, and multi-page continuation traversal are not wired to CLI yet; channel/feed commands are not wired; parser covers the documented modern/classic renderer and alert/empty subset rather than every YouTube UI variant; localized subscriber/video count labels are not parsed. |
| JavaScript challenges | P19 bounded parser/evaluator + P20 bridge implemented; extraction wiring planned | `app/js.blood` defines a bounded JavaScript lexer, recursive-descent parser, typed AST, and step-limited interpreter with explicit `InvalidToken`/`MalformedInput`/`UnsupportedSyntax`/`TooComplex`/`Timeout`/`RecursionLimit`/`UnknownIdentifier`/`RuntimeError`/`TypeError` errors and configurable source/token/AST/string/step/call/array/object limits. The supported subset covers literals, identifiers, arrays, objects, member/index access, arithmetic/comparison/logical/assignment/update operators, conditional expressions, functions and calls, `var`/`let`/`const`, `if`/`else`, `while`, `for`, `return`, `break`, `continue`, comments, and simple string escapes; unsupported keywords/operators/template literals/arrows fail explicitly. `app/js_tests.blood` 21 tests cover lexer/parser structure, precedence, numeric/boolean/string/array/object evaluation, mutations, single-evaluation assignment targets, evaluated assignment references across RHS rebinds, calls/recursion/arguments, hoisting, line-terminated `return` and postfix updates, loops/updates, malformed input, runtime failures, deterministic timeout/recursion/limit errors, bounded runtime string conversion, configurable token/AST/string bounds, unsupported syntax, determinism, and P20 native globals/methods, `evaluate_function`, edge-case base-36 `parseInt`/URI/split/splice/`fromCharCode` behavior, step-bounded native searches, and prepared-program step preservation. `app/challenge.blood` adds bounded cipher parsing, challenge function execution, signature and `n` transformation, and a fixture bridge; `app/challenge_tests.blood` 9 tests cover fixture cipher outputs, direct URL `n` transformation, malformed/oversized cipher input, form/URL encoding and `sp` validation, fragment-preserving query edits, prepared-program reuse, lazy preparation, URL authority/size validation, unsupported syntax, script errors, invalid results, timeouts, YouTube error mapping, and idempotent decryption using sanitized `tests/fixtures/youtube/challenge_player.js` and `challenge_player.json`. Parser token checks were also hardened so string literals such as `"-"`, `"!"`, and `"?"` are not mistaken for operators. Library-only: not yet registered as an extractor or wired into the CLI pipeline. Parity gaps: no lexical closures (`this`, `new`, and prototypes are unsupported; calls inherit a cloned caller environment), native built-ins are limited to `parseInt`, `decodeURIComponent`, `encodeURIComponent`, `String.fromCharCode`, and selected string/array methods, query-string cipher inputs only (JSON cipher form unsupported), no regex/template literals/arrow functions/`switch`/`try`/bitwise/async/await, strings are byte-indexed with byte lengths rather than UTF-16 code units, arrays/objects are value-copied and compare structurally rather than by reference (no mutation visibility through aliases), only simple string escapes are accepted, and timeouts use a deterministic step budget rather than wall-clock time. |
| Transcripts | P40 + Phase 2 multi-target live YouTube transcript extraction wired | `app/live.blood` connects `yt-blood transcript <URL_OR_ID...>` (including `-a`/`--batch-file`) to YouTube's Innertube `/youtubei/v1/player` API (trying `ANDROID_VR`, `ANDROID`, and `WEB` clients) through a bounded, shell-free `curl` transport (`std.sys.run_bytes`), reuses P23 caption mapping, P24 track selection, P09 HTTP retry handling, P25 timedtext XML/JSON3 parsing (auto-detecting `<timedtext>` vs `<transcript>` vs JSON3 responses), and P26 formatters (`text`, `timestamps`, `json`, `srt`, `vtt`). Multi-target `--json` returns one `ResultEnvelope` with `count`, `succeeded`, `failed`, and per-target results, exiting `1` on partial failure. Parity gaps: requires `curl` on `PATH` for live requests; videos gated by YouTube datacenter bot checks (`LOGIN_REQUIRED`) fail with an actionable error instead of bypassing auth; language preferences and translation targets are exact code matches (case-insensitive, `_` folded to `-`), not yt-dlp regex language patterns; TTML and WebVTT input payloads are rejected explicitly; overlap deduplication only drops equal text or trims whole-word prefixes from at most 64 preceding kept segments. |
| HLS, DASH, fragments, media processing, sidecars | P27 manifest planning + P28 fragment download/decrypt + P29 ffmpeg runner + P30 media operations + P31 sidecar/metadata/chapter/section helpers implemented | `app/manifest.blood` parses HLS master/media playlists (`#EXTM3U`, `#EXT-X-STREAM-INF`, `#EXT-X-MEDIA`, `#EXT-X-TARGETDURATION`, `#EXT-X-MEDIA-SEQUENCE`, `#EXT-X-MAP`, `#EXT-X-BYTERANGE`, `#EXT-X-KEY` AES-128/NONE, `#EXT-X-ENDLIST`) and DASH MPD manifests (MPD/Period/AdaptationSet/Representation `BaseURL` stacking, `SegmentTemplate` + `SegmentTimeline`, `SegmentList`, `SegmentBase`, audio-only detection, live `type="dynamic"`), resolves relative/root/protocol-relative/dot-segment URLs strictly within HTTP(S), rejects DRM (`KEYFORMAT`, `<ContentProtection>`) and unsupported encryption (`SAMPLE-AES`), and emits deterministic typed `ManifestPlan` values with byte ranges and bounds (`8 MiB` body, `256` variants, `100,000` segments). `app/manifest_tests.blood` has 5 tests with sanitized fixtures under `tests/fixtures/manifests/`. `app/fragments.blood` adds a bounded concurrent fragment downloader (`1..=16` in-flight) using a single non-aliasing `TransportOp`/`TransportReply` boundary with retry/backoff/`Retry-After`, out-of-order completion with strict index-order streamed assembly into a run-owned `.frag-assembly.part` reserved atomically via `OpenHow.ReadWriteCreateNew`, guaranteed temp cleanup (failing `.Io` if post-rename cleanup fails), pure-Blood FIPS-197 AES-128-CBC decryption with strict PKCS#7 unpadding and RFC 8216 init-segment explicit-IV enforcement, key caching, HTTPS-only key URI validation, `max_bytes` transport hints, per-fragment/total size bounds, and BLAKE3 output hashing; `app/fragments_tests.blood` has 7 tests including OpenSSL-verified vectors under `tests/fixtures/fragments/aes128_cbc_vectors.tsv`. `app/ffmpeg.blood` adds shell-free `ffmpeg`/`ffprobe` execution via a single `ProcessOp`/`ProcessOutcome` boundary, version probing plus `-encoders` encoder capability detection (`tests/fixtures/ffmpeg/version_6_1.txt`, `tests/fixtures/ffmpeg/encoders_6_1.txt`) combining stdout and stderr, validated `argv_*` builders rejecting option injection, control characters, and arg count/byte limits while local-path builders reject every ffmpeg protocol prefix, automatic `-nostdin`, timeout/cancel handling, combined output size capping, missing-tool errors, and `app.errors.redact` stderr sanitization; `app/ffmpeg_tests.blood` has 4 tests. `app/media.blood` adds deterministic `MediaPlan` builders and fake-runner execution for merge, concat, remux, recode, and extract-audio: validated input/output paths, same-extension concat lists with quote escaping, explicit H.264/AAC/MP3/Opus/copy codec mappings and bounded audio bitrates, sibling `.yt-blood.part.<ext>` staging reserved with `ReadWriteCreateNew`, `.yt-blood.concat.txt` lists, no-replace hard-link publication, existing-final collision failure or bounded suffixes, timeout/cancel/nonzero/missing-tool mapping, and guaranteed temp cleanup preserving inputs; `app/media_tests.blood` has 7 tests. `app/sidecars.blood` adds traversal-safe sidecar planning for thumbnails, subtitles, descriptions, info JSON, and chapters, atomic sidecar writes, metadata TSV parsing/merge, FFmetadata chapter rendering, chapter validation, section range parsing/planning, and metadata embedding plans for tag flags or chapter metadata files; section and embedding plans omit `-y` and map all input streams with `-map 0` to avoid implicit overwrite and multitrack loss; `app/template.blood` exposes `validate_output_path` for root-contained outputs; `app/sidecars_tests.blood` has 8 tests with sanitized fixtures under `tests/fixtures/sidecars/` covering sidecar names, missing metadata and unsafe paths, atomic writes, metadata merge/escaping, chapter rendering, section paths, and embedding plans/writes. Library-only: P31 sidecars/metadata/chapters/sections and P32 postprocessing/hooks (see the postprocessing row) are not wired to the download or transcript CLI pipelines yet. Parity gaps: P31 thumbnail planning validates HTTP(S) image URLs and chooses a suffix without fetching image bytes (the writer accepts caller-provided bytes); subtitle sidecars reuse the P26 formatter and do not fetch captions; metadata input is a bounded `key<TAB>value` TSV plus `key=value` embed arguments rather than arbitrary metadata formats; chapter input is a strict ordered TSV and FFmetadata omits upstream-style per-chapter metadata extensions; section planning models a single stream-copy range with optional title suffix and produces argv without executing ffmpeg; absolute outputs must stay inside the configured output root and symlink escapes are rejected. P30 concat accepts at least two same-extension inputs via the ffmpeg concat demuxer with `-safe 0` and escaped list entries, without concat-protocol or filter-based mixed-container fallback; recode models only explicit H.264 (`libx264`) or video copy with AAC/MP3/Opus/copy audio, with no arbitrary encoders, presets, CRF, or two-pass settings; extract-audio maps the same codecs, supports 8-512 kbps only, and leaves codec/container compatibility to ffmpeg; merge copies one video from the first input and one audio from the second, with no multistream selection; media planning does not enforce P29 encoder capabilities (callers check them), container-specific remux flags such as `+faststart` are not applied, publication requires same-filesystem hard links for the no-replace link step, and media execution is not wired to the CLI or a live process adapter. `SegmentTemplate` requires `SegmentTimeline` (duration-only templates and live `S@r="-1"` return `UnsupportedFeature` explicitly); `SegmentBase@indexRange` is recorded on `ManifestVariant.index_range` without parsing SIDX boxes; only `AES-128` identity keys are accepted; DASH XML handles basic named entities only; live HTTP/process adapters for `TransportOp` and `ProcessOp` are not wired to CLI yet. |
| Browser cookies and auth sources | P34 library helpers + CLI preflight; live browser reader and pipeline wiring planned | `app/browser_cookies.blood` defines `BrowserKind`, `BrowserKeyring`, `BrowserCookieSource`, `BrowserProfile`, `BrowserCookieRecord`, `BrowserReaderOp`, `BrowserReaderReply`, `BrowserCookieError`/`BrowserCookieErrorKind`, and `BrowserCookieImport`. `parse_browser_cookie_source` parses `BROWSER[+KEYRING][:PROFILE][::CONTAINER]` for brave/chrome/chromium/edge/firefox/opera/safari/vivaldi/whale with basic/gnomekeyring/kwallet keyrings, bounded lengths, and control-character rejection; `select_profile` validates profile lists and resolves id, case-insensitive name, path, default, or first profile deterministically; `records_to_cookie_jar` validates bounded records and converts leading-dot hosts and flags into `app.request.CookieJar`; `import_browser_cookies` uses an injected profile/cookie reader boundary with typed missing-browser, missing-profile, locked-store, and redacted reader-failure errors. `app/browser_cookies_tests.blood` has 5 fake-reader tests covering spec/profile parsing, missing/locked/failed readers, malformed records, bounds, record conversion, Cookie-header generation, and secret redaction. `app/options.blood`/`config.blood`/`main.blood` add `--cookies-from-browser` with config/env layering, help text, and pre-gap validation plus tests. Parity gaps: the CLI validates the source spec but does not invoke a live browser/keychain/SQLite cookie store reader yet; the reader boundary accepts plaintext browser records rather than decrypting browser-specific stores; Chromium/Firefox store migrations, container/private-profile traversal, keyring integration, and live extraction wiring remain unimplemented. |
| External downloaders and advanced options | P33 library helpers implemented; download/CLI wiring planned | `app/downloaders.blood` defines typed `DownloaderKind` (`Native`, `Aria2c`, `Curl`, `Wget`, `Httpie`, `Axel`), `DownloadProtocol`, `DownloaderSpec`, `DownloaderRequest`, `DownloaderInvocation`, `DownloaderArgSet`, `AdvancedDownloadOptions`, `DownloaderCapabilities`, `DownloaderProbeOutcome`, `DownloaderFallback`, and `DownloaderExecution`, plus bounded parsers and builders. `parse_downloader_spec` accepts `[PROTO:][NAME][:PATH]`, protocol-specific selection with protocol-less fallback, executable path inference including Windows drive paths, and rejects unsupported protocols or native paths; `parse_downloader_args` tokenizes without a shell, bounds token count, rejects control characters, `--`, and arguments that override fixed output/resume/request options or disable TLS verification, and pairs arguments with a downloader; `parse_http_chunk_size` supports K/M/G/T suffixes with overflow and zero checks; `validate_advanced_options` bounds specs, arg sets, chunk size, and fragment concurrency (1-64), and requires each arg set to match a selected downloader spec. `build_downloader_invocation` emits safe argv for native, aria2c, curl, wget, httpie (default executable `http`), and axel with protocol support checks, resume handling, and URL/output validation; `probe_downloader` and `execute_download` use the P29 `ProcessOp` boundary with version parsing, output caps, timeout/cancel mapping, redacted details, explicit `Never`/`OnMissing`/`OnFailure`/`OnMissingOrFailure` fallback policies, and cancellation never falling back. `app/downloaders_tests.blood` has 4 fake-process tests; `app/options.blood`/`config.blood`/`main.blood` add `--downloader`, `--downloader-args`, `--http-chunk-size`, and `-N`/`--concurrent-fragments` with config/env layering, help text, and pre-gap validation. Parity gaps: external tools are optional and not invoked by a download pipeline yet; probing only parses `--version` output and does not validate tool-specific feature flags; safe argv builders cover the documented baseline flags rather than every upstream downloader option; fallback is an explicit library policy with no CLI control yet; there is no live process adapter beyond the injected boundary; argument tokenization is POSIX-like quote/escape processing without shell expansion or environment-variable substitution. |
| Postprocessing, SponsorBlock, hooks | P32 library helpers implemented; download/CLI wiring planned | `app/postproc.blood` defines typed `PostprocessError`/`PostprocessErrorKind`, `SponsorCategory`, `SponsorBlockConfig`/`SponsorBlockSegment`/`SponsorBlockEdit`, `HookTiming`/`HookPlan`/`HookContext`/`ResolvedHook`, `PostprocessStage`/`PostprocessOptions`/`PipelinePlan`/`PipelineRunRequest`/`PipelineResult`, and bounded build/execute helpers. It validates SponsorBlock mark/remove categories (including `all`, duplicates, control characters, and mark/remove conflicts), parses SponsorBlock JSON segments with millisecond conversion, UUID/actionType/range validation, size and segment caps, and sorted deterministic edits; tokenizes hooks without a shell, supports `before_dl:`/`after_dl:`/`after_move:`/`after_video:` prefixes and placeholders, drops sensitive environment names and redacts values, injects `YT_BLOOD_*` context, rejects control characters and empty placeholders, names the failing stage on errors, and propagates cancellation. `app/postproc_tests.blood` has 7 tests with a sanitized fixture under `tests/fixtures/postproc/sponsorblock.json`. Library-only and not wired into the download/transcript CLI yet; gaps: SponsorBlock edits are planned values without overlap coalescing, chapter rendering, video cutting/muting, or fetching SponsorBlock API data; the pipeline coordinates stage callbacks but does not perform media/metadata/sidecar work or run real hook processes; process environment entry count is capped at 128 and hook filtering is name-based plus value-pattern redaction; hook execution has no live process adapter; config/env support covers flags only as preflight validation before the pipeline gap. |
| Plugins, library facade, automation, updates | P35 plugin boundary and P38 automation surfaces implemented | `app/plugins.blood` defines `PluginContext`, `Plugin`, `PluginRegistrationReply`, `PluginErrorKind`, `PluginError`, `LoadedPlugin`, and `PluginHost`. It validates plugin names, versions, priorities, duplicate plugin names, callback failures, extractor contributions through P17 validation, duplicate extractor keys, and caps (32 plugins, 16 contributions per plugin, bounded registry capacity); `load_plugins` orders deterministically by priority descending, name ascending, then input order; `register_plugin` stages contributions atomically and records redacted, control-sanitized, clipped failures without leaking secrets; `app/plugins_tests.blood` has 4 tests covering ordering/context, isolated failures/redaction, metadata/caps/atomicity, and extraction limits. P38 adds `app/compat.blood` (three aliases and five presets with bounded expansion), `app/batch.blood` (bounded UTF-8 line input with blank/`#` skipping, line-numbered errors, target validation, and stdin refusal), `app/update.blood` (`UpdateRequest`, explicit refusal with no writes or network, input-combination error), and `app/library.blood` (`LibraryInfo`, `RequestPlan`, `plan_request`, `extract_offline`, `extract_page_offline`), plus `--preset`, `-a`/`--batch-file`, and `-U`/`--update`/`--no-update` CLI/config/env wiring. Parity gaps: plugins are Blood callbacks with no Python or Node loading, CLI flag, or live extraction wiring; aliases and presets are a documented subset rather than full yt-dlp preset compatibility; batch stdin (`-`) is unsupported; `--update` is intentionally refused instead of performing an in-place update; the library facade is planning and offline-extraction only because live network extraction is still a pipeline gap. |

When upstream behavior is not reproduced, the CLI must fail with a clear error and
the gap must be added to this table in the same PR.

## Repository rules

See [`AGENTS.md`](AGENTS.md). Work only on planned phases, land one phase per PR,
run all four Blood checks before pushing, and record decisions and verification
evidence in `decisions.tsv`.
