# yt-blood

[![CI](https://github.com/Utkarshchaudhary009/yt-blood/actions/workflows/ci.yml/badge.svg)](https://github.com/Utkarshchaudhary009/yt-blood/actions/workflows/ci.yml)
[![Release](https://github.com/Utkarshchaudhary009/yt-blood/actions/workflows/release.yml/badge.svg)](https://github.com/Utkarshchaudhary009/yt-blood/actions/workflows/release.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

A **Blood-native** rewrite of `yt-dlp` and YouTube transcript tooling: one
stripped ~2.7 MB binary, `yt-blood`, for downloads, transcripts, search,
playlists, and channels — built for both humans and AI agents.

**No Python or Node runtime is used** for the CLI, library, scripts, or tests.

## Download

[![Download for macOS](https://img.shields.io/badge/Download-macOS%20(arm64)-000000?style=for-the-badge&logo=apple&logoColor=white)](https://github.com/Utkarshchaudhary009/yt-blood/releases/download/nightly/yt-blood-macos-arm64.tar.gz)
[![Download for Windows](https://img.shields.io/badge/Download-Windows%20(x86__64)-0078D6?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/Utkarshchaudhary009/yt-blood/releases/download/nightly/yt-blood-windows-x86_64.zip)
[![Download for Linux](https://img.shields.io/badge/Download-Linux%20(x86__64)-FCC624?style=for-the-badge&logo=linux&logoColor=black)](https://github.com/Utkarshchaudhary009/yt-blood/releases/download/nightly/yt-blood-linux-x86_64.tar.gz)

Every push to `main` builds and publishes checksummed standalone binaries for
all three OS targets to the rolling
[`nightly` release](https://github.com/Utkarshchaudhary009/yt-blood/releases/tag/nightly)
([`SHA256SUMS.txt`](https://github.com/Utkarshchaudhary009/yt-blood/releases/download/nightly/SHA256SUMS.txt)).
Every `v*` tag publishes a versioned release.

## Install

### macOS & Linux

Download, inspect, and run the installer (which verifies the release archive
against `SHA256SUMS.txt` before installing):

```sh
curl -fsSLO https://raw.githubusercontent.com/Utkarshchaudhary009/yt-blood/main/scripts/install.sh
less install.sh   # optional: review before running
sh install.sh
```

Pin a version or target directory with `YT_BLOOD_VERSION=v0.1.0` and
`YT_BLOOD_INSTALL_DIR=/usr/local/bin`. Or download the archive for your OS from
the Download buttons above and verify it directly against `SHA256SUMS.txt`:

```sh
# Linux
entry="$(awk 'NF == 2 && $2 == "yt-blood-linux-x86_64.tar.gz" { print; n++ } END { exit n != 1 }' SHA256SUMS.txt)" && printf '%s\n' "$entry" | sha256sum -c -
# macOS
entry="$(awk 'NF == 2 && $2 == "yt-blood-macos-arm64.tar.gz" { print; n++ } END { exit n != 1 }' SHA256SUMS.txt)" && printf '%s\n' "$entry" | shasum -a 256 -c -
```

### Windows (PowerShell)

```powershell
$base = "https://github.com/Utkarshchaudhary009/yt-blood/releases/download/nightly"
$zip = "yt-blood-windows-x86_64.zip"
Invoke-WebRequest -Uri "$base/$zip" -OutFile "$env:TEMP\$zip"
Invoke-WebRequest -Uri "$base/SHA256SUMS.txt" -OutFile "$env:TEMP\SHA256SUMS.txt"
$expected = ((Get-Content "$env:TEMP\SHA256SUMS.txt" | Where-Object { $_ -match "  $([regex]::Escape($zip))$" }) -split '\s+')[0]
if (-not $expected) { throw "Missing SHA-256 entry for $zip" }
$actual = (Get-FileHash "$env:TEMP\$zip" -Algorithm SHA256).Hash.ToLower()
if ($actual -ne $expected.ToLower()) { throw "SHA-256 mismatch: expected $expected, got $actual" }
Expand-Archive -Path "$env:TEMP\$zip" -DestinationPath "$env:LOCALAPPDATA\yt-blood" -Force
& "$env:LOCALAPPDATA\yt-blood\yt-blood-windows-x86_64\yt-blood.exe" --version
```

### Build from source

Requires the Blood toolchain (CI pins `0.0.22`; verified on `0.0.22` and
`0.0.26`).

```sh
blood check
blood lint
blood test
blood build --release app.main -o ./yt-blood
```

### Runtime tools

- `curl` — required for live HTTP/2 and parallel transfers
- `ffmpeg` / `ffprobe` — optional; used for merging, `-x` audio extraction,
  remux/recode, metadata/subtitle/thumbnail embedding, section cutting, and
  SponsorBlock edits

## Quickstart

```sh
# Downloads & media transforms
yt-blood URL_OR_ID
yt-blood -f "bestvideo[height<=720]+bestaudio/best[height<=720]" -o out.mp4 URL_OR_ID
yt-blood -x --audio-format mp3 -o out.mp3 URL_OR_ID
yt-blood --remux-video mkv -f 18 -o out.mkv URL_OR_ID
yt-blood --download-sections "*0:10-0:20" URL_OR_ID

# Inspection (no download)
yt-blood --dump-json URL_OR_ID
yt-blood -O "%(id)s | %(title)s | %(duration)s" URL_OR_ID
yt-blood -F URL_OR_ID
yt-blood --list-subs URL_OR_ID

# Transcripts & search
yt-blood transcript URL_OR_ID
yt-blood transcript --lang en,de --transcript-format srt URL_OR_ID
yt-blood transcript --json URL_OR_ID
yt-blood search --limit 10 --json "rick astley"

# Playlists, channels, HLS/DASH, archive & batches
yt-blood --flat-playlist -I 1-25 --json "https://www.youtube.com/playlist?list=PL..."
yt-blood --flat-playlist -I 1-25 --json "https://www.youtube.com/@RickAstleyYT/videos"
yt-blood -N 4 -f worst -o hls.ts "https://example.com/master.m3u8"
yt-blood --download-archive ./archive.txt -a targets.txt

# Agent-friendly mode
yt-blood --preset agent -F URL_OR_ID
yt-blood capabilities --json
yt-blood --help
```

### Streams and exit codes

- `stdout`: requested output (text or one deterministic JSON document with `--json`).
- `stderr`: progress, diagnostics, and human-mode errors.
- Exit codes: `0` success, `1` expected runtime/partial failure, `2` usage or
  configuration error, `101` internal invariant failure.

## Benchmarks vs `yt-dlp`

Measured at `c8c0b3b` (`--release`, Phases 7–9 merged) against
`yt-dlp 2026.12.12` + `youtube-transcript-api` with `ffmpeg 8.0.1` (median wall
time, 60s timeout). **Blood won 20/20 comparable scenarios (3.01× geomean
speedup)**, up from 17/21 (2.74×) at `9e18742`.

| Scenario | `yt-dlp` / `ytt` | `yt-blood` (`c8c0b3b`) | Speedup | Prev (`9e18742`) |
| --- | ---: | ---: | ---: | ---: |
| CLI startup (`--version`) | 0.142s | **0.0007s** | **196.3×** | 0.0037s |
| Metadata JSON | 1.262s | **0.148s** | **8.51×** | 0.114s |
| `-F` format listing | 1.101s | **0.136s** | **8.12×** | 0.114s |
| Transcript text | 0.614s | **0.236s** | **2.60×** | 0.214s |
| Transcript JSON | 0.949s | **0.210s** | **4.52×** | 0.164s |
| Search N=5 / 10 / 25 | 1.11 / 1.11 / 1.72s | **0.78 / 0.84 / 0.82s** | **1.43 / 1.32 / 2.09×** | 0.92 / 0.97 / 0.82s |
| Playlist 1–5 / 25 / 100 | 0.96 / 0.99 / 1.06s | **0.42 / 0.42 / 0.40s** | **2.28 / 2.35 / 2.64×** | 0.21 / 0.21 / 0.21s |
| Channel 1–5 / 25 / 100 | 0.57 / 0.64 / 1.37s | **0.49 / 0.49 / 0.45s** | **1.16 / 1.31 / 3.05×** | 2.27 / 2.42 / 2.27s |
| MP3 extract | 3.038s | **2.536s** | **1.20×** | 108.76s |
| 720p merge *(21.0 MB exact match)* | 1.745s | **0.605s** | **2.88×** | 180s timeout |
| HLS `-N 1` / `-N 4` | 2.48 / 1.29s | **1.27 / 0.44s** | **1.95 / 2.95×** | 3.27 / 1.17s |
| Direct MP4 *(1.1 MB exact match)* | 0.866s | **0.236s** | **3.67×** | 0.114s |
| Exact `-o out.mp3` | 2.645s | **2.114s** | **1.25×** | failed |
| Format `-f 18` *(11.8 MB)* | failed *(no JS runtime)* | **0.500s** | *win* | ok |

## Agent skill

A ready-to-use skill lives at [`.agents/skills/yt-blood/SKILL.md`](.agents/skills/yt-blood/SKILL.md)
(compatible with OpenCode, Codex, and Antigravity). Copy it into
`~/.agents/skills/yt-blood/` to expose it globally across repositories.

## Library usage

The stable Blood library facade lives in `app/library.blood`:

```blood
let info = app.library.info()
let plan = app.library.plan_request(["--preset", "agent", "dQw4w9WgXcQ"], [])?
let media = app.library.extract_offline("https://vimeo.com/123456789", .Some("text/html"), body)?
let page = app.library.extract_page_offline("tiktok", .Some("application/json"), body)?
```

## Status

Phases 1–10 in [`TODO/plan.md`](TODO/plan.md) are complete and merged on `main`:

- **Phase 1–6:** Live inspection, paginated search, metadata/templates/archive,
  network flags, format selection, `ffmpeg` media ops & `.part` resume, sidecars
  & sections, playlists/channels & filtering, HLS/DASH + AES-128-CBC, bounded JS
  deciphering, SponsorBlock, secret-safe `--exec` hooks, and non-YouTube URLs.
- **Phase 7 (#52):** `--http-chunk-size` Range chunking (10 MiB default for
  `googlevideo.com`), `--speed-limit`/`--speed-time` stall detection, bounded
  `.part` resume-retry, parallel v+a downloads, codec-aware ranking (`251` over
  `140`), batch `--flat-playlist`, and exact-extension remux temp staging.
- **Phase 8 (#53):** `--http2` and `curl --parallel` batching, lightweight
  `navigation/resolve_url` channel lookup with cache, early-stop playlist
  paging, 128-segment HLS windowing (default `-N 4`) + concurrent DASH v+a,
  bounded batch loops, and single-pass `ffmpeg` merge/embed/SponsorBlock.
- **Phase 9 (#51):** Single player-response JSON parse, zero-copy fragment and
  header handling, T-table pure-Blood AES-128-CBC (~172–223 MB/s), and
  $O(n \log n)$ index sort in `rank_direct_formats`.
- **Phase 10:** Standalone release workflow, POSIX installer, repo-tracked
  agent skill, license/contributing/security/changelog docs, and templates.

<details>
<summary>Archived foundation milestones (P00–P42)</summary>

Prior foundation milestones P00–P42 are archived in
[`docs/plan-archive-p00-p42.md`](docs/plan-archive-p00-p42.md). In summary:
P00–P38 built the CLI shell, typed options, errors/redaction, output/progress
contracts, config layering, HTTP/request/download engines, templates, format
selectors, playlist filters, info/archive helpers, extractor registry, YouTube
metadata/feed/subtitle parsers, bounded JS evaluator/challenge bridge,
transcript fetch/format, manifest/fragment/AES-128, `ffmpeg`/media/sidecar/
postproc/SponsorBlock/hooks, external downloader specs, browser-cookie reader
boundary, plugin boundary, Wave 1/2 offline pilot extractors, presets/batch/
update refusal, and library facade. P39 completes the final parity, security,
documentation, and release audit in
[`docs/release-audit.md`](docs/release-audit.md). P40 wires live YouTube
transcript extraction end-to-end, P41 adds live YouTube search, and P42 wires
live progressive YouTube video+audio downloads.

</details>

## Parity gaps

Parity status is tracked honestly until each feature lands. Anything not listed as
implemented is a gap.

| Area | Status | Gaps and risks |
| --- | --- | --- |
| Downloads & transport | Live (Phases 3, 6, 7, 8, 12) | Range chunking, stall detection, resume-retry, HTTP/2, parallel v+a, `--http-chunk-size`, and live external downloaders (`--downloader` / `--downloader-args` for `aria2c`, `wget`, `httpie`, `axel`, `curl`, `native` with shell-free argv, network/resume/`max-filesize` forwarding, redaction, and explicit-only native fallback) work live. `httpie` does not forward `--header`/`--cookies`/`-4`/`-6`; `axel` does not forward `--proxy`/`--cookies`; `aria2c` does not support `-6` or SOCKS proxies; `wget` does not support SOCKS proxies; no persistent `libcurl` C FFI handle (uses `curl --parallel --http2`). |
| Formats & ranking | Live (Phases 3, 7, 9, 14) | Codec-aware ranking prefers `av01`/`vp9`/`hevc`/`avc1` and `opus`/`vorbis`/`mp4a`. Bounded, non-backtracking linear-time regex filters (`~=`, `!~=`, `~=?` via `app/regex.blood`), nested filter brackets (depth-capped), `--video-multistreams`/`--audio-multistreams` single-pass `ffmpeg` merging (up to `MAX_MERGE_INPUTS`), and expanded format fields (`dynamic_range`, `language`, `aspect_ratio`, `audio_channels`, `filesize_approx`) are wired across YouTube, HLS/DASH manifests, and `-F --json`. Unquoted regexes with quotes or unescaped `]` need quoting/escaping; `config` keys for multistreams and remaining long-tail `yt-dlp` format fields are still gaps. |
| Metadata, templates & archive | Live (Phases 2, 4, 8, 13) | `--dump-json` emits 51 deterministic typed fields (preserving the original 14 keys/types first, omitting signed media/subtitle URLs, and redacting URL secrets). Templates support `%%` and backslash escapes, nested field lookup (`%(channel.name)s`, `%(chapters.0.title)s`), fallback chains (`%(uploader,channel\|Unknown)s`), slicing (`%(title).40s`, `%(title.0:10)s`, `%(id)s[0:4]`), width/precision/zero-padding (`%03d`, `%05.1f`), `strftime` (`%(upload_date>%Y-%m-%d)s`), and arithmetic (`%(playlist_index+1)d`) while enforcing `UnsafePath` containment. On YouTube mobile Innertube responses, `microformat.playerMicroformatRenderer` fields (`upload_date`, `timestamp`, `like_count`, `categories`, `uploader_id`, `uploader_url`, `age_limit`) may be `null`/`[]`; `comment_count` and `requested_subtitles` are populated only when present. `--download-archive` validates lines strictly and rewrites atomically. |
| Search, playlists & channels | Live (Phases 1, 5, 7, 8, 16) | Early-stop paging, `resolve_url` caching, channel tabs (`/videos`, `/shorts`, `/streams`, `/playlists`, `/featured`) via `browseEndpoint` `params` + root-browse `tabs` fallback, `shortsLockupViewModel` & `gridPlaylistRenderer` parsing, localized count parsing (NBSP/narrow-NBSP/space/dot/apostrophe separators, comma decimals, `K`/`M`/`B`/`Tsd`/`Mil`/`Mio`/`Mrd`/`bn`), protobuf-encoded search filter/sort `params` (`--search-sort`, `--search-type`, `--search-date`, `--search-duration`), configurable `--max-pages` (`1..=100`, default 20 browse / 10 search), lazy `--dateafter`/`--datebefore` on non-flat live browse (keeping `--flat-playlist` exit `2`), and `--flat-playlist` with `ytsearch:` and `-O`/`--print` work live. Unsupported tabs (`/about`, `/community`, etc.) return exit `2`. |
| Transcripts | Live (P40, Phases 1, 2, 8, 15) | Supports `text`, `timestamps`, `json`, `srt`, `vtt`, `--list`, `--lang`, `--prefer-auto`, `--translate`, and batched targets. Bounded, entity-safe TTML (`<p begin end>`, `HH:MM:SS.mmm`/`Xh`/`Xm`/`Xs`/`Xms`, `<br/>`, `<span/>`, XML entities, DTD/entity-expansion rejected) and WebVTT (`WEBVTT`, cue timing/settings stripping, inline tags, `NOTE`/`STYLE`/`REGION` skipping) parsers are wired across transcript and subtitle sidecar fetches. `--lang` and `--sub-langs` support exact codes, prefixes (`en-`), wildcards (`*`, `all`, `en*`), bounded linear-time regexes via `app/regex.blood` (`en.*`, `^en(-[a-z]{2})?$`, `en|de`), and `-exclude` negations (such as `-live_chat`). **Auth & PO-token boundary:** `yt-blood` never bypasses `LOGIN_REQUIRED` or bot checks and has no JS/browser PO-token generator; pass authorized Netscape cookies via `--cookies FILE` (never printed or logged) for gated videos. PO-token–gated clients/tracks remain outside scope. |
| HLS, DASH, `ffmpeg` & sidecars | Live (Phases 3, 4, 6, 8, 9, 11, 16) | Concurrent HLS/DASH windowing (default `-N 4`), bounded per-segment retries (HTTP `408`/`425`/`429`/`5xx`, curl timeout/reset/truncation, `Retry-After` & backoff), duration-based DASH `SegmentTemplate`, T-table AES-128-CBC, single-pass `ffmpeg` merge+embed, sidecars, `--download-sections`, and validated shell-free `--video-crf` (`0..=51`) / `--video-preset` (allow-listed x264/x265 presets) for `--recode-video` work live. Arbitrary `--postprocessor-args`, `Period`-level `SegmentTemplate` inheritance, and unbounded dynamic (`r=-1`) timelines remain gaps. |
| JavaScript challenges | Live bounded subset (P19, P20, Phase 6) | Covers basic cipher/decipher flows without Python or Node. No closures (`this`, `new`, prototypes), regex, template literals, arrow functions, `switch`, `try`, bitwise ops, or `async`/`await`. Step-budgeted rather than wall-clock timed. |
| Extractors & plugins | Generic + Wave 1/2 pilots (P17, P35–P37, Phase 6) | Live non-YouTube routing covers direct media, `.m3u8`/`.mpd`, generic HTML, and offline/pilot extractors (Vimeo, SoundCloud, Twitter/X, TikTok, Instagram, Twitch; see [`docs/extractor-waves.md`](docs/extractor-waves.md)). Site auth/anti-bot walls and long-tail yt-dlp extractors remain gaps. Plugins are Blood callbacks only (no Python/Node loading). |
| Auth & browser cookies | Preflight + `--cookies` (P10, P22, P34) | Netscape `--cookies`, `--proxy`, `--header`, `-4`/`-6`, and `--max-filesize` are wired live. `--cookies-from-browser` parses/validates specs and provides a library reader boundary, but live OS keychain/SQLite decryption is not wired yet. `LOGIN_REQUIRED` and PO-token–gated tracks are never bypassed (no PO-token generator; use authorized `--cookies FILE`). `--no-check-certificates` is intentionally refused. |
| Updates & batch stdin | Self-update live (Phase 17); batch stdin refused | `yt-blood update`, `-U`/`--update`, `--check-update` / `update --check`, `--update-channel <stable\|nightly>`, and `--update-version <tag>` work cross-platform (`linux-x86_64`, `macos-arm64`, `windows-x86_64`) over HTTPS-only shell-free `curl` with fail-closed 64-hex SHA-256 verification, safe archive inspection (`tar` for `.tar.gz`; `unzip` with `tar`/bsdtar fallback for `.zip`), `--version` smoke testing in a staging dir next to the binary, and atomic replacement (Unix `rename` preserving mode, Windows `.old` swap + cleanup). Normal runs never auto-update (`--no-update` default), and combining with download/batch inputs exits `2`. Batch stdin (`-a -`) remains unsupported. |
| SponsorBlock & hooks | Live (Phases 6, 8) | Live SponsorBlock mark/remove (single-pass stream copy) and shell-free `--exec` hooks with filtered/redacted env work live. `MarkMute` audio muting and re-encode fallback on SponsorBlock cuts are not implemented. |

## Project layout & docs

- Implementation plan: [`TODO/plan.md`](TODO/plan.md)
- Unplanned ideas: [`TODO/ideas.md`](TODO/ideas.md)
- Decision & verification log: [`decisions.tsv`](decisions.tsv)
- Release audit checklist: [`docs/release-audit.md`](docs/release-audit.md)
- Extractor wave protocol: [`docs/extractor-waves.md`](docs/extractor-waves.md)
- Archived P00–P42 plan: [`docs/plan-archive-p00-p42.md`](docs/plan-archive-p00-p42.md)
- Agent skill: [`.agents/skills/yt-blood/SKILL.md`](.agents/skills/yt-blood/SKILL.md)
- Contributing: [`CONTRIBUTING.md`](CONTRIBUTING.md)
- Security: [`SECURITY.md`](SECURITY.md)
- Changelog: [`CHANGELOG.md`](CHANGELOG.md)

## License

[MIT](LICENSE)
