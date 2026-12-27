# Extractor waves and fixture protocol

This document defines how site extractors are added to `yt-blood` in small,
offline-tested waves. A wave is at most three site extractors in one PR. Each site
must ship with a success fixture, an empty fixture, a malformed fixture, and
explicit unsupported-path coverage before it is registered in
`builtin_registry()`.

## Fixture and captured-parity protocol

1. **Prefer captured, sanitized upstream responses.** A captured fixture is an HTML
   or JSON document returned for a real public URL, with cookies, authorization
   headers, session identifiers, signed CDN query parameters, and personal data
   removed. The fixture table below records whether the source was captured or
   synthetic. No raw capture containing secrets is committed.
2. **Synthetic fixtures must model a documented public shape.** When a raw capture
   cannot be used, construct the smallest HTML document containing the site's
   embedded JSON marker and fields used by the extractor. Do not invent fields or
   behaviors that the parser does not exercise. Mark the source as synthetic in the
   table rather than implying upstream capture.
3. **One fixture family per pilot.** Files live at
   `tests/fixtures/extractor_waves/<site>_<case>.html`:
   - `success`: complete metadata and at least two playable formats.
   - `empty`: valid markup and payload shape with no playable media.
   - `malformed`: truncated or invalid embedded JSON.
4. **Unsupported paths have assertions.** Each pilot test calls routing and parsing
   with host-matching but unsupported paths and expects `UnsupportedUrl`.
5. **Tests are offline and deterministic.** Tests read local fixtures only; they
   never request live sites, resolve `client_id` values, or follow media URLs. Error
   assertions check the typed error kind and a stable, actionable message fragment.
6. **Parity evidence stays honest.** For every wave, the coverage table lists the
   supported URL shapes, metadata fields, formats, provenance, and known gaps against
   real `yt-dlp`. A missing upstream feature is documented as a gap, not guessed.
7. **Validation stays bounded.** Site payloads use the existing bounded input path:
   HTML content type, `MAX_HTML_BYTES`, a single embedded JSON value scanner, and
   existing URL/MIME/interval validation through `ExtractedMedia` validation.

## Wave 1 pilots

Fixture provenance: the committed Wave 1 HTML files are **synthetic** minimal
documents modeling the public embedded-data shapes. They are not raw upstream
captures. Each fixture uses `example.com`, `example` CDN, or `sndcdn.com`-style
placeholder URLs and contains no cookies, tokens, or session data.

| Pilot | URL routing | Embedded payload | Extracted data | Unsupported examples | Known gaps |
| --- | --- | --- | --- | --- | --- |
| Vimeo | `vimeo.com`, `www.vimeo.com`, `m.vimeo.com` numeric IDs (one or two path segments); `player.vimeo.com/video/<numeric-id>` | JSON object after `window.playerConfig = ` | Video ID/title/description/duration/owner name/thumbnail; progressive URLs with MIME, width, height; HLS URLs from `request.files.hls.cdns` | `/channels/...`, nonnumeric IDs, non-`/video/` player paths | No authentication/private or age-gated videos, no JavaScript execution/interpolation, no Vimeo API fallback, no subtitles, no HLS variant bitrate/quality extraction, no full format ranking, and no thumbnail variant selection. |
| SoundCloud | `soundcloud.com`, `www.soundcloud.com`, `m.soundcloud.com`; exactly `/<user>/<track>` | JSON array after `window.__sc_hydration = ` containing a `sound` hydratable item with its track fields under `data` | Track ID/title/description/duration in seconds/username/artwork or avatar thumbnail; `progressive` and `hls` transcoding URLs and MIME types | `/discover`, `/stream`, reserved top-level paths, `/sets/...`, one-segment paths | No `client_id` discovery, API resolution, or live transcoding fetch; fixture URLs are already direct playable placeholders. No playlists/sets, likes/reposts, private tracks, or waveform/artwork size upgrades. |
| Twitter/X | `twitter.com`, `www.twitter.com`, `mobile.twitter.com`, `x.com`, `www.x.com`, `mobile.x.com`; `/status/<digits>` or `/statuses/<digits>` under any user path | JSON object after `window.__INITIAL_STATE__ = ` with `tweet` or direct tweet-shaped object | Tweet ID/text/author; video or animated GIF media thumbnail, duration, and HTTP/HLS variant URLs from `video_info.variants` | `/home`, `/explore`, nonnumeric status IDs, profile paths | No guest-token/GraphQL/syndication fetch, no login-only or age-restricted posts, no quoted/retweeted nested video traversal, no Spaces/live audio, no variant bitrate ranking, and no card/media-external playback handling. |

## Wave 1 implementation notes

- All three extractors are registered in `app/extractors.blood` with priority `10`
  above the generic extractor, so supported hosts route to the site extractor and
  unsupported paths fail explicitly instead of falling back to generic HTML guessing.
- Embedded JSON is extracted with a bounded scanner that balances braces/brackets
  while respecting JSON strings and escapes. Truncated payloads fail as
  `InvalidHtml`; missing valid payloads fail as `NoMedia` or `InvalidMetadata`.
- Format IDs are sequential within one extracted media item (`progressive-1`,
  `hls-2`, `http-1`, and so on) so each returned format remains uniquely addressable.
- Wave 1 tests live in `app/extractor_waves_tests.blood` and are selected with
  `blood test -k "extractor wave"`.

## Next waves

Future waves follow the same fixture and documentation rules. Update this table with
each new pilot's provenance, supported shapes, and honest gaps before merging its
phase PR.
