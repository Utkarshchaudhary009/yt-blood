---
name: yt-blood
description: Use when downloading YouTube or direct media videos/audio, extracting MP3, fetching YouTube transcripts/captions, searching YouTube, listing formats/playlists/channels, or running yt-blood CLI commands.
---

# yt-blood

Single Blood-native binary for media downloads, YouTube transcripts, search,
and playlist/channel inspection — zero Python or Node runtime required.

## Install / Locate

Check if `yt-blood` is on `PATH`. If missing, install the standalone binary:

```sh
curl -fsSL https://raw.githubusercontent.com/Utkarshchaudhary009/yt-blood/main/scripts/install.sh | sh
```

Runtime tools used automatically when needed: `curl` (live HTTP/2 + parallel
transfers), `ffmpeg` / `ffprobe` (muxing, `-x` audio extract, remux/recode,
sidecar embedding, sections, SponsorBlock).

## Agent Defaults

Prefer `--preset agent` (enables `--json` and disables stderr progress) or
explicit `--json` + `--no-progress`:

- `stdout`: single deterministic JSON document (or requested text output).
- `stderr`: progress, diagnostics, and human-mode errors.
- Exit codes: `0` success, `1` runtime/partial failure, `2` usage/config
  error, `101` internal invariant error.

## Common Workflows

```sh
# Video / audio downloads
yt-blood URL_OR_ID
yt-blood -f "bestvideo[height<=720]+bestaudio/best[height<=720]" -o out.mp4 URL_OR_ID
yt-blood -f "bestvideo[vcodec~=^av01][aspect_ratio>=1.7]+bestaudio[acodec~=opus]" URL_OR_ID
yt-blood --audio-multistreams -f "bestvideo+bestaudio[language=en]+bestaudio[language=es]" -o out.mkv URL_OR_ID
yt-blood -x --audio-format mp3 -o out.mp3 URL_OR_ID
yt-blood --remux-video mkv -f 18 -o out.mkv URL_OR_ID
yt-blood --download-sections "*0:10-0:20" URL_OR_ID

# Metadata & format inspection (no download)
yt-blood --dump-json URL_OR_ID
yt-blood -O "%(id)s | %(title)s | %(duration)s" URL_OR_ID
yt-blood -F --json URL_OR_ID
yt-blood --list-subs --json URL_OR_ID

# Transcripts & captions
yt-blood transcript URL_OR_ID
yt-blood transcript --json URL_OR_ID
yt-blood transcript --lang "en.*,-en-orig" --transcript-format srt URL_OR_ID
yt-blood transcript --list --json URL_OR_ID

# Search & playlists / channels
yt-blood search --limit 10 --json "query"
yt-blood --flat-playlist -I 1-25 --json "https://www.youtube.com/playlist?list=PL..."
yt-blood --flat-playlist -I 1-25 --json "https://www.youtube.com/@handle/videos"
yt-blood --flat-playlist --json -a targets.txt

# Sidecars, metadata, HLS/DASH, archive, batch, self-update
yt-blood --write-subs --sub-langs en --write-thumbnail --embed-metadata URL_OR_ID
yt-blood -N 4 -f worst -o hls.ts "https://example.com/master.m3u8"
yt-blood --download-archive ./archive.txt -a targets.txt
yt-blood update --check --json
yt-blood update --update-channel stable --check
yt-blood capabilities --json
```

## JSON Shapes

Check the command before parsing stdout:

- `--dump-json` emits a **flat 51-field object** (not enveloped), starting
  with the original 14 keys (`id`, `extractor`, `title`, `uploader`,
  `upload_date`, `duration`, `view_count`, `filesize`, `ext`, `webpage_url`,
  `playlist_id`, `playlist_title`, `playlist_index`, `playlist_count`) followed
  by `fulltitle`, `description`, `channel`, `channel_id`, `channel_url`,
  `uploader_id`, `uploader_url`, `timestamp`, `duration_string`, `thumbnail`,
  `thumbnails`, `categories`, `tags`, `live_status`, `is_live`, `was_live`,
  `age_limit`, `availability`, `like_count`, `comment_count`, `format_id`,
  `format`, `resolution`, `width`, `height`, `fps`, `vcodec`, `acodec`, `abr`,
  `vbr`, `tbr`, `protocol`, `formats`, `requested_subtitles`, `chapters`,
  `epoch`, and `filename` (no signed media/subtitle URLs).
- `transcript --json`, `search --json`, `-F --json`, `--flat-playlist --json`,
  and `capabilities --json` emit a **versioned envelope**:
  `{"schema_version":1,"ok":true,"command":"...","empty":false,"data":{...}}`.
  - `transcript`: `data.{language_code,translation_language,format,segments}`
  - `search`: `data.{query,count,results}`
  - `--flat-playlist`: `data.{id,title,url,total_count,count,truncated,entries}`

## Examples

- **Bad:** `yt-blood --dump-json VIDEO_ID | jq '.data.title'` (fails: `--dump-json` is flat, not enveloped)
- **Good:** `yt-blood --dump-json VIDEO_ID | jq -r '.title'`
- **Good:** `yt-blood --flat-playlist -O "%(id)s" PLAYLIST_URL` (prints one line per entry without downloading)
- **Good:** `yt-blood --flat-playlist -I 1-10 --json PLAYLIST_URL | jq -r '.data.entries[].id'`
- **Good:** `yt-blood --flat-playlist --json ytsearch5:"me at the zoo"`
- **Bad:** `yt-blood --no-check-certificates URL` (fails: exit `2`, TLS verification cannot be disabled)
- **Good:** Fix the certificate chain or proxy configuration; never pass `--no-check-certificates`.

## Gotchas

- **Datacenter bot-check (`LOGIN_REQUIRED`) & PO tokens:** Some YouTube videos
  return `Sign in to confirm you're not a bot` or enforce PO tokens on
  timedtext/media requests from cloud/CI IPs. `yt-blood` never bypasses
  `LOGIN_REQUIRED` and has no PO-token generator. Do not retry in a tight
  loop; pass user-supplied `--cookies FILE` if authorized, or report the auth
  requirement and stop.
- **Format `18` without JS runtime:** `yt-blood -f 18 URL` works directly via
  multi-client Innertube fallback even where `yt-dlp` fails without Node/Deno.
- **Exact final extension in `-o`:** `-x --audio-format mp3 -o out.mp3` and
  `--remux-video mkv -o out.mkv` work cleanly using temp staging (no need to
  force `%(ext)s`).
- **Live playlist/channel limits:** `--dateafter`/`--datebefore` are rejected
  with `--flat-playlist` (flat browse entries omit upload dates), though lazy
  date filtering works on non-flat live browse; supported channel tabs are
  `/videos`, `/shorts`, `/streams`, `/playlists`, and `/featured` (other tabs
  such as `/about` and `/community` exit `2`); browse paging defaults to 20
  pages and search to 10 pages, configurable via `--max-pages` (`1..=100`, with
  `data.truncated: true` when capped); `--flat-playlist` supports `ytsearch:`
  and `-O`/`--print`.
- **Self-update:** `yt-blood update --check --json` checks for newer releases
  without writing files (defaults to `nightly`; pass `--update-channel stable`
  or `--update-version <tag>` to override). `yt-blood update` / `-U` downloads
  and verifies `SHA256SUMS.txt` over HTTPS-only `curl`, smoke-tests `--version`,
  and atomically replaces the binary. Normal runs never auto-update, and
  combining update flags with download/batch inputs exits `2`.
- **Redaction:** Never print or commit cookie files, auth headers, or signed
  `googlevideo.com` URLs; `yt-blood` redacts secrets in errors automatically.
