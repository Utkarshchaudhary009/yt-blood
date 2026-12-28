# Implementation plan

Status: Fresh 6-phase live-parity plan (baseline: `origin/main` `65e702c`, prior P00-P42 archived in [`docs/plan-archive-p00-p42.md`](../docs/plan-archive-p00-p42.md)).

Every phase has real, live, observable tangibles. **Do not create a PR or run a subagent until the built `./yt-blood` binary successfully runs every tangible locally**, plus both Blood toolchains (`0.0.22` and `0.0.25`) pass `check`, `lint`, `test`, and `build`.

## Product contract

- One binary, `yt-blood`, built from package `app` entry `app.main`.
- No Python or Node runtime. External media tools (`ffmpeg`, `ffprobe`, `curl`) are optional/runtime-detected and fail with actionable errors when missing.
- Humans get concise terminal output. Agents get deterministic `--json` output on stdout, progress/diagnostics on stderr, and stable exit codes (`0` success, `1` runtime/partial, `2` usage/config, `101` internal).
- Failures never leave silently corrupted final files and never leak cookies, tokens, auth headers, or signed URLs.

## Execution rule (every phase)

1. Implement on a fresh branch off up-to-date `origin/main`.
2. Build `./yt-blood` and **run every tangible command locally first** (real stdout/JSON, real files, `ffprobe`/`ffmpeg` verification, exit `0`).
3. Run Blood `0.0.22` and `0.0.25` gates (`check`, `lint`, `test`, `build`) and `git diff --check`.
4. **Only after steps 2 and 3 pass:** run any subagent review, record evidence in `decisions.tsv`, tick the phase checkbox in this file, update README parity gaps, and open the PR.

## Phases

| Phase | Est | Depends | Work | Live tangibles (must pass locally before PR/subagent) |
| --- | --- | --- | --- | --- |
| [x] 1. Live inspection & paginated search | 1h | - | Wire `-F`/`--list-formats`, `--list-subs`, `transcript --list`, `search --limit N`, and `ytsearchN:`/`ytsearchall:` with Innertube continuation pagination in `app/options.blood`, `app/compat.blood`, `app/live.blood`, and `app/main.blood`. | `./yt-blood -F https://www.youtube.com/watch?v=dQw4w9WgXcQ` (+ `--json`), `./yt-blood --list-subs https://www.youtube.com/watch?v=dQw4w9WgXcQ` (+ `--json`), `./yt-blood transcript --list dQw4w9WgXcQ` (+ `--json`), `./yt-blood search "music" --limit 25 --json` (25 unique entries across continuations), and `./yt-blood ytsearch5:"me at the zoo"` (5 results). |
| [ ] 2. Live metadata, templates, archive, multi-target & network flags | 1h | 1 | Wire `app/info.blood` (`--dump-json`, `-O`/`--print`, `--download-archive`), `app/template.blood` (`-o`), multi-target/`-a --batch-file` loops for download and transcript, and live `curl` forwarding for `--cookies`, `--proxy`, `--header`, `-4`/`-6`, and `--max-filesize`. | `./yt-blood --dump-json dQw4w9WgXcQ`, `./yt-blood -O "%(id)s | %(title)s | %(duration)s" dQw4w9WgXcQ`, `./yt-blood -o "%(uploader)s - %(title)s [%(id)s].%(ext)s" --download-archive ./archive.txt dQw4w9WgXcQ` (skips cleanly on re-run), multi-target `transcript` and `-a ./targets.txt`, and wire verification of `--header`/`-4`/`--proxy`. |
| [ ] 3. Live format selection, `ffmpeg` merge, audio extract & resume | 1h | 2 | Wire `app/formats.blood` (`-f`), `app/ffmpeg.blood` + `app/media.blood` (real `ffmpeg`/`ffprobe` mux, remux, recode, `-x`/`--audio-format`), HTTP `Range` resume on `.part` files, configurable `--max-filesize`, and stderr progress lines. | `./yt-blood -f "bestvideo[height<=720]+bestaudio/best" dQw4w9WgXcQ` (verified ≥720p video+audio via `ffprobe`), `./yt-blood -x --audio-format mp3 dQw4w9WgXcQ` (valid MP3), `--remux-video mkv -f 18 dQw4w9WgXcQ` (valid MKV), and truncated `.part` resume verified by `ffmpeg -v error`. |
| [ ] 4. Live sidecars, subtitles, thumbnails, metadata & section cutting | 1h | 3 | Wire `app/sidecars.blood` into live downloads: `--write-subs`, `--write-auto-subs`, `--sub-langs`, `--embed-subs`, `--write-thumbnail`, `--embed-thumbnail`, `--write-info-json`, `--write-description`, `--embed-metadata`, `--embed-chapters`, and `--download-sections`. | `./yt-blood --write-subs --sub-langs en --write-thumbnail --write-info-json --write-description --embed-metadata dQw4w9WgXcQ` (real tags in `ffprobe`, real `.en.srt`/`.en.vtt`, valid image thumbnail, `.info.json`, `.description`), and `--download-sections "*0:10-0:20" dQw4w9WgXcQ` (~10s clip verified by `ffprobe`). |
| [ ] 5. Live playlists, channels/feeds & filtering | 1h | 2 | Wire live YouTube playlist/channel/feed extraction (`app/youtube.blood`, `app/youtube_feeds.blood`) and `app/playlist.blood` filtering (`--flat-playlist`, `--playlist-items`, `--playlist-reverse`, duration/date/title/view filters, continuation paging). | `./yt-blood --flat-playlist --playlist-items 1-5 "<public playlist URL>"` (human + `--json`), `./yt-blood --playlist-items 1-2 --download-archive ./pl.txt "<public playlist URL>"` (2 real downloads, skips both on re-run), and `--flat-playlist --playlist-items 1-5 "https://www.youtube.com/@jawed/videos"`. |
| [ ] 6. Live HLS/DASH, JS decipher, SponsorBlock, hooks & non-YouTube sites | 1h | 3 | Wire `app/manifest.blood` + `app/fragments.blood` (concurrent HLS/DASH + AES-128), `app/challenge.blood` + `app/js.blood` (signature/`n` decipher), live SponsorBlock API (`--sponsorblock-mark`/`--sponsorblock-remove`), live `--exec` hooks, and live non-YouTube routing (generic HTML + direct media + Wave 1/2 pilots where accessible without auth). | Real public HLS/DASH download with `-N 4` verified by `ffprobe`/`ffmpeg`, ciphered format decipher verification, real SponsorBlock mark/remove run verified by `ffprobe`, `--exec after_move:` secret-safe hook run, and live non-YouTube/generic media download verified by `ffprobe`. |
