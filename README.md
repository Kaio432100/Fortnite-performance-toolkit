# Fortnite PC Tweaks

## Website

The project website is `index.html`. To publish it with GitHub Pages, open the repository's **Settings → Pages**, select **Deploy from a branch**, choose `main` and `/(root)`, then save. GitHub documents the publishing options here: <https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site>.

The website also includes a searchable, browse-only list of 264 setting names from the New World Tweaks catalog installed on this PC. `settings-catalog.json` stores the names and catalog metadata. The browser page does not apply those settings; the PowerShell utility below still applies only its reversible Windows gaming profile.

A personal Fortnite optimization toolkit for Windows and controller. The goal is the lowest practical local input delay and highest stable FPS. No utility can guarantee zero latency or reduce the distance to an online game server.

## Windows utility

Download `Fortnite-Tweaks.ps1` from the repository and run it in PowerShell. Choose **1** to save your current Windows settings and apply the profile, **2** to restore the saved settings, or **3** to check an Epic ping endpoint. The profile enables Windows Game Mode, disables background game capture, and selects the High Performance power plan only if Windows already provides it. That plan may use more power and create more heat. The tool does not edit Fortnite files, controller drivers, or network stack settings.

The script changes values under your Windows user account and saves a backup at `%LOCALAPPDATA%\FortnitePerformanceToolkit\backup.json`. Run Restore to return the saved values and power plan. The profile may produce little or no measurable FPS change; compare in a busy match before deciding whether to keep it.

## Fortnite settings

Start here, then change one setting at a time and compare in the same Creative map or match.

### Video

- **Window Mode:** Fullscreen
- **V-Sync:** Off
- **Frame Rate Limit:** cap near the monitor refresh rate, but below the FPS you can consistently hold. Starting points: 141 for 144 Hz, 162 for 165 Hz, 237 for 240 Hz.
- **Rendering Mode:** Performance Mode for a competitive low-detail baseline. If it stutters repeatedly after shader warm-up, compare DirectX 12 on the same route and map.
- **Shadows, Effects, Post Processing:** Low or Off
- **View Distance:** Medium; use Far if you prefer the extra visibility and the frame rate stays stable
- **Motion Blur:** Off

Epic's help page explains how to enable Performance Mode: <https://www.epicgames.com/help/c-45487929/c-35761596/a20197720>

### AMD Software

Check the exact GPU model and get its current driver from AMD's official driver page: <https://www.amd.com/en/support/download/drivers.html>

In AMD Software, create a Fortnite game profile and try **Radeon Anti-Lag: On**. Keep other latency and frame-generation features off while comparing so you can tell which setting changes the result. AMD describes Anti-Lag here: <https://www.amd.com/en/resources/support-articles/faqs/DH3-033.html>

## Controller baseline

- Connect by USB for the first comparison. This removes wireless interference as a variable.
- Set edit, reset, and pickup/interact with Fortnite's built-in controller bindings. Keep a bind to one game action; this project does not add gameplay macros.
- Keep your current sensitivity at first. Make small changes and practice each one before judging it.
- Lower stick deadzones only until drift appears, then raise them slightly until the sticks stay still.
- Use Fortnite's built-in controller settings. Avoid stacking multiple remappers or controller utilities.

## Ping and packet loss

- Use Ethernet if available; otherwise play close to the router and compare 5 GHz Wi-Fi with Ethernet if you can.
- Pick the nearest matchmaking region rather than relying on Auto if Auto chooses a farther region.
- Pause large downloads, cloud backups, and uploads on your network while playing. Upload saturation can cause ping spikes.
- Avoid VPNs while diagnosing. They can add another network hop.
- Enable Fortnite's network debug stats and note ping and packet loss during an actual match.
- Run `scripts\Test-FortnitePing.ps1` to send 50 ICMP pings to an Epic endpoint. This checks basic route stability; it does not exactly reproduce Fortnite's gameplay traffic.

Epic's troubleshooting guide covers the ping test and interpreting packet loss: <https://www.epicgames.com/help/c-37371353/a22355516?lang=en-US>

## Run the ping check

Open PowerShell in this folder and run:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Test-FortnitePing.ps1
```

The script only sends ping requests and prints a summary. It does not change system, router, or Fortnite settings. You can choose another regional endpoint with `-HostName`.

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Test-FortnitePing.ps1 -HostName ping-va.ds.on.epicgames.com
```

## Notes

There is no client-side setting that can guarantee a lower ping. If the ping is stable to the endpoint but high in a match, the game server region or ISP route may be the limiting factor. If packet loss or spikes appear only when the home connection is busy, investigate upload/download saturation or Wi-Fi first.
