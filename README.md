# Fortnite PC Tweaks

## Website

The project website is `index.html`. To publish it with GitHub Pages, open the repository's **Settings → Pages**, select **Deploy from a branch**, choose `main` and `/(root)`, then save. GitHub documents the publishing options here: <https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site>.

A personal, safe baseline for Fortnite on Windows with an AMD Radeon RX 7700 series GPU and controller. The exact GPU model was not confirmed. The goal is stable frame pacing, responsive input, and a steadier home connection.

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

Install the current driver from AMD's official RX 7700 XT page: <https://www.amd.com/en/support/downloads/drivers.html/graphics/radeon-rx/radeon-rx-7000-series/amd-radeon-rx-7700-xt.html>

In AMD Software, create a Fortnite game profile and try **Radeon Anti-Lag: On**. Keep other latency and frame-generation features off while comparing so you can tell which setting changes the result. AMD describes Anti-Lag here: <https://www.amd.com/en/resources/support-articles/faqs/DH3-033.html>

## Controller baseline

- Connect by USB for the first comparison. This removes wireless interference as a variable.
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
