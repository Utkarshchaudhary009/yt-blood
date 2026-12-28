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
   `tests/fixtures/extractor_waves/<site>_<case>.html` for HTML-embedded payloads,
   or `<site>_<case>.json` for API/GraphQL response shapes when the site does not
   expose media data in HTML and the wave documents that provenance:
   - `success`: complete metadata and at least two playable formats.
   - `empty`: valid markup or API payload with no playable media, or an explicit
     unavailable payload for sites whose empty response is an error/null state.
   - `malformed`: truncated or invalid embedded JSON.
   - `pagination` (when the site uses cursor pagination): a bounded API/GraphQL
     response with entries and next-page metadata.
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
8. **Pagination stays an API boundary.** `ExtractedPage`, `ExtractedPageEntry`, and
   `extract_page_list(extractor_key, content_type, body)` parse one offline
   JSON/GraphQL page with at most `MAX_PAGE_ENTRIES` entries and an opaque cursor of
   at most `MAX_CURSOR_BYTES` bytes. Pagination parsing never fetches a next page and
   returns `has_more` plus `next_cursor` for a later caller to request.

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

## Wave 2 pilots

Fixture provenance: the committed Wave 2 fixtures are **synthetic** minimal
documents modeling public embedded JSON and GraphQL response shapes. They are not
raw upstream captures. TikTok and Instagram use HTML fixtures with script JSON;
Twitch uses a JSON fixture because clip media is read from a GraphQL response, while
its HTML clip page is explicitly rejected as unsupported offline input. Pagination
fixtures are synthetic JSON/GraphQL page documents with placeholder CDN URLs and no
cookies, tokens, or session data.

| Pilot | URL routing | Embedded payload | Extracted data | Unsupported examples | Known gaps |
| --- | --- | --- | --- | --- | --- |
| TikTok | `tiktok.com`, `www.tiktok.com`, `m.tiktok.com`; `/@user/video/<numeric-id>` anywhere in the path, plus `m.tiktok.com/v/<numeric-id>.html` | JSON script with id `__UNIVERSAL_DATA_FOR_REHYDRATION__`; `__DEFAULT_SCOPE__` -> `webapp.video-detail` -> `itemInfo.itemStruct` | Video ID/description/author nickname or unique ID/duration/thumbnail/video URL; `bitrateInfo[].PlayAddr.UrlList` formats with dimensions, then `downloadAddr`/`playAddr` fallbacks; unavailable status codes report `NoMedia` | Profiles, `/foryou`, nonnumeric IDs, short-link hosts | No redirect following for `vm.tiktok.com`/`vt.tiktok.com`, no web API or signed-URL refresh, no live/photo posts, no music/audio formats, no subtitle extraction, and no cookie/login or region-gated handling. |
| Instagram | `instagram.com`, `www.instagram.com`, `m.instagram.com`; `/p/`, `/reel/`, `/reels/`, or `/tv/` shortcode path | Every `data-sjs` JSON script scanned for `xig_polaris_media` objects; current `if_not_gated_logged_out` wrapper is unwrapped when it contains the media object | Media `pk` or `code`/caption/username/duration/thumbnail; `video_versions` HTTP/HTTPS formats with dimensions and MIME by extension; image-only posts report `NoMedia` | Profiles, stories, `/explore`, non-shortcode paths, `/share` URLs | No login/cookie/session handling, no shortcode redirect or `share` URL resolution, no image/carousel/photo extraction, no audio, no DASH, no subtitle/caption tracks, and no GraphQL/API fallback. |
| Twitch | `twitch.tv`, `www.twitch.tv`, `m.twitch.tv` clip paths and `clips.twitch.tv/<slug>`; numeric `/videos/<id>` is recognized only to report the VOD access-token gap | Offline JSON GraphQL response with `data.clip`, `assets[].videoQualities[].sourceURL`, or top-level `videoQualities[].sourceURL`; missing content type is treated as JSON input for library callers | Clip ID/slug/title/broadcaster/duration/thumbnail; MP4 quality URLs (HTTP/HTTPS); unavailable/null clip reports `NoMedia`; raw HTML clip pages report `NoMedia` requiring a GraphQL response | Channels, `/directory`, VOD playback without access token, HTML clip pages | No Twitch GraphQL request construction, client ID, playback access token or signature exchange, no live streams, no VOD/HLS/DASH playback, no clips listing, and no chat/subtitles. |

## Wave 2 implementation notes

- The three extractors are registered with priority `10` above the generic
  extractor. Their host matchers route supported hosts to the site parser and return
  typed `UnsupportedUrl` errors for unsupported paths instead of falling back to
  generic HTML guessing.
- TikTok and Instagram accept HTML `text/html`/`application/xhtml+xml` content types
  and reuse the bounded embedded JSON scanner. Instagram unwraps the current
  `if_not_gated_logged_out` media object when present. Twitch accepts JSON content
  types or a missing content type for clip media; HTML clip pages and VOD URLs fail
  as documented `NoMedia` gaps because the needed GraphQL/request context is not
  available offline.
- Pagination is an offline one-page API boundary exposed as
  `extract_page_list(extractor_key, content_type, body) -> ExtractedPage`. Each
  parser reads one API/GraphQL page and returns bounded `entries`, `has_more`, and
  an opaque `next_cursor`; it never fetches the next page.
  - TikTok page: `itemList`, `cursor`, `hasMore`.
  - Instagram page: `data.user.edge_owner_to_timeline_media.edges` and
    `page_info`.
  - Twitch page: `data.user.videos.edges` and `pageInfo`.
- Entry IDs, URLs, titles, cursors, and page sizes are validated at the boundary:
  more than `MAX_PAGE_ENTRIES` entries or a cursor longer than `MAX_CURSOR_BYTES`
  fails as `InvalidMetadata`; `has_more` with no entries also fails as
  `InvalidMetadata`. Present but malformed `page_info`/`pageInfo` objects, cursor
  types, and boolean flags fail as `InvalidMetadata` instead of silently ending
  pagination. TikTok page entries require numeric IDs and emit URLs only for
  validated handle characters. Twitch video entries synthesize VOD URLs when
  `url` is absent, while clip entries leave the URL absent rather than guessing a
  VOD link from a clip ID.
- Wave 2 tests live in `app/extractor_waves_tests.blood` and are selected with
  `blood test -k "extractor wave"`.

## Next waves

Future waves follow the same fixture and documentation rules. Update this table with
each new pilot's provenance, supported shapes, and honest gaps before merging its
phase PR.
