# Media library

Songs and photos for the app, at `https://gujarat-safar-media.web.app`. It is a second Firebase Hosting
site in the same project, so it needs no paid plan and no card.

## Add songs or photos

1. Put the files in `media/inbox` (made on the first run). Songs: .mp3, .m4a or .ogg, up to 30 MB;
   128 kbps is plenty. Photos: .jpg, .png or .webp straight from the camera, up to 40 MB. Each photo is
   turned the right way up, shrunk to at most 1600 pixels on its longest side (about 150-300 KB) and
   saved as JPEG; only a PNG with see-through parts stays PNG. The original stays in `media/originals`.
2. Double-click `tools/media/Add songs.cmd`.
3. In the admin panel, open the song and press **Choose a recording**, or the item and press **Choose a photo**.

Only add recordings we have permission to use: **files here are public as soon as they are added**, even
before the song is published. The place a photo or recording was made is removed from the file first.

Other commands, from the project folder: `node tools/media/src/cli.js list | check | publish | remove <link>`.

## Why it is safe to rely on

- **Links never change.** A file's name contains a fingerprint of its content, so a link can't end up
  playing something else. A corrected recording gets a new link.
- **Nothing gets lost by publishing.** The tool first reads the live list. Files missing on this computer
  are fetched back from the live site; if that can't be done, it stops and changes nothing.
- **Deploying the admin panel can't touch the songs.** This site has its own config, `firebase.media.json`.
  Always publish with the tool, not with `firebase deploy`.
- **Every publish is checked**: each new file is read back and compared, including skipping ahead.
- **Copies:** `media/` is on this computer and in OneDrive. It is not in the public GitHub repository.

## Limits of the free plan (checked 17 December 2026)

- 10 GB of files: about 2,500 songs of 4 MB.
- About 10 GB of listening a month (Firebase's price page says 360 MB a day): roughly 2,500 plays of
  4 MB songs. The app keeps songs that were played twice, and downloads, so repeats don't count.
- **If the month's limit is passed, Firebase switches off all the project's sites until the next month,
  the admin panel and privacy page too.** The app itself and its content keep working; songs not saved
  on the phone don't play. Watch Firebase console -> Hosting -> Usage.

## If the app outgrows this

The songs can move without changing a single song or updating the app: copy the files to the new place and
add a redirect from `/audio/**` in `firebase.media.json`. Old links keep working.
