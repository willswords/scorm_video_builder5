# SCORM Video Builder (Version 5)

A browser-based tool that wraps a video file into a SCORM 1.2 package ready to upload to any compatible LMS (Cornerstone, Absorb, SABA, etc.).

## How to use it

1. **Open** `scorm_video_builder5.html` in your local browser (do not open from a network drive or SharePoint — it must be a local file).
2. **Fill in the cards, top to bottom:**
   1. **Video** — drop the .mp4 or click to browse, or an HLS stream as a .zip (see [HLS streams](#hls-streams)). **Preview video** lets you check it.
   2. **Captions** *(optional)* — a .vtt or .srt file (SRT is converted to VTT). **Preview and edit captions** lets you fix a cue's text or timing in place. **Show captions by default** decides whether they're on when the course opens.
   3. **Course details:**
      - **Course title** and **Description** — shown in the LMS course catalog and above the video.
      - **Show the course title and Exit button above the video** — on by default. Turn it off when the LMS already shows them (Cornerstone does); the video then gets the space. Learners leave through the LMS, and their progress is still saved. If the acknowledgement on exit (below) is on, the Exit button stays, because the learner confirms the acknowledgement there.
      - **Pass threshold** — how much of the video the learner must watch to complete the course (default 100%). Skipped parts don't count.
      - **Don't let learners skip ahead** — off by default. When on, learners can't move past the furthest point they've watched (by dragging or clicking the seek bar, or with the keyboard); they can still go back and rewatch. For clients who require the video to be watched from start to finish. Playback speed isn't limited.
      - **Allow learner to mark themselves complete** — shows a **Mark complete** button so the learner can complete before reaching the threshold. You can choose how much they must watch before the button appears.
      - **Start playing automatically** — plays when the course opens, from where the learner left off. Some browsers and LMSs block this; the learner then presses play as usual.
      - **Show acknowledgement on exit after completion** — a message (for example "I confirm that I have watched this video…") the learner must confirm, with a **Yes** or **Acknowledge** button, before the course closes.
      - **Player theme** — the player's look. Every theme can also be switched by the learner from the player.
   4. **External resources** *(optional)* — links shown below the video (for example, a policy document). Add a title and URL; click a link to edit it, drag to reorder, or remove it.
3. **Click Generate SCORM Package** to save a .zip file.
4. **Upload the .zip** to your LMS as a new SCORM 1.2 course.

## HLS streams

Instead of an MP4, step 1 also takes an HLS stream: a .zip with an `.m3u8` playlist and the segment files it lists (`.ts`, or `.m4s` with an init segment), as video tools such as ffmpeg produce them. A stream in several qualities works too: zip the main playlist with each quality's playlist and segments, in their folders. The player then picks the quality that suits each learner's connection.

The builder checks the stream before packaging. It says so if a file the playlists name isn't in the zip, if a playlist points to files on the web, if the zip holds more than one stream, or if the stream is protected with DRM (AES-128 encryption is fine, with its key file in the zip). A playlist that was never marked as finished is marked as finished in the package, so it doesn't play as a live stream. Files in the zip that the playlists don't name are left out.

In the package the stream is in a `video` folder, with `hls.min.js` next to the player. That's [hls.js](https://github.com/video-dev/hls.js) (Apache License 2.0, see `hls.js-LICENSE.txt`), which plays HLS in Chrome, Edge and Firefox; Safari plays it itself. The builder includes its own copy, so it works offline. Importing a package with a stream brings the stream back.

### Making a stream in several qualities from an MP4

Several qualities are what help learners on slow or unreliable connections: the player drops to a lower quality instead of stopping to load, and goes back up when the connection improves. `make-hls.ps1` makes them from an MP4 with ffmpeg:

```powershell
.\make-hls.ps1 "C:\Videos\Safety briefing.mp4"
```

It writes `Safety briefing-hls.zip` next to the video, with 1080p, 720p and 480p. It only makes the sizes up to the video's own, so a 720p video gets 720p and 480p. Drop the zip on step 1 of the builder.

- **Needs** ffmpeg and ffprobe. To install them: `winget install Gyan.FFmpeg`, then open a new PowerShell window.
- **Options:**
  - `-Qualities 720,480,360` chooses other sizes.
  - `-Preset veryfast` is quicker, at the cost of larger files; the default is `medium`.
  - `-Output <file.zip>` names the zip.
  - `-Force` replaces an existing zip.
  - `Get-Help .\make-hls.ps1 -Detailed` explains them all.
- **Portrait and phone videos** are handled: the sizes apply to the shorter side, and a video recorded sideways comes out upright.
- **The encoding:** H.264 video at about 5, 2.8 and 1.4 Mbit/s, AAC sound at 128 kbit/s, 6-second segments, and a keyframe every 2 seconds so the player can switch quality cleanly.
- **Time:** about a quarter to half of the video's length on a typical PC with the default preset.
- **If Windows blocks the script** ("running scripts is disabled on this system"), run it as:

  ```powershell
  powershell -ExecutionPolicy Bypass -File .\make-hls.ps1 "C:\Videos\Safety briefing.mp4"
  ```

## Updating a package you built earlier

1. Open the builder and drop the old `.zip` on **Start from an existing package** at the bottom, or click it to browse. The video, captions, and all settings are loaded.
2. Make your changes. You can replace the video or captions, edit the title or threshold, add links, and so on.
3. Click **Generate SCORM Package**.

Leave **Keep the original course ID** ticked when the new package replaces a course already in your LMS, so the LMS recognises it as the same course. Untick it to make a separate, new course.

Only packages made with this tool can be imported. Importing and rebuilding is also how an older package gets the current player.

## Chrome extension

The non-branded builder is also available as a Chrome extension (in `chrome-extension/`). It's the same tool: click the extension's toolbar button and the builder opens in a tab, or comes to the front if it's already open. It needs no permissions and, like the HTML file, runs entirely in the browser. The only difference is that the "save this page to your desktop" link is left out, since there's no page to save.

**To install it for yourself** (or to try a change):

1. In Chrome, go to `chrome://extensions` and turn on **Developer mode** (top right).
2. Click **Load unpacked** and choose the `chrome-extension` folder.
3. Pin it from the puzzle-piece menu so the button stays on the toolbar.

After changing the builder, rebuild the extension, then click the reload button on the extension's card in `chrome://extensions`.

**Rebuilding.** `chrome-extension/builder.html` and `builder.js` are generated from `scorm_video_builder5-non-branded.html`, so edit the builder, never those two files, and then run (Node.js needed):

```powershell
node chrome-extension/build.js
```

Chrome extensions can't run a page's inline script, so the build moves the builder's script into `builder.js`. If a later change to the builder means the build can't find something it changes, it stops and says what, rather than making a broken extension.

**Publishing to the Chrome Web Store.** The build also writes `scorm_video_builder5-chrome-extension.zip` (not kept in git): that's the file to upload in the Chrome Web Store developer dashboard. Raise `version` in `chrome-extension/manifest.json` before each upload; the store rejects a version it already has. `chrome-extension/store/` has the listing: `listing.md` (the description and the answers for the store's privacy questions) and the store icon, screenshots and promo tile. It isn't part of the extension's zip.

## What the learner sees

The course title and Exit button (unless turned off), the description, and the video. The playback controls sit over the bottom of the video and hide while it plays; moving the mouse over the video (or tapping it, or pressing Tab) brings them back. They include:

- play/pause, back 5 seconds, time, and volume
- how much has been watched against the threshold ("Watched 40% of 90%"), the completion status, and the **Mark complete** button if allowed — in a narrow window these move just below the video
- captions, playback speed, theme, and fullscreen

The seek bar shows which parts have been watched. When the learner has watched enough to meet the threshold, the course is marked complete in the LMS automatically. Progress is saved to the LMS, so a returning learner continues where they left off. A message appears below the video only when the learner needs to know something: the course isn't connected to an LMS, the connection to the LMS was lost, or they've exited and can close the window.

## Files in this folder

| File | Purpose |
|------|---------|
| `scorm_video_builder5.html` | The builder — Burns & McDonnell branded theme included |
| `scorm_video_builder5-non-branded.html` | Same tool, no B&M branding — use for other clients |
| `chrome-extension/` | The non-branded builder as a Chrome extension (see [Chrome extension](#chrome-extension)) |
| `index.html` | Pre-built generic player — drop it into a package folder alongside `video.mp4` instead of building through the tool |
| `index.zip` | `index.html` zipped, for downloading |
| `Player Theme Preview.html` | Previews the player themes |
| `placeholder.mp4`, `placeholder.vtt` | A short test video and captions |
| `CHANGELOG.md` | What changed in each update |
| `make-hls.ps1` | Makes an HLS stream in several qualities from an MP4, zipped for the builder (needs ffmpeg) |
| `hls.js-LICENSE.txt` | The licence of hls.js, which the builders include to play HLS streams |

## Testing a package before uploading it

The **SCORM Test LMS** is a local test LMS (SCORM 1.2, SCORM 2004 and xAPI) for checking any package, from this tool or others, before you upload it to your LMS. It's kept in its own repository: [github.com/willswords/scorm-test-lms](https://github.com/willswords/scorm-test-lms). See its [README](https://github.com/willswords/scorm-test-lms#readme) for how to run it, and [STORYLINE-NAVIGATION.md](https://github.com/willswords/scorm-test-lms/blob/main/STORYLINE-NAVIGATION.md) for how navigation locking works in Storyline packages (menu, seekbar, Prev/Next).

## Notes

- The builder runs entirely in your browser. Nothing is uploaded to any server.
- Captions are not baked into the package — the player reads `captions.vtt` from the package folder at runtime. To add or update captions after packaging, just replace that file in the zip.
- Package settings (completion threshold, self-complete, acknowledgement, title and Exit button, skipping ahead) can also be overridden after packaging by editing `config.xml` inside the zip.
