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
- **No self-update execution:** `--update` / `-U` refuses to modify binaries or
  fetch executable code from the network.
