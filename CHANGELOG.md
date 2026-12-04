# Change log

## 2026-12-04

### Builder

- **New: `make-hls.ps1` makes an HLS stream in several qualities from an MP4**, so the player can drop to a lower quality on a slow connection instead of stopping to load. It uses ffmpeg to make 1080p, 720p and 480p (only the sizes up to the video's own), with AAC sound, 6-second segments and keyframes every 2 seconds. It zips the result ready for step 1. Portrait videos and phone videos recorded sideways are handled. Options choose other sizes (`-Qualities`), a faster or slower encode (`-Preset`) and the output file. Tested with a 1080p video: in the package the player dropped to 480p at 2 Mbit/s and went back up to 1080p at 50 Mbit/s. See "Making a stream in several qualities" in the README.
- **Playlists with backslashes in their paths** (which ffmpeg can write on Windows) are now read, and the package's copy uses forward slashes.
- **New: HLS streams.** Step 1 also takes a .zip with an HLS stream: an `.m3u8` playlist and its segments (MPEG-TS, or fMP4 with an init segment), or a main playlist with several qualities in their folders. The file card shows the stream's size, length and number of segments (and qualities), and **Preview video** plays it. The builder checks the stream first and explains what's wrong if a file the playlists name is missing from the zip, a playlist points to files on the web, the zip holds more than one stream, or the stream uses DRM (AES-128 encryption is supported). A playlist without `#EXT-X-ENDLIST` gets it in the package, so it isn't played as a live stream, and files the playlists don't name are left out. A SCORM package dropped on step 1 gets a message pointing to **Start from an existing package**. Importing a package with a stream brings the stream back. The builders now include hls.js 1.7.4 (light build, Apache License 2.0, about 390 KB), so streams can be packaged offline; the Chrome extension has it as `hls.min.js`. The Chrome extension is now version 5.1.0.

### Video player

Packages built before this change keep the old player. To update one, import it into the builder (**Start from an existing package**) and build it again.

- **Plays HLS streams.** In a package made from an HLS stream, the player loads the playlist from the `video` folder with hls.js (`hls.min.js`, next to the player) in Chrome, Edge and Firefox, and with the browser's own HLS support in Safari where hls.js can't run. A stream with several qualities switches quality to suit the connection. Everything else works as with an MP4: progress tracking and resuming, captions, the loading message, seek bar previews, and not skipping ahead. The seek bar's previews load the stream only when the learner first points at the seek bar, at the lowest quality. If the stream can't be loaded after a few tries, the player shows the usual "The video couldn't be loaded" message. MP4 packages are unchanged.

## 2026-12-03 — Version 5

Version 5 starts here: `scorm_video_builder5.html` and `scorm_video_builder5-non-branded.html` replace the Version 4 files. Entries below this one are Version 4 (github.com/willswords/scorm_video_builder4).

### Builder

- **New: a Chrome extension version of the non-branded builder** (`chrome-extension/`). The toolbar button opens the builder in a tab, or switches to it if it's already open, and it opens once by itself right after installing. It needs no permissions and works exactly like the HTML file, except that the "save this page to your desktop" link is left out, and a blocked download now says to check that Chrome may download files (rather than to save the tool and open it locally). `node chrome-extension/build.js` generates the extension's page and script from `scorm_video_builder5-non-branded.html` (extensions can't run inline scripts) and writes `scorm_video_builder5-chrome-extension.zip` for the Chrome Web Store. Run it after every change to the non-branded builder. The README explains how to install it unpacked, rebuild it and publish it. `chrome-extension/store/` has the Chrome Web Store listing: the description and privacy answers (`listing.md`), a 128×128 store icon, three 1280×800 screenshots and a 440×280 promo tile.
- **External links can be edited.** Click a link's title or URL, or its ✎ button, to change it in place. Enter or **Save** keeps the change; Esc or **Cancel** discards it. As when adding a link, a URL without `http://` or `https://` gets `https://` in front, and the title and URL can't be left empty (the empty box is marked in red). If you build the package while a link is still being edited, the edit is saved into the package first; if its title or URL is empty, the builder asks you to finish it.
- **The tool is now called the SCORM Video Builder**, matching its file names. The browser tab, the heading and the import error message used to say "SCORM Video Packager". The README now covers every option (caption editing, Mark complete, autoplay, acknowledgement, links) and uses the button's real name, **Generate SCORM Package**.
- **New option: Show the course title and Exit button above the video** (in **Course details**, on by default). Turn it off when the LMS shows its own title and exit button, as Cornerstone does, and the video moves up and gets bigger. Learners then leave through the LMS; the player still saves their progress and closes the LMS session when the window closes. If **Show acknowledgement on exit after completion** is also on, the Exit button stays (only the title is hidden), because the learner confirms the acknowledgement there and that's when completion is sent. The setting is `show-header` in `config.xml`, so it can be changed after packaging, and importing a package keeps it. Packages built before this option keep the title and Exit button.
- **New option: Don't let learners skip ahead** (in **Course details**, off by default). For clients who require the video to be watched from start to finish. When it's on, learners can't move past the furthest point they've watched: not by dragging or clicking the seek bar, not with the arrow, Page Up or End keys, and not with a phone's own fullscreen controls. A short message above the seek bar explains why ("You can't skip ahead of the furthest point you've watched"), and over the part of the seek bar that can't be reached yet, the mouse pointer shows the "not allowed" symbol (a circle with a line through it), including while dragging. Going back to rewatch is always allowed, and once the whole video has been watched, learners can move around freely.
  - The furthest point is the end of the unbroken stretch watched from the start, so it carries over to later visits from the saved progress. A saved position past it (for example, if the option was turned on after learners started) resumes at the furthest point instead.
  - Playback speed isn't limited: a learner can still watch at up to 2×.
  - The setting is `prevent-skip-ahead` in `config.xml`, so it can be changed after packaging, and importing a package keeps it.
- **`Player Theme Preview.html` shows the current player.** The mockup now has the controls over the video with progress in the controls row, and new states: Paused, Watching (controls hidden), Loading, Skip blocked and Connection lost, alongside Resuming, Incomplete, Complete and CC On. Options switch the title and Exit button, the Mark complete button, and a phone-width layout (progress below the video). The Clean theme's resume colour now matches the player.
- **Fixed: dragging text onto the links list could move a link.** Dropping text (for example, a selection from another box) on a link moved the first link. Only dragging a link now reorders the list.

### Video player

Packages built before this change keep the old player. To update one, import it into the builder (**Start from an existing package**) and build it again.

- **The controls sit over the video and hide while the learner watches.** The seek bar and buttons used to sit in a panel below the video the whole time. They're now over the bottom of the video on a dark fade, and:
  - They show when the mouse moves over the video, and hide as soon as it leaves, or after 2.5 seconds without movement while the video plays (the mouse pointer hides with them).
  - They stay while the video is paused (including before it first plays), while the mouse rests on them, while the Theme menu is open, while the seek bar is being dragged, and while the learner is using them from the keyboard. Tab or any keyboard shortcut shows them.
  - On touch screens, a tap on the video shows them; the next tap plays or pauses, as before. They hide again after 2.5 seconds.
  - Hidden controls are only faded out, so keyboard and screen reader users can still reach them.
  - They're light on dark in every theme. The watched part of the seek bar keeps the theme's colour, lightened where it would be too dark to see over video (Most Accessible).
  - The title, the Exit button and the banners stay outside the video, as before.
- **Progress and Mark as complete are in the controls row.** The Watched / Needed (or Autocompletes at) / Status boxes and the **Mark as complete** button used to take up two rows below the video. They're now one compact group in the controls, after the volume: "Watched 40% of 90%", a status pill (Incomplete / ✓ Complete), and a smaller **✓ Mark complete** button. Screen readers also hear what the second figure means ("needed", or "completes automatically at that point").
  - If the group doesn't fit on the controls' line (for example in a narrow LMS frame), it moves to a line just below the video, and moves back when there's room. In windows up to 680px wide it's always below the video.
  - Because it's part of the controls, it hides with them while the video plays.
  - To make room, Theme and Fullscreen now show only their icons at every width (with a tooltip, and their names for screen readers), and the volume slider opens when the mouse is over the speaker or the slider has keyboard focus.
- **The seek bar preview pictures keep up with the mouse.** The picture shown when hovering over (or dragging) the seek bar could freeze while the mouse moved, because every mouse movement restarted the preview's seek, so few of them ever finished. Now only one runs at a time and each one goes to wherever the pointer is when the last finishes, so the picture keeps updating as the mouse moves (in a test with a 60-second 720p video: about 7 times as many pictures during a sweep along the bar, and the longest freeze down from 0.6 to under 0.1 seconds). Pictures already shown are kept (up to 200 per video), so going back over the bar is instant, and while a new one loads the nearest kept picture shows. Firefox and Safari use their faster keyframe seeking for these pictures.
- **A loading spinner shows while the player waits for the video.** A spinner with "Loading video…" appears in the middle of the video (in place of the play icon) while the video loads when the course opens, while it buffers during playback, and while a seek is waiting for data. It waits a moment before appearing, so fast loads and seeks don't flash it, and goes as soon as the video can play. After 10 seconds the message changes to "Still loading… this can take a while on a slow connection". If the video can't be loaded at all (for example, it's missing from the package or the connection drops before it starts), the spinner is replaced by "The video couldn't be loaded. Check your connection, then close and reopen the course." Screen readers announce the message.
- **The player uses the space it's given.** It used to stop at 900px wide (and the video at 500px tall), however large the window or LMS frame. It now grows with the window up to 1600px wide, but no taller than fits: the video stops where it would run past the bottom of the window, after the title and description, so the whole player is visible without scrolling. In a very short window it stays at least 640px wide (if the window is that wide). Narrow windows behave as before.
- **The LMS status line shows only when something needs the learner's attention:** when there's no LMS (standalone), when the connection to the LMS is lost, and after Exit (the "you can close this window" message). While the course is connected normally it's hidden.
- **Captions move out of the way of the controls.** The player now draws the captions itself, instead of the browser, so they sit just above the controls while those show and drop to the bottom of the video when they hide. The text size follows the width of the video. Formatting in the captions file (italics, bold) is kept.
- **The controls fit on one line on phones.** In windows up to 680px wide, the progress group moves below the video and the volume slider is left out (the speaker button still mutes, and phones have volume buttons), so the controls take one line over the video down to about 360px wide. Below that, the right-hand buttons wrap onto a second line.
- In fullscreen, the controls behave the same way over the full-screen video. The second Fullscreen press ("video only") still hides them completely.
- **The player asks the LMS to save far less often.** In many LMSs each save (`LMSCommit`) is a request to the LMS server, and the page can freeze until it finishes. The player used to save every 5 seconds while the video played, and its connection check saved again every 2 seconds, so the LMS got about 40 saves a minute. Now:
  - Progress is saved every 15 seconds while the video plays, counted from when playback starts.
  - It's also saved when the learner pauses, when the video ends, and when they stop seeking (once, 1.5 seconds after the last jump, so dragging the seek bar or holding an arrow key doesn't save over and over).
  - The connection check no longer saves. It reads from the LMS and checks the LMS's error code instead; the regular saves check that the LMS server is still there. A lost connection while the video plays is now noticed at the next save (within about 15 seconds) rather than within 2 seconds.
  - A save the LMS reports as failed, or that leaves an LMS error code, shows the "connection lost" warning, as the connection check did before.
- **Progress is saved when the page is hidden or closed on phones and tablets.** The player used to save and close the LMS session only on `beforeunload`, which iOS Safari and some LMS frames don't send. It now also saves when the page is hidden (for example when switching apps) and does the full save and close on `pagehide` as well. If the browser later brings the page back from its back/forward cache, the session has already ended, so the player pauses and shows the "connection lost" warning.
- **Saved progress can't be overwritten before it's read.** The player now waits until it has loaded the saved progress from the LMS before it saves any, so closing the page in the first moments of a launch can't replace a returning learner's progress with an empty one.

## 2026-11-03

### Builder

- **Captions can be edited in the builder.** **Preview captions** is now **Preview and edit captions**. With it open, each cue's text and timing can be changed in place:
  - **Text:** click a line to edit it. Enter adds a new line within the cue. Emptying a cue's text leaves it out of the package.
  - **Timing:** edit `start --> end` (for example `00:01.000 --> 00:04.500`); any position settings after it can stay. An invalid timing, or an end before the start, is marked in red and isn't used; leaving the field puts the last valid timing back.
  - **▶ Play** plays the preview video from that cue, opening the video preview if needed. **✕** deletes the cue.
  - **+ Add cue** adds a cue where the preview video is paused, in time order, and puts the cursor in it ready to type. It lasts 2 seconds, or ends where the next cue starts if that's sooner, so the two don't show together. This also works for a captions file with no cues yet. Leaving a new cue empty leaves it out of the package.
  - The preview video's captions update as you type. The captions file shows "edited", and the package gets the edited captions.
  - **Download .vtt** saves the captions with your changes. **Undo all changes** goes back to the file as loaded.
  - Cues you don't edit, and any notes or styling in the file, are kept as they were. If nothing is edited, the file goes into the package exactly as before. SRT files are converted to VTT first, as before.

### Video player

Packages built before this change keep the old player. To update one, import it into the builder (**Start from an existing package**) and build it again.

- **Fixed: watched time could go unrecorded when the page was busy.** The player treated any jump of more than 2 seconds between progress updates as the learner skipping ahead. But when the page is busy, the video keeps playing while those updates are held up. This happens, for example, when an LMS takes a few seconds to save progress (the player saves every 5 seconds, and many LMSs freeze the page while saving), or when the computer is under load. The seconds played during the hold-up weren't recorded, so the timeline didn't fill even though the learner was watching. In testing, an LMS whose saves took 2.5 seconds left half of a fully watched video unrecorded. The player now compares each jump with the real time that has passed, so this playback counts. Skipping ahead still doesn't count, including skipping while paused.
- **Seek-bar dragging can't get stuck.** Progress isn't recorded while the seek bar is being dragged. The drag now always ends when the mouse button is released, even outside the course frame or window, and when the window loses focus, so a missed release can't stop progress recording. Right-clicking the seek bar no longer starts a drag.
- **Pausing records up to the exact moment of the pause,** and if the browser reloads the video, what has already been watched is kept.

- **New option: start playing automatically.** In the builder, **Start playing automatically** (off by default) makes the video play with sound as soon as the module opens. A returning learner resumes from their saved position, and a "Resumed from…" message shows for a few seconds. It's saved as `<autoplay>` in `config.xml`; a `config.xml` without it doesn't autoplay.
  - Browsers only allow sound to start by itself in some situations. Chrome and Edge usually allow it when the learner has just clicked on the same website, for example **Launch** in an LMS that serves the course from its own address. Safari and Firefox block it by default, and some LMSs block it for courses served from a different address.
  - When the browser blocks it, the player stays paused with its play button, exactly as without the option. It never falls back to playing muted, so learners can't watch without realising there's sound.
  - Audio that starts by itself can talk over screen readers, which is one reason the option is off by default. The learner can always pause or mute (Space, M, or the buttons).
- **"Needed" becomes "Autocompletes at" when learners can mark themselves complete.** With **Allow learner to mark themselves complete** on, the learner doesn't have to reach the threshold, so the stat under the video now reads "Autocompletes at" instead of "Needed". The percentage is unchanged. The label follows `<allow-self-complete>` in `config.xml`, so changing that setting after packaging changes the label too.
- **The player fits phones and narrow windows.** Below about 680px wide, the controls didn't fit on one line, so the CC, speed, Theme and Fullscreen buttons stuck out past the right edge and the page scrolled sideways. Just above that, the Theme and Fullscreen buttons squashed their text onto two lines. Now:
  - In windows up to 680px wide, the controls use two lines: play, rewind, time and volume on the first; CC, speed, Theme and Fullscreen on the second.
  - Button labels no longer wrap inside the buttons.
  - On small phones (up to 400px), the controls and the Watched / Needed / Status boxes are a little tighter, so everything fits down to 320px wide without sideways scrolling.

## 2026-11-02

### Video player

Packages built before this change keep the old player. To update one, import it into the builder (**Start from an existing package**) and build it again.

- **F is a keyboard shortcut for the Fullscreen button.** It does exactly what clicking the button does: the first press goes fullscreen, the second shows only the video (on computers with a mouse), and the third exits. Ctrl+F still opens the browser's Find, and typing "f" in a text box doesn't trigger it. The button's tooltip mentions the shortcut.
- **More keyboard shortcuts:**
  - **↑ / ↓** turn the volume up or down in steps of 10%, and move the volume slider to match. Turning it up unmutes. (While the seek bar has keyboard focus, ↑ / ↓ still seek, as before.)
  - **M** mutes or unmutes, like the speaker button.
  - **C** turns captions on or off, like the CC button. It does nothing in packages without captions.
  - **?** opens a list of all the shortcuts. Esc or **Close** closes it. The list leaves out C when the package has no captions.
  - Like F, the letter shortcuts don't interfere with browser shortcuts such as Ctrl+C, don't trigger while typing in a box or while a dialog is open, and only act once when a key is held down. The mute and CC buttons' tooltips mention their shortcuts.

## 2026-10-31

### Video player and builder

Packages built before this change keep the old player. To update one, import it into the builder (**Start from an existing package**) and build it again.

- **The "Mark as complete" button can wait until part of the video is watched.** When **Allow learner to mark themselves complete** is ticked, a new slider sets when the button appears: from the start (the default, as before) or after a chosen percentage has been watched. Skipped parts don't count, the same as for the pass threshold. The value must be below the pass threshold. It's saved as `<self-complete-after>` in `config.xml` (0 = from the start); a `config.xml` without it shows the button from the start.
- **The "Mark as complete" button is now above the Watched / Needed / Status bar**, instead of below it.
- **The video no longer moves while the learner watches.** The player used to be centred vertically in the window, so whenever something appeared or disappeared below the video (the resume message, the "Mark as complete" button, the completion or "not finished" banners, the resource links), the video shifted up or down. The player is now aligned to the top of the window, and the space for the scrollbar is always reserved, so the video also doesn't narrow when the page becomes long enough to scroll. In fullscreen there's no scrollbar, so no space is reserved there. (An earlier build reserved it in fullscreen too, which showed as a strip down the right edge of the screen.)
- **No border around the video in fullscreen.** Fullscreen with controls now drops the thin border around the video, as video-only fullscreen already did.

## 2026-10-21

### Video player

Packages built before this change keep the old player. To update one, import it into the builder (**Start from an existing package**) and build it again.

- **Fullscreen has a "video only" step on desktop computers.** The Fullscreen button now cycles through three states:
  1. **First click:** fullscreen with the title, controls, and progress showing (as before).
  2. **Second click:** fullscreen with only the video. Captions still show, and Space and the arrow keys still work.
  3. **To leave video-only:** move the mouse and an **Exit fullscreen** button fades in at the top right. It and the mouse pointer hide again after 2.5 seconds without movement. Esc also exits.
- When the video finishes in video-only mode, the controls and status come back, so the learner can see whether they're complete.
- On touch screens there's no mouse to bring the exit button back, so Fullscreen stays a simple on/off toggle there.
- **"100%" now means complete.** The watched percentage is rounded down instead of to the nearest whole number. Before, a learner who had watched 99.5% or more saw "100%" but wasn't reported as complete. On a 10-minute video, up to 3 seconds could be unwatched. The same applied at lower thresholds, for example 89.6% showing as "90%". This applies to the stats, the resume message and the end-of-video message.
- **Videos that stop slightly short can be completed.** Some video files report a length up to a second or so longer than they actually play, so the last moments could never be marked as watched and the learner was stuck just under 100%. When the video plays through to its end, up to the last 2 seconds of its stated length now count as watched. Skipping straight to the end still doesn't count the parts that weren't watched.

### SCORM Test LMS

The SCORM Test LMS now has its own repository: [github.com/willswords/scorm-test-lms](https://github.com/willswords/scorm-test-lms). Its README and the Storyline navigation guide are there too, and later changes to it are recorded in its own [change log](https://github.com/willswords/scorm-test-lms/blob/main/CHANGELOG.md).

If the test LMS was running when you updated its files, restart it (Ctrl+C, then run it again). **Close package** and the temp-file cleanup need the updated server; the other changes only need a page reload.

- **SCORM 2004 support** (2nd, 3rd and 4th editions), alongside SCORM 1.2. The version is detected from the manifest, and only the matching LMS connection is offered. See its [README](https://github.com/willswords/scorm-test-lms#readme) for what it checks.
  - **Data model:** the full 2004 data model, with the 2004 error codes.
  - **Manifest settings:** the completion threshold and passing score from the manifest are applied.
  - **Attempts:** the 2004 attempt rules apply. Leaving without "suspend" starts a fresh attempt next time, and the previous result is shown. **Strict resume** is greyed out for 2004 packages, because the standard already behaves that way.
  - **Navigation:** navigation requests between items are followed.
- **xAPI (Tin Can) support, with a built-in LRS.** Packages with a `tincan.xml` now load, and are launched with the standard parameters (LRS address, login, learner, registration and activity ID).
  - **The LRS:** stores statements, saved state and profiles, and keeps them between restarts. It rejects what a real LRS would and flags it, for example a missing version header or login, a non-IRI verb, a score out of range, or a reused statement ID.
  - **What you see:** the log becomes **LRS requests**, with statements described in plain words, and the learner record shows completion, pass/fail, score, duration and saved state, worked out from the statements.
  - **Reset learner:** starts a new registration and clears saved state.
  - **cmi5:** packages are recognised and turned away with a "not supported yet" message.
- **Storyline testing: unlock navigation, the seekbar and Next/Prev.** For Articulate Storyline packages, the Package panel has a **Storyline testing** section with three checkboxes. Each relaunches the course so the player re-reads its settings.
  - **Free navigation (menu):** switches the menu `flow` between `"restricted"` and `"free"` in both `story_content/frame.xml` and `html5/data/js/frame.js` (the file the player reads).
  - **Unlock seekbar:** serves `frame.js` with the seekbar's `readonly` / `readonlyOnce` set to `false`, so the learner can drag it.
  - **Unlock Next/Prev buttons:** stops the slide triggers that disable Next, Prev and swiping from taking effect. Your packages have 44 to 176 such triggers each.
  - **Your package isn't changed.** Values are swapped only as the files are served. Unticking a box returns to the package's own behaviour, and each newly loaded package starts with its own settings.
  - **Tested** against all four Storyline packages in Downloads: every file still loads as valid Storyline data, and nothing besides the lock settings changes. In the running Case Study 1 course, Next and Prev went from disabled to enabled, and the seekbar from read-only to draggable.
  - **Limits:** a slide whose Next has no destination still won't move on, and buttons a slide hides stay hidden.
- **New guide: how navigation locking works in Storyline.** [`STORYLINE-NAVIGATION.md`](https://github.com/willswords/scorm-test-lms/blob/main/STORYLINE-NAVIGATION.md) explains where Storyline stores the menu, seekbar and Prev/Next locks, how the triggers work, how the test LMS unlocks each one and what it can't unlock. It also includes a survey of the four Storyline packages in Downloads.
- **No false alarm on quick relaunches.** Relaunching a slow-loading course (such as Storyline) before it had connected used to raise "The course never called LMSInitialize" (or the xAPI "never contacted the LRS"). These issues are now only raised if the course had at least 8 seconds. Shorter sessions get a note in the log instead.
- **Collapsible right-panel sections.** Package, Learner record, Issues and the call log each collapse to just their heading with a click, or with Tab and Enter.
  - **Log open:** collapsing other sections gives their room to the call log. For example, the log grew from about 190 to 520 pixels with Package and Learner record collapsed.
  - **Log collapsed:** the open sections grow to show their full contents.
  - **Issues count:** stays visible when Issues is collapsed.
  - **Remembered:** which sections are collapsed is saved in your browser.
- **SCORM version shown in the right panel.** A new **Package** section at the top shows a version badge, plus the manifest's declared version, the LMS connection used, and the number of course items.
- **Close package.** A new button unloads the package, deletes its unpacked files, and returns to the start screen, ready for you to drop in another package. The course's exit code runs first, and learner records are kept, so reopening the package later remembers the learner.
- **Temp files cleaned up.** Unpacked packages left behind when the test LMS was closed without Ctrl+C (for example by closing the terminal window) are now removed the next time it starts.

## 2026-10-19

### Builder

- **Import a package to edit it.** A new **Start from an existing package** section, at the bottom below **Build package**, loads a `.zip` previously made with this tool.
  - **What it loads:**
    - the video and captions
    - title, description, and threshold
    - Mark as complete, captions on by default, and acknowledgement settings
    - theme and links
  - **Then:** change anything and build again. It works with packages from any earlier version of the builder, including zips you've re-zipped yourself.
  - **Memory:** the video is read directly from the zip, not loaded into memory. A 215 MB package imports in about a tenth of a second.
  - **Course ID:** **Keep the original course ID** (on by default) gives the new package the old one's course ID, so your LMS treats it as the same course. This still applies if you change the title. Untick it to make a new course.
  - **Packages without a video:** settings and captions are imported, and you're asked to choose the video. The captions are added once you do.
  - **Other tools' packages:** SCORM packages from other tools, such as Articulate Rise, are rejected with an explanation.
  - **Missing options:** if a setting isn't available, the builder falls back and tells you. For example, the B&M theme isn't in the non-branded builder.

## 2026-10-15

### Builder

- **Pass threshold is remembered.** The builder restores the pass threshold you last set, instead of resetting to 100% each time. It's saved in your browser, so each browser remembers its own setting; the branded and non-branded builders share it.
- **Manifest `version` attribute removed.** `imsmanifest.xml` no longer has `version="1.2"` on `<manifest>`, which wrongly suggested the SCORM version was the course's own version. The attribute is optional, so it was dropped rather than set to "1.0". The SCORM version is still declared by `<schemaversion>1.2</schemaversion>`.

## 2026-10-14

Packages built before these changes keep the old player, so rebuild them to pick these up.

### Video player: what learners see

**Seek bar**
- Hovering over the seek bar shows a preview of the frame at that point, not only while dragging. The video keeps playing undisturbed.
- The total length shows as soon as the video loads, instead of "0:00 / 0:00" until play is pressed.

**Fullscreen**
- The "Learning Management System connected" status line and the "Completion recorded" banner are hidden in fullscreen.
- Fixed: after leaving fullscreen, an empty External Resources panel appeared on modules that have no links.

**Mark as complete**
- When enabled, the button shows as soon as the module opens. It stays hidden for learners already recorded as complete.
- Uses the player's own dialog instead of the browser's pop-up. The old pop-up could be blocked inside LMS frames and didn't appear in fullscreen.

**Keyboard and screen-reader access**
- The seek bar can be reached with Tab and works like a slider:
  - Left/Right: 5 seconds
  - Page Up/Down: 30 seconds
  - Home/End: start and end
- Left/Right arrows skip 5 seconds from anywhere on the page.
- Icon-only buttons (play/pause, mute, captions, volume, speed) have screen-reader labels, and these update as their state changes.
- Dialogs move keyboard focus to their buttons, and Escape closes them.
- A visible outline shows which control has keyboard focus.

### Video player: LMS reporting and progress

- **Saved progress no longer wiped on relaunch.** The player now waits for the LMS connection before restoring progress. Before, if the video loaded first, the player could start from zero and overwrite the learner's saved progress in the LMS.
- **Completed learners stay complete.** A learner already passed in the LMS is never sent back to "incomplete" and isn't asked to acknowledge again.
- **Resume support.** Learners who leave before finishing are flagged to resume next time (`cmi.core.exit = "suspend"`). Without this, some LMSs start a new attempt and drop saved progress.
- **Time spent is reported.** Each session sends `cmi.core.session_time`, so LMS reports no longer show 0 time.
- **No calls after exit.** Nothing is sent to the LMS after the session ends.
- **Less LMS traffic.** The connection check runs every 30 seconds while the video isn't playing, instead of every 2. During playback nothing changes.
- **Restore fixes:**
  - Watched sections are restored even if the learner left at the very start.
  - Completion on restore uses the same rule as during playback, so 89.6% no longer rounds up to 90%.
  - If restored progress already meets the threshold, completion is reported to the LMS.
- **Safer text.** Link titles or acknowledgement text containing `</script>` no longer break the player.

### Builder

- **Large videos.** A new built-in zip writer packages videos without loading them into memory. Packaging a 215 MB video used about 1 MB of extra memory.
- **Works offline.** The builder no longer downloads the JSZip library.
- **4 GB limit.** Packages over 4 GB now stop with a clear message.
- **Unique course IDs.** Each course gets its own manifest ID, based on its title. Before, every package shared the same ID, so an LMS could treat a new course as a new version of an old one. Rebuilding the same course keeps its ID.
- **Manifest.** `config.xml` is now listed in the manifest.
- **`config.xml` edits now work as documented:**
  - A blank description hides it.
  - Removing all links removes them.
  - The `<video>` setting, which never worked, was removed.
- **"Save this page to your desktop"** now saves a clean, correctly formatted copy of the builder, not the page in its current state.
- **Non-branded builder.** It's now generated automatically from the branded one, so the two can't drift apart.

### New: SCORM Test LMS (now at [github.com/willswords/scorm-test-lms](https://github.com/willswords/scorm-test-lms))

- A local test LMS for checking SCORM 1.2 packages before uploading them, including packages from other tools. Run `node scorm-test-lms.js`, then drop a `.zip` onto the page or pass a zip or folder on the command line. See its [README](https://github.com/willswords/scorm-test-lms#readme).
- Shows:
  - the course
  - the learner record
  - a list of issues
  - a log of every LMS call, which you can copy
- Checks the course's LMS calls like a real LMS: it rejects invalid values, read-only and write-only fields, and calls outside an open session, with the standard SCORM error codes.
- Applies the pass-mark rule: a score below the package's pass mark is recorded as failed.
- Flags common problems:
  - a course that never finds the LMS
  - no LMSFinish
  - changes never committed
  - no session time
  - leaving incomplete without asking to resume
- Controls:
  - relaunch and end session
  - set the learner's status
  - reset the learner
  - pick between course items in multi-item packages
  - "Strict resume", which copies LMSs that discard progress when a course doesn't ask to resume
