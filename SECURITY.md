# Security Policy

## Supported versions

| Version | Supported |
| --- | --- |
| `main` / `nightly` standalone builds | Yes |
| Tagged `v0.1.x` releases | Yes |

## Reporting a vulnerability

Please **do not** open a public issue with exploit details, real cookies,
tokens, or credentials.

Use GitHub's private vulnerability reporting (**Security** → **Report a
vulnerability**) on `Utkarshchaudhary009/yt-blood`. Include:

1. Affected version or commit SHA (`yt-blood --version`)
2. Minimal reproduction steps (with redacted URLs/tokens)
3. Expected vs actual security boundary behavior

## Security invariants

`yt-blood` enforces these boundaries by design and treats violations as bugs:

- **TLS verification cannot be disabled:** `--no-check-certificates` /
  `--no-check-certificate` fail explicitly with exit code `2`.
- **No shell interpolation:** external tools (`curl`, `ffmpeg`, `ffprobe`,
  `--exec` hooks) are executed directly via argv arrays without a shell.
- **Secret redaction:** headers, cookies, Authorization values, userinfo, and
  signed query parameters are redacted in diagnostics and JSON error envelopes.
- **Filtered hook environments:** `--exec` hooks receive an allow-listed
  environment (`PATH`, `HOME`, `TMPDIR`, `LANG`, `LC_ALL`, `USER`, `YT_BLOOD_*`).
- **Path containment:** output templates and sidecar paths reject traversal,
  control characters, and protocol prefixes.
- **Verified, explicit self-update:** normal runs never auto-update. `yt-blood
  update` / `-U` only fetches release assets from GitHub Releases over
  HTTPS-only `curl` (no HTTP redirects, no shell), verifies a single matching
  64-hex SHA-256 entry from `SHA256SUMS.txt` (fail-closed), inspects archive
  entries safely, smoke-tests `--version` in a staging directory next to the
  target binary, and replaces the binary atomically. Combining update flags
  with download or batch inputs fails with exit code `2`.
