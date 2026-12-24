# Architecture and operation

## Prerequisites

An already configured Skylight Calendar MAX with Fully Kiosk Browser and its licensed Remote Admin features, Home Assistant with the Fully Kiosk integration, and a separately managed always-on media host. This guide describes the working configuration; it does not provide a way to bypass device restrictions, install APKs, or gain administrative access.

- [Official Fully Kiosk information](https://www.fully-kiosk.com/)
- [Home Assistant Fully Kiosk integration](https://www.home-assistant.io/integrations/fully_kiosk/)
- [rclone documentation](https://rclone.org/docs/)

## Data flow

```mermaid
flowchart LR
  D[Drive active photo folder] --> S[Media host sync and cache]
  S --> H[Local HTTP slideshow player]
  H --> F[Fully Kiosk screensaver]
  A[Home Assistant dashboard] --> F
  F -->|Device telemetry| A
  A -->|Sync request and settings| S
```

A private Google Drive folder is synchronized to a local media cache every 30 minutes. A local HTTP server exposes the player, a newline-separated media manifest and a small runtime settings document. A separate host-side bridge polls HA settings and sync requests every 10 seconds. It reports sync progress, completion and errors to HA; it does not synchronize all photos every 10 seconds.

Use a dedicated, non-public network service; do not expose Remote Admin, tokens or private media to the internet. Store credentials outside the served directory and repository. Do not serve backups, logs or settings exports.

## Fully

1. Configure the start URL to your own HA dashboard.
2. Point the screensaver playlist at your own media host's slideshow URL.
3. Set an idle delay of 120 seconds; confirm that touching the screensaver returns to the dashboard.
4. Keep launch-on-boot and restart-after-crash settings enabled when appropriate; verify recovery physically as well as through HA. The tested device could fall back to the native calendar app after restart.
5. Keep a private Remote Admin settings backup, and verify how to reopen Fully from Android if the remote interface goes offline.

## Media workflow

The installed player uses randomized order, refreshed media lists and runtime photo/fade settings. The tested photo duration range is 5–600 seconds and dissolve range 0–5 seconds (defaults 120 seconds and 1.5 seconds). Supported filename extensions in that implementation are JPEG/JPG, PNG, MOV and MP4, although actual playback depends on device codec support. Video is muted and advances on completion. Changes take effect on the next transition, not necessarily in the current photo timer.

The installation includes an optional email intake/album routing workflow: an approved-sender list, authenticated inbound mail, allowlisted attachment types, album selection by subject/body, and active-folder reconciliation. If the selected album is empty, retain the prior playable rotation. Copy and verify newly selected files before retiring the old active set to a holding folder. Never delete user source photos as part of playback rotation. Specific email addresses, folder identifiers and production code are intentionally not included.

## Home Assistant monitoring and controls

Discover your own entity IDs in Settings → Devices & Services → Fully Kiosk. Useful telemetry includes free system memory, current page, foreground app, screensaver and screen state. A bring-to-foreground button may restore Fully when the native calendar takes over. Any memory and restart thresholds should be treated as installation-specific.

Do not assume HA presence confirms a visible slideshow. Check the physical display, touch behavior, timer and alarm handling independently. See [the recovery notes](recovery.md) before adding any automated recovery. No installation or configuration changes are required to read the documentation.
