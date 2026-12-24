# Source installation — manual setup

These are sanitized copies of the deployed Mac and browser scripts. The live originals were not modified. The public copies use configurable paths, HA entity IDs and Drive folder ID; weather is opt-in. Syntax checks do not establish a fully tested installation on another host. The optional email-to-album intake source is not included.

## Prepare the host

1. Install rclone from its official source; configure a Drive remote using your own authorized account. Identify the **active photo folder** root ID. Use a local-only or appropriately restricted media service.
2. Create a private script directory outside the web root (for example `~/SkylightScripts`) and a separate media directory (for example `~/SkylightMedia`). Copy the contents of `host/` into your script directory, except the launchd examples may stay separate.
3. Copy `config.sh.example` to `config.sh`. Fill in HA URL, token file path, rclone binary, remote, folder ID, media directory and your HA helper IDs. Keep the config file and token outside the media directory, with user-only permissions. Use HTTPS for HA credentials where possible. Never log or commit tokens. Copy the HA long-lived token into its separate private file yourself. `chmod 600` on configuration/token and `chmod 700` on executable shell scripts.
4. Copy `player/slideshow.html`, `player/weather.js` and `player/settings.json.example` (rename the last to `settings.json`) into the media directory. Optionally copy `player/weather-config.json.example` to `weather-config.json` and enable it with your own coordinates. Weather requests disclose the configured location to Open-Meteo; leave disabled if not desired.
5. In Home Assistant, create these UI helpers (adjust IDs in config.sh): toggle `input_boolean.skylight_sync_requested`; text `input_text.skylight_sync_status`; number `input_number.skylight_photo_duration` 5–600 seconds, step 5, initial 120; number `input_number.skylight_dissolve_duration` 0–5 seconds, step 0.5, initial 1.5. The bridge expects helper IDs exactly as configured.
6. From the script directory, run `/bin/bash sync-photos.sh` once. Verify the uploaded photos are not changed and the local media manifest contains only expected media. The script uses rclone **copy**, not sync/delete; removed remote media stop appearing in the manifest but may remain in the local cache. Retain cache on error. Monitor disk usage. Run `/bin/bash update-settings.sh` to confirm the local settings match the HA helpers. Avoid simultaneous manual and scheduled runs.
7. Edit the three `host/launchd/*.plist.example` copies based on your absolute paths (replace the double-underscore placeholders, including the media host's LAN-only bind address and rclone binary). Verify with `plutil -lint`. Save as `local.skylight.*.plist` under your user's LaunchAgents directory and load them with launchctl only once you have manually tested the scripts and confirmed local-only access. The server binds only to the specified interface; do not expose it or its media directory to public networks. The scheduled intervals are 1800 seconds for sync and 10 seconds for HA bridge.
8. Point Fully's screensaver playlist at your local server's `slideshow.html` URL. Configure start URL and idle delay separately; verify actual touch, slideshow and photo playback.
9. Set the HA toggle to request synchronization; verify the bridge clears the request and the status helper reports completion or failure. Test with your own non-sensitive sample media first.

## HA alerts

The critical-memory alert JSON is an example of the installed automation with the notification service replaced by a placeholder. Adjust the device entity and notification service, review the action in HA's automation editor, and test it safely. It does not change device state.

The archived browser-recovery reference is a sanitized snapshot for research, **not an installation example**. It was observed to be ineffective for sustained low-memory recovery. Do not install or enable it automatically; it includes application-specific dashboard navigation, helpers and restart logic that require careful review. The five-minute offline alert and full dashboard/notification wiring are not shipped. See [memory investigation](recovery.md).

## Known limitations

- The device-specific managed heap reading does not reveal system or WebView memory ownership.
- The supplied player preserves the tested media-transition logic, which has not yet undergone process-memory profiling. Media decoder/resource retention remains a possible cause, not proven.
- The new configuration plumbing and optional weather privacy change require live end-to-end testing on a separate setup. No automatic full Android reboot is installed.
