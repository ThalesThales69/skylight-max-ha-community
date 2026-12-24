# Skylight MAX with Home Assistant and Fully Kiosk

An independent, documented setup for repurposing an already configured 27-inch Skylight Calendar MAX as a Home Assistant touch display with a local photo/video screensaver. It is not an official Skylight product, installer, or Home Assistant custom integration.

## What has been tested

- Android 13, Fully Kiosk Browser 1.61.4 PLUS, Android System WebView 109.0.5414.123.
- Home Assistant dashboard as Fully's start URL; local slideshow as the screensaver playlist, with a 120-second idle timer. Touch returns to the dashboard.
- A separate Mac synchronizes a Google Drive photo folder using rclone, generates a media list, and serves the slideshow over the local network.
- Home Assistant monitors free system memory, foreground app, current page, screen and screensaver state.
- An offline alert and guarded browser recovery were deployed; repeated browser restarts did not reliably recover low memory. A full Android restart recovered substantial free memory in a controlled test.

## Documentation

- [Setup architecture and operation](docs/setup.md)
- [Memory investigation and recovery](docs/recovery.md)

This repository includes privacy-sanitized copies of the deployed slideshow player, host scripts, macOS LaunchAgent templates and HA configuration references. The published copies have been parameterized and are not a one-click installation; no device-installation or privilege-escalation procedure is included. Entity names and URLs must be adapted to your installation. Back up settings and retain a local recovery path; do not factory-reset the display or alter Android security settings based on this guide.

Keep photos, Remote Admin exports, tokens, email addresses, internal dashboard addresses, device identifiers and account-specific configuration out of version control.

## Status

Initial source release candidate, December 2026. The underlying memory-pressure cause is unresolved; a periodic device reboot is not implemented or recommended as a substitute for diagnosis.

## Source

- [Host and player installation guide](docs/source-install.md)
- `host/`: synchronization and HA bridge scripts
- `player/`: local HTML slideshow and optional weather
- `home-assistant/`: critical-memory notification and archived recovery reference

MIT licensed. No affiliation with Skylight, Fully Kiosk, Google, or Home Assistant.
