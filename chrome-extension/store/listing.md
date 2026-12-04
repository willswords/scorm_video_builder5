# Chrome Web Store listing

What to enter in the Chrome Web Store developer dashboard for the SCORM Video Builder extension. The images are in this folder.

## Store listing tab

**Name** (from manifest.json): SCORM Video Builder

**Summary** (from manifest.json, 132 characters at most):

> Turn an MP4 video into a SCORM 1.2 package for your LMS, with captions, completion tracking and themes. Runs in your browser.

**Category:** Education

**Language:** English

**Description** (paste as plain text):

```
Turn any MP4 video into a SCORM 1.2 course you can upload to your learning management system (LMS), in a few clicks and without leaving your browser.

Click the toolbar button to open the builder. Add your video, give the course a title, choose how learners complete it, and click Generate SCORM Package. You get a .zip ready to upload to Cornerstone, Absorb, SABA or any other LMS that supports SCORM 1.2.

NOTHING IS UPLOADED
The builder runs entirely in your browser. Your video, captions and settings stay on your computer: there's no account, no server and no upload until you put the package in your own LMS.

COMPLETION THAT MEANS SOMETHING
• Choose how much of the video learners must watch to complete the course (for example, 90%). Only the parts they actually watch count: skipping ahead doesn't.
• Optionally stop learners skipping past the furthest point they've watched, for courses that must be watched from start to finish.
• Optionally let learners mark themselves complete, straight away or after watching part of the video.
• Optionally ask learners to confirm an acknowledgement ("I confirm that I have watched this video…") before the course closes.

A PLAYER LEARNERS FIND EASY
• Progress is saved to the LMS, so learners carry on where they left off.
• The seek bar shows which parts have been watched, with a preview image as you move along it.
• Captions, playback speed, fullscreen and keyboard shortcuts.
• Works on phones and tablets, and with screen readers.
• Three themes, including a high-contrast theme that meets WCAG AA. Learners can switch themes themselves.
• Links to related documents (a policy, a handbook) below the video.

MP4 OR HLS STREAMS
Start from an MP4, or from an HLS stream exported by your video tools: a .zip with the .m3u8 playlist and its segments, in one quality or several. The builder checks that every file the stream needs is there, and the player streams it in every major browser.

CAPTIONS
Add a .vtt or .srt caption file (SRT is converted for you), check the cues and fix their wording or timing right in the builder, and choose whether captions are on when the course opens.

UPDATE A COURSE LATER
Drop a package you made earlier back into the builder to load its video, captions and settings. Change what you need and build it again. Keep the original course ID so your LMS treats it as the same course. Rebuilding also gives an older package the latest player.

Settings such as the completion threshold can also be changed after packaging, by editing config.xml inside the .zip.

PERMISSIONS
None. The extension only opens its own page.
```

## Graphic assets

| Field | File |
|---|---|
| Store icon (128×128) | `store-icon-128.png`: the artwork is 96×96 with 16 px of transparent space around it, as the store asks |
| Screenshots (1280×800) | `screenshot-1-build.png`, `screenshot-2-player.png`, `screenshot-3-options.png`, in that order |
| Small promo tile (440×280) | `promo-tile-440x280.png` |

The screenshots are real captures of the extension and of a package it built, framed with a headline. The demo course ("Welcome to the Team") was made for them.

## Privacy tab

**Single purpose:**

> Builds SCORM 1.2 e-learning packages from a video file the user chooses, entirely in the browser.

**Permission justification:** The extension requests no permissions.

**Remote code:** No, I am not using remote code. All scripts are in the package.

**Data usage:** The extension doesn't collect any of the listed user data, so tick none of the boxes. Then tick the three certifications: you don't sell or transfer user data to third parties, you don't use or transfer it for purposes unrelated to the single purpose, and you don't use or transfer it to determine creditworthiness or for lending.

**Privacy policy URL:** The store asks for one only when an extension handles user data, so it can be left empty. If you'd like one anyway, a short page can say: "SCORM Video Builder doesn't collect, store or send any personal data. The videos, captions and settings you use stay on your computer. The builder page loads its fonts from Google Fonts."

## Distribution tab

Visibility (Public, Unlisted, or Private to your organization's Google Workspace domain) and regions are your choice. Unlisted is a good start: only people with the link can install it.
