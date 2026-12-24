# Memory pressure and browser recovery

On December 12, 2026, Android terminated Fully because of low memory. Home Assistant lost contact one second later. Free memory had declined over many hours on two occasions. The system-wide readings cannot identify which process consumed the memory.

![System free memory declined twice, rose after a restart and went unreported during the outage.](memory.png)

The chart shows hourly averages before the outage and individual readings after recovery. Times below are Pacific. The gap represents unavailable readings.

## What happened

| Time | Observation |
| --- | --- |
| Dec 6–9 | Hourly averages were roughly 1,740–1,910 MB free. |
| Dec 10, 18:00 to Dec 11, noon | The hourly mean fell from 1,876 to 325 MB. |
| Dec 11, 16:48 | Fully logged a restart after an uncaught crash. Readings either side rose from 254.8 to 3,042.3 MB. |
| Dec 12, midnight to noon | Hourly averages fell from 1,078 to 493 MB. |
| Dec 12, 22:49:19, 22:52:37 and 22:56:50 | Android recorded three low-memory exits for the Fully foreground service. |
| Dec 12, 22:56:33 | Last available reading was 282.7 MB free. |
| Dec 12, 22:57:16 | Android recorded Low Memory for the main Fully process. The WebView sandbox exit was labelled “isolated not needed.” |
| Dec 12, 22:57:17 | Fully entities became unavailable together. |
| Dec 13, 19:59:24 | After manual reopening, Home Assistant reported 2,587.9 MB free. The screensaver resumed two minutes later. |

For diagnosis, compare Home Assistant history with **Remote Admin → Fully Log → Logcat**. Fully’s own log lacked a crash event for the December 12 outage. The earlier December 7 WebView crash was a separate event.

## Check the configuration

Use **Export/Import → Export Settings** before editing. Verify that the JSON appears in the selected storage location. Keep a private copy off the device. The test device had an app-specific backup. No restore test was performed.

| Setting | Verified state |
| --- | --- |
| Other Settings → Restart Fully After Crash | On |
| Other Settings → Restart Fully After Update | On |
| Other Settings → Run as Priority App | On and read-only, labelled always enabled on Android 8+ |
| Device Management → Keep Screen On | On |
| Launch on Boot | On |
| Screensaver Timer | 120 seconds |

All four recovery and screen settings were already enabled. Advanced Keep Screen On, maintenance mode and kiosk lockdown remained off.

## Test a responsive display

1. Record free memory, current page, foreground app and screensaver state. Confirm someone can reopen Fully locally if necessary.
2. In Home Assistant, select the display’s **Restart browser** button. Verify the entity ID before running the action once. Avoid the separate device restart control.
3. Leave the screen untouched. Verify the dashboard, wait for the idle timer and allow for Home Assistant polling. Check physical playback and touch separately.

Example Home Assistant action using the test installation’s entity name.

```yaml
action: button.press
target:
  entity_id: button.skylight_max_restart_browser
```

| Dec 13 test | Home Assistant observation | Free memory |
| --- | --- | ---: |
| 20:24:48 | Browser restart requested | 2,255.8 MB |
| 20:25:18 | Dashboard reported, Fully in foreground, screensaver off | 2,329.2 MB |
| 20:27:19 | Screensaver on again after 121 seconds | 2,238.1 MB |

This confirms the control path and idle transition. Physical playback and touch were not retested. The device started with ample memory and the short-lived increase disappeared. Subsequent low-memory tests are documented below.

## When Fully is offline

Keep an independent five-minute alert on the foreground sensor becoming unavailable, with a startup check. Notification delivery was verified. If Fully cannot respond, reopen it from Android Apps and confirm dashboard and slideshow recovery. The tested setup had no reliable independent ADB connection, so no ADB automation was installed.

## Safeguards and subsequent evidence

In the test installation, a guarded recovery automation was deployed: below 700 MB for 15 minutes, verify that Fully is foreground, the expected dashboard is loaded, the screen and screensaver are on, and telemetry is fresh. Apply a six-hour cooldown and verify after five minutes. The separate urgent low-memory alert uses a 400 MB threshold. These are experimental installation-specific thresholds, not universal Android requirements. Do not automatically reboot the device or repeatedly issue restarts. The existing browser-recovery automation has not been replaced.

### Seven-day review (December 16–23)

Of 161 reported completed hourly means, 115 were below 700 MB and 63 below 400 MB; six hourly readings were missing during a longer connectivity interruption. Seventeen distinct browser restart requests were recorded. Only two reached 700 MB at the five- or thirty-minute checkpoints, both on December 19. Median changes were +42.1 MB at five minutes and +5.3 MB at thirty minutes. The latest fourteen requests all missed the target. A prior four-hour dashboard-only observation also showed declining RAM, so it did not establish the slideshow as the cause.

### December 23 comparison

| Test | Before (MB) | First after (MB) | Subsequent reading (MB) |
| --- | ---: | ---: | ---: |
| Fully app restart (Remote Admin) | 327.6 | 383.0 | 330.4 approximately 2.5 minutes later |
| Owner-initiated Android restart | 329.5 | 2783.7 | 2719.8 after returning Fully to foreground |

The app restart was acknowledged by Fully Remote Admin and the service briefly disconnected before returning. The screensaver resumed according to HA after approximately two minutes; the gain in free RAM was already gone. The app's reported managed heap had ample free space before the test, but that reading does not measure full-process PSS, native allocations or WebView renderer memory.

The Home Assistant device-restart button returned HTTP 500 on this installation. The owner performed a normal Android restart using the hardware power-menu Restart option. After telemetry returned, Android initially showed the native Skylight application in the foreground. HA's Bring to foreground action restored Fully; photo-mode restoration and ongoing memory trend were pending verification at the initial reading. No settings were changed and no additional reboot was performed. Never choose Factory Reset for this procedure.

A full Android restart substantially recovered system-wide free memory in this test; an app restart did not. This does not identify the allocation source. Next steps are read-only process-memory/exit-reason inspection where available, and controlled dashboard-only and slideshow-only comparisons from comparable initial memory states. Track memory for hours and preserve missing intervals rather than treating them as zero.
