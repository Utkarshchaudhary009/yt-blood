# Changelog

All notable changes to `yt-blood` are documented here.

## Unreleased

### Added
- **Cross-platform self-update:** Added `yt-blood update` / `-U`, `--check-update`,
  `--update-channel <stable|nightly>`, and `--update-version <tag>` with SHA-256
  verification, safe archive inspection (`tar` / `unzip`), staging smoke checks,
  and atomic binary replacement.
- **Channel tabs, search filters & media flags:** Added `/shorts`, `/streams`,
  `/playlists`, and `/featured` channel tabs, search filter/sort options,
  configurable `--max-pages`, lazy date filtering, `--flat-playlist` with
  `ytsearch:` and `-O`/`--print`, and validated `--video-crf`/`--video-preset`.
- **Transcript TTML/WebVTT & regex matching:** Added entity-safe TTML and WebVTT
  parsers plus bounded regex/wildcard/exclusion matching for `--lang` and
  `--sub-langs`.
- **Format regex filters & multi-stream merging:** Added bounded linear-time
  regex format filters (`~=`, `!~=`), nested brackets, `--video-multistreams` /
  `--audio-multistreams`, and expanded format metadata fields.
- **Expanded metadata JSON & output templates:** Expanded `--dump-json` to 51
  deterministic typed fields and added nested lookups, fallback chains, slicing,
  `strftime`, and arithmetic in `-o`/`-O` templates.
- **External downloaders & DASH retries:** Added shell-free `--downloader` /
  `--downloader-args` support (`aria2c`, `wget`, `httpie`, `axel`, `curl`,
  `native`), bounded segment retries, and duration-based DASH `SegmentTemplate`.
- **Standalone releases & agent skill:** Added
  `.github/workflows/release.yml` (standalone `--release` builds for
  `linux-x86_64`, `macos-arm64`, and `windows-x86_64` with `SHA256SUMS.txt` and smoke checks on
  every push/PR, rolling `nightly` GitHub Release on every push to `main`, and
  tagged `v*` releases), `scripts/install.sh`, `.agents/skills/yt-blood/SKILL.md`,
  `LICENSE` (MIT), `CONTRIBUTING.md`, `SECURITY.md`, `CHANGELOG.md`, GitHub
  issue/PR templates, and Dependabot config.

### Changed / Performance
- **CPU, memory & allocation optimizations:** Reused parsed player-response
  JSON tree (single parse), zero-copy fragment/header handling via
  `Bytes.into_vec` and raw `[u8]` status parsing, T-table pure-Blood
  AES-128-CBC (~2.95×–3.34× faster in microbenchmarks), and $O(n \log n)$ index
  sort in `rank_direct_formats`.
- **Transport pooling, channels, HLS & batch concurrency:** Added `--http2` and
  `curl --parallel` request batching, lightweight `navigation/resolve_url`
  channel lookup with caching, early-stop playlist pagination, 128-segment HLS
  windowing (default `-N 4`) with concurrent DASH video+audio downloads,
  bounded batch loops, and single-pass `ffmpeg` merge, embed, and SponsorBlock
  post-processing.
- **Download reliability, chunking & parallel video+audio:** Wired
  `--http-chunk-size` with `Range: bytes=s-e` chunking (10 MiB default for
  `googlevideo.com`), `--speed-limit`/`--speed-time` stall detection, bounded
  `.part` resume-retry with alternate-format/`PlayerClient` fallback, parallel
  video+audio downloads, codec-aware format ranking (`opus`/`av1`/`vp9` over
  `m4a`/`h264`), batch `--flat-playlist`, and same-path temp staging for exact
  `-o` extensions on `-x`/`--remux-video`/`--recode-video`.

### Benchmarks vs `yt-dlp 2026.12.12`
- On the commit `c8c0b3b` comparison run (against prior `yt-blood` baseline
  `9e18742` and `yt-dlp 2026.12.12`), `yt-blood` won **20/20** comparable
  scenarios with a **3.01×** geometric mean speedup (see `README.md` for the
  full table and caveats).
- Notable gains vs prior baseline `9e18742`: MP3 extract `108.76s → 2.54s`,
  720p merge `timed out at 180s → 0.61s` (`2.88×` faster than `yt-dlp`'s
  `1.75s`), HLS `-N 4` `1.17s → 0.44s`, and channels `2.27–2.42s → 0.45–0.49s`.

## 0.1.0
- Initial Blood-native CLI and library for downloads, transcripts, search,
  playlists, channels, formats, sidecars, sections, HLS/DASH + AES-128-CBC,
  bounded JS deciphering, SponsorBlock, `--exec` hooks, and non-YouTube URLs.
