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
([`SHA256SUMS.txt`](https://github.com/Utkarshchaudhary009/yt-blood/releases/download/nightly/SHA256SUMS.txt)),
and automatically cuts a versioned stable `vX.Y.Z` release (marked `latest`) via
[`.github/workflows/stable-release.yml`](.github/workflows/stable-release.yml)
once checks and all three platform builds pass. Semver bumps follow Conventional
Commits (`feat!:`/`BREAKING CHANGE:` → major, `feat:` → minor, everything else →
patch), starting from `PACKAGE_VERSION` when no `v*` tag exists yet.
Manual `v*` tags also publish versioned releases via `release.yml`.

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
yt-blood search --limit 10 --json "me at the zoo"

# Playlists, channels, HLS/DASH, archive & batches
yt-blood --flat-playlist -I 1-25 --json "https://www.youtube.com/playlist?list=PL..."
yt-blood --flat-playlist -I 1-25 --json "https://www.youtube.com/@YouTube/videos"
yt-blood -N 4 -f worst -o hls.ts "https://example.com/master.m3u8"
yt-blood --download-archive ./archive.txt -a targets.txt

# Agent-friendly mode
yt-blood --preset agent -F URL_OR_ID
yt-blood fallbacks --json
yt-blood capabilities --json
yt-blood --help
```

### Third-party fallbacks

Direct YouTube remains the primary path. When direct extraction fails on public
content (for example `LOGIN_REQUIRED`, bot-check errors, empty timedtext, or
unavailable timedtext translation), `yt-blood` can fall back to registered
third-party providers.

```sh
# Inspect all providers, or filter by capability
yt-blood fallbacks
yt-blood fallbacks transcript
yt-blood fallbacks translate --json
yt-blood --list-fallbacks --capability media --json

# Explicit selection (CLI > env > config > default)
yt-blood transcript --fallback quicktube URL_OR_ID
yt-blood transcript --fallback transcriptnote,invidious-chocolatemoo,quicktube URL_OR_ID
yt-blood transcript --fallback default URL_OR_ID
yt-blood transcript --no-fallback URL_OR_ID   # or --fallback none
```

- **Config & env:** Set `fallback = a,b,c`, `fallback-default = a,b,c`, or
  `no-fallback = true` in the config file, or `YT_BLOOD_FALLBACK`,
  `YT_BLOOD_FALLBACK_DEFAULT`, and `YT_BLOOD_NO_FALLBACK`. Unknown provider IDs
  exit `2` and suggest `yt-blood fallbacks`.
- **Curated defaults:** Fast, keyless, bot-resilient providers run first by
  default:
  - **Transcript (8 default / 20 registered):** `transcriptnote`,
    `yt-transcript-gen-net`, `invidious-chocolatemoo`, `youtubescribe`,
    `quicktube`, `transcribeyoutube`, `tubetotranscript`,
    `yt-transcript-gen-org`. Slower, quota-limited (`getyoutubetranscript`,
    `regiai`, `scrapier`, `yttranscript-ai`), and `dQw`-only instances
    (`piped-private`, `piped-ducks`, `invidious-ducks`, `vercel-fawn`,
    `vercel-edwp`) stay explicitly selectable.
  - **Translate (5 default / 35 routes across 16 hosts):** `google-gtx-t`,
    `google-clients5-t`, `yandex-browser`, `lara-translate`,
    `mozhi-adminforge-libre` (plus additional Google, MyMemory, Apertium, Bing,
    and Mozhi host×engine routes).
  - **Metadata (7 default / 24+ hosts registered):** `quicktube-meta`,
    `invidious-chocolatemoo`, `youtube-oembed`, `youtubescribe`, `noembed`,
    `transcribeyoutube`, `tubetotranscript` (plus other transcript bundle
    providers, Microlink, Jina Reader, watch HTML meta, channel RSS
    `youtube-rss` for `UC...` channel IDs only — video IDs are rejected,
    ReturnYouTubeDislike, DeArrow, Wayback, and OpenGraph.ninja).
  - **Media (2 default / 6 hosts across 3 platforms):** `invidious-chocolatemoo`
    (`local=true` proxy/DASH) and `cobalt-liubquanti` (tunnel; relay may 429 on
    bursts), plus `dQw`-only `invidious-ducks`, `piped-private`, `piped-ducks`,
    and experimental `cobalt-rue-xenon` (Cobalt v11.7.1 tunnel MP4; ignores
    `Range`, and Cloudflare may challenge bare `curl` User-Agents). Across 236
    public hosts probed from a datacenter IP on 2027-01-02 (Invidious, Piped,
    Codeberg `cobalt.directory`, alt frontends, and HF Spaces), only these 6
    keyless endpoints served verified media bytes (2 on bot-gated
    `9bZkp7q19f0`).
- **Privacy & security:** When a fallback runs, the target video ID, URL, or
  text being translated is sent to the selected third-party host. **User**
  cookies (`--cookies`, `--cookies-from-browser`), `Cookie`, `Authorization`,
  `Proxy-Authorization`, `X-YouTube-*`, and `X-Goog-*` headers are **never**
  sent to third-party fallback hosts. Ephemeral cookies issued by a provider's
  own anonymous bootstrap step (QuickTube, RegiAI, Bing) may be sent back only
  to that same provider on step 2 with redirects disabled (`max_redirects: 0`).
  Signed URLs, tokens, CSRF values, and demo keys are redacted from errors and
  attempt logs.

### Streams and exit codes

- `stdout`: requested output (text or one deterministic JSON document with `--json`).
- `stderr`: progress, diagnostics, and human-mode errors.
- Exit codes: `0` success, `1` expected runtime/partial failure, `2` usage or
  configuration error, `101` internal invariant failure.

## Benchmarks vs `yt-dlp`

Snapshot recorded at commit `c8c0b3b` (`--release` build) against
`yt-dlp 2026.12.12` + `youtube-transcript-api` with `ffmpeg 8.0.1` (median wall
time across runs, 60s per-scenario timeout; the `Prev` column shows an earlier
`yt-blood` baseline at `9e18742`). Network latency, CDN routing, and hardware
vary significantly across machines; the benchmark harness is not checked into
this repository.

| Scenario | `yt-dlp` / `ytt` | `yt-blood` (`c8c0b3b`) | Speedup vs `yt-dlp` | Earlier `yt-blood` (`9e18742`) |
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
| 720p merge *(21.0 MB exact match)* | 1.745s | **0.605s** | **2.88×** | timed out (180s) |
| HLS `-N 1` / `-N 4` | 2.48 / 1.29s | **1.27 / 0.44s** | **1.95 / 2.95×** | 3.27 / 1.17s |
| Direct MP4 *(1.1 MB exact match)* | 0.866s | **0.236s** | **3.67×** | 0.114s |
| Exact `-o out.mp3` | 2.645s | **2.114s** | **1.25×** | failed |
| Format `-f 18` *(11.8 MB)* | failed *(no JS runtime)* | **0.500s** | *win* | ok |

To time individual scenarios locally on your own machine and connection:

```sh
# Startup overhead
time ./yt-blood --version && time yt-dlp --version

# Metadata / format listing (replace VIDEO_ID with an accessible video)
time ./yt-blood --dump-json VIDEO_ID >/dev/null
time yt-dlp --dump-json VIDEO_ID >/dev/null
```

In the `c8c0b3b` snapshot above, `yt-blood` was faster in 20/20 comparable
scenarios (**3.01×** geometric mean speedup vs `yt-dlp`), improving on 17/21
(2.74×) at `9e18742` (where the 720p merge hit the extended 180s ceiling before
HTTP range chunking landed).

## Agent skill

A ready-to-use skill lives at [`.agents/skills/yt-blood/SKILL.md`](.agents/skills/yt-blood/SKILL.md)
(compatible with OpenCode, Codex, and Antigravity). Copy it into
`~/.agents/skills/yt-blood/` to expose it globally across repositories.

## Library usage

The stable Blood library facade lives in `app/library.blood`:

```blood
let info = app.library.info()
let plan = app.library.plan_request(["--preset", "agent", "VIDEO_ID"], [])?
let media = app.library.extract_offline("https://vimeo.com/123456789", .Some("text/html"), body)?
let page = app.library.extract_page_offline("tiktok", .Some("application/json"), body)?
```

## Capabilities & limitations

Feature status is tracked honestly; anything not listed as implemented is a gap.

| Area | Status | Details & limitations |
| --- | --- | --- |
| Downloads & transport | Live | Range chunking, stall detection, resume-retry, HTTP/2, parallel v+a, `--http-chunk-size`, and live external downloaders (`--downloader` / `--downloader-args` for `aria2c`, `wget`, `httpie`, `axel`, `curl`, `native` with shell-free argv, network/resume/`max-filesize` forwarding, redaction, and explicit-only native fallback) work live. `httpie` does not forward `--header`/`--cookies`/`-4`/`-6`; `axel` does not forward `--proxy`/`--cookies`; `aria2c` does not support `-6` or SOCKS proxies; `wget` does not support SOCKS proxies; no persistent `libcurl` C FFI handle (uses `curl --parallel --http2`). |
| Formats & ranking | Live | Codec-aware ranking prefers `av01`/`vp9`/`hevc`/`avc1` and `opus`/`vorbis`/`mp4a`. Bounded, non-backtracking linear-time regex filters (`~=`, `!~=`, `~=?` via `app/regex.blood`), nested filter brackets (depth-capped), `--video-multistreams`/`--audio-multistreams` single-pass `ffmpeg` merging (up to `MAX_MERGE_INPUTS`), and expanded format fields (`dynamic_range`, `language`, `aspect_ratio`, `audio_channels`, `filesize_approx`) are wired across YouTube, HLS/DASH manifests, and `-F --json`. Unquoted regexes with quotes or unescaped `]` need quoting/escaping; `config` keys for multistreams and remaining long-tail `yt-dlp` format fields are still gaps. |
| Metadata, templates & archive | Live | `--dump-json` emits 51 deterministic typed fields (preserving the original 14 keys/types first, omitting signed media/subtitle URLs, and redacting URL secrets). Templates support `%%` and backslash escapes, nested field lookup (`%(channel.name)s`, `%(chapters.0.title)s`), fallback chains (`%(uploader,channel\|Unknown)s`), slicing (`%(title).40s`, `%(title.0:10)s`, `%(id)s[0:4]`), width/precision/zero-padding (`%03d`, `%05.1f`), `strftime` (`%(upload_date>%Y-%m-%d)s`), and arithmetic (`%(playlist_index+1)d`) while enforcing `UnsafePath` containment. On YouTube mobile Innertube responses, `microformat.playerMicroformatRenderer` fields (`upload_date`, `timestamp`, `like_count`, `categories`, `uploader_id`, `uploader_url`, `age_limit`) may be `null`/`[]`; `comment_count` and `requested_subtitles` are populated only when present. `--download-archive` validates lines strictly and rewrites atomically. |
| Search, playlists & channels | Live | Early-stop paging, `resolve_url` caching, channel tabs (`/videos`, `/shorts`, `/streams`, `/playlists`, `/featured`) via `browseEndpoint` `params` + root-browse `tabs` fallback, `shortsLockupViewModel` & `gridPlaylistRenderer` parsing, localized count parsing (NBSP/narrow-NBSP/space/dot/apostrophe separators, comma decimals, `K`/`M`/`B`/`Tsd`/`Mil`/`Mio`/`Mrd`/`bn`), protobuf-encoded search filter/sort `params` (`--search-sort`, `--search-type`, `--search-date`, `--search-duration`), configurable `--max-pages` (`1..=100`, default 20 browse / 10 search), lazy `--dateafter`/`--datebefore` on non-flat live browse (keeping `--flat-playlist` exit `2`), and `--flat-playlist` with `ytsearch:` and `-O`/`--print` work live. Unsupported tabs (`/about`, `/community`, etc.) return exit `2`. |
| Transcripts | Live | Supports `text`, `timestamps`, `json`, `srt`, `vtt`, `--list`, `--lang`, `--prefer-auto`, `--translate`, and batched targets. Bounded, entity-safe TTML (`<p begin end>`, `HH:MM:SS.mmm`/`Xh`/`Xm`/`Xs`/`Xms`, `<br/>`, `<span/>`, XML entities, DTD/entity-expansion rejected) and WebVTT (`WEBVTT`, cue timing/settings stripping, inline tags, `NOTE`/`STYLE`/`REGION` skipping) parsers are wired across transcript and subtitle sidecar fetches. `--lang` and `--sub-langs` support exact codes, prefixes (`en-`), wildcards (`*`, `all`, `en*`), bounded linear-time regexes via `app/regex.blood` (`en.*`, `^en(-[a-z]{2})?$`, `en|de`), and `-exclude` negations (such as `-live_chat`; use `--lang=-en` / `--sub-langs=-live_chat` when the value starts with `-`). **Auth & PO-token boundary:** `yt-blood` never bypasses `LOGIN_REQUIRED` or bot checks and has no JS/browser PO-token generator; pass authorized Netscape cookies via `--cookies FILE` (never printed or logged) for gated videos. For public content blocked by `LOGIN_REQUIRED` or empty timedtext, configurable cookie-free third-party fallbacks (`--fallback`, `--no-fallback`, `yt-blood fallbacks`) cover 20 transcript endpoints and 35 translation routes across 16 hosts. PO-token–gated clients/tracks remain outside scope. |
| HLS, DASH, `ffmpeg` & sidecars | Live | Concurrent HLS/DASH windowing (default `-N 4`), bounded per-segment retries (HTTP `408`/`425`/`429`/`5xx`, curl timeout/reset/truncation, `Retry-After` & backoff), duration-based DASH `SegmentTemplate`, T-table AES-128-CBC, single-pass `ffmpeg` merge+embed, sidecars, `--download-sections`, and validated shell-free `--video-crf` (`0..=51`) / `--video-preset` (allow-listed x264/x265 presets) for `--recode-video` work live. Arbitrary `--postprocessor-args`, `Period`-level `SegmentTemplate` inheritance, and unbounded dynamic (`r=-1`) timelines remain gaps. |
| JavaScript challenges | Live (bounded subset) | Covers basic cipher/decipher flows without Python or Node. No closures (`this`, `new`, prototypes), regex, template literals, arrow functions, `switch`, `try`, bitwise ops, or `async`/`await`. Step-budgeted rather than wall-clock timed. |
| Extractors & plugins | Generic + pilot extractors | Live non-YouTube routing covers direct media, `.m3u8`/`.mpd`, generic HTML, and pilot extractors (Vimeo, SoundCloud, Twitter/X, TikTok, Instagram, Twitch). Site auth/anti-bot walls and long-tail `yt-dlp` extractors remain gaps. Plugins are Blood callbacks only (no Python/Node loading). |
| Auth & browser cookies | `--cookies`, Firefox & Linux Chromium live | Netscape `--cookies` (validated as an existing, readable regular file before requests), `--proxy`, `--header`, `-4`/`-6`, and `--max-filesize` are wired live. `--cookies-from-browser firefox[:PROFILE][::CONTAINER]` reads unencrypted Firefox `cookies.sqlite` read-only via pure-Blood `app/sqlite.blood`, discovering profiles from `profiles.ini` across standard OS directories (Linux `$HOME/.mozilla/firefox`, `$XDG_CONFIG_HOME/mozilla/firefox` / `$HOME/.config/mozilla/firefox`, Snap, Flatpak; macOS `~/Library/Application Support/Firefox`; Windows `%APPDATA%\Mozilla\Firefox`) or a direct profile directory path, filtering Multi-Account Containers via `containers.json` (defaulting to non-container cookies when `::CONTAINER` is omitted; `::none` also selects non-container cookies). On Linux, `--cookies-from-browser <chromium\|chrome\|brave\|edge\|vivaldi>[+basic][:PROFILE]` reads `Network/Cookies` (or legacy `Cookies`) read-only via pure-Blood `app/sqlite.blood`, discovering `Default`, `Profile *`, and `Guest Profile` directories inside `$XDG_CONFIG_HOME` / `$HOME/.config` (plus Snap for Chromium and Flatpak paths) or a direct profile directory path, converting Windows FILETIME `expires_utc` to Unix seconds, and supporting unencrypted and `v10` AES-128-CBC encrypted values (`peanuts` PBKDF2-HMAC-SHA1 1-iteration key, IV = 16 space bytes, PKCS#7 unpadding via `app/fragments.blood`, and Chromium v24+ `SHA-256(host_key)` prefix stripping when `meta.version >= 24`). Both readers write a private temp Netscape jar (`0700` dir / `0600` file on POSIX; inherits `%TEMP%` ACLs on Windows, so point `TEMP` at a user-private directory on shared hosts) cleaned up after the run (warning on stderr if removal fails), and never send cookies to third-party fallback hosts. **Limitations:** WAL replay is not yet supported (a non-empty or unreadable `cookies.sqlite-wal` / `Cookies-wal` fails cleanly asking you to close the browser or pass `--cookies FILE`); Chromium `v11` keyring-encrypted cookies (`libsecret`/`kwallet`) fail closed with exit `1` asking you to pass `--cookies FILE` (and `+gnomekeyring`/`+kwallet`, `::CONTAINER`, and non-Linux Chromium exit `2`); Firefox keyring specs (`firefox+...`) and combining `--cookies` with `--cookies-from-browser` exit `2`; stores exceeding 4,096 matching cookies fail closed (non-strict individual cookie rows and partitioned Chromium CHIPS cookies with a non-empty `top_frame_site_key` are skipped before that cap); multiple matching Chromium installations fail closed with exit `2` asking for an explicit profile path; Safari, Opera, Whale, and macOS/Windows Chromium are not yet implemented for `--cookies-from-browser` (exit `2`, use `--cookies FILE`). `LOGIN_REQUIRED` and PO-token–gated tracks are never bypassed (no PO-token generator; use authorized cookies). `--no-check-certificates` is intentionally refused. `--geo-bypass`, `--geo-bypass-country`, and `--geo-bypass-ip-block` are parsed for compatibility only; geo-bypass headers are not yet implemented and live commands emit a warning on stderr (unless `--quiet` is set). |
| Updates & batch stdin | Self-update live; batch stdin refused | `yt-blood update`, `-U`/`--update`, `--check-update` / `update --check`, `--update-channel <stable\|nightly>`, and `--update-version <tag>` work cross-platform (`linux-x86_64`, `macos-arm64`, `windows-x86_64`) over HTTPS-only shell-free `curl` with fail-closed 64-hex SHA-256 verification, safe archive inspection (`tar` for `.tar.gz`; `unzip` with `tar`/bsdtar fallback for `.zip`), `--version` smoke testing in a staging dir next to the binary, and atomic replacement (Unix `rename` preserving mode, Windows `.old` swap + cleanup). Normal runs never auto-update (`--no-update` default), and combining with download/batch inputs exits `2`. Batch stdin (`-a -`) remains unsupported. |
| SponsorBlock & hooks | Live | Live SponsorBlock mark/remove (single-pass stream copy) and shell-free `--exec` hooks with filtered/redacted env work live. `MarkMute` audio muting and re-encode fallback on SponsorBlock cuts are not implemented. |

## Project docs

- Agent skill: [`.agents/skills/yt-blood/SKILL.md`](.agents/skills/yt-blood/SKILL.md)
- Contributing: [`CONTRIBUTING.md`](CONTRIBUTING.md)
- Security: [`SECURITY.md`](SECURITY.md)
- Changelog: [`CHANGELOG.md`](CHANGELOG.md)

## License

[MIT](LICENSE)
