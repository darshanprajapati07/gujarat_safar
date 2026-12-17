# Music: plan

Status: **built in the app and admin panel (17 December 2026); no songs yet.**
Built: phases 1 and 2 (sections 2 to 5 below) and most of phase 3: region radio, songs by decade and instrument, festival playlists, songs for the time of day, more like this, downloads where allowed.
Not built: music passport stamps, the "Did you know" card, "most liked" sorting (would need counting likes on a server).
Checked on a phone (17 December 2026) with sample tunes: playing, skipping ahead, background, screen off, media buttons, downloads, a broken link.
Recordings are kept in the media library: [tools/media](../tools/media/README.md).
Rule that applies throughout (from the spec): **never invent facts.** Anything unknown stays empty.

## 1. Decision still open: where do the songs come from?

Songs belong to someone. Film songs and most albums are copyrighted and must not be added.
Usable sources:

1. Recordings the team makes, or gets written permission for (local garba groups, folk artists, bhajan mandalis). Safest.
2. Traditional songs recorded by the team. An old song is free, but a particular recording is owned by whoever made it.
3. Open-licence recordings (e.g. Creative Commons). Check the licence of each one.
4. Links that open YouTube or Spotify. No copyright issue, but it plays outside the app.

Recommendation: 1 to 3, with a **rights note on every track** (same rule as photos); 4 as a fallback.
The team should collect a first batch of 10 to 15 rights-cleared tracks. Until then the page says songs are coming.

## 2. Details saved for each song

| Group | Details |
|---|---|
| The song | Title, singer(s), lyricist, composer, album or collection |
| When | Release year (or date), recording year, traditional (yes/no) |
| Where it belongs | Region (one of the six), village or town, language or dialect |
| Kind of music | Type (garba, raas, bhajan, prabhatiya, halarda, lagna geet, dayro, lokgeet...), mood, occasion |
| Sound | Instruments, length, live or studio |
| Meaning | Short story or meaning (Gujarati and English), lyrics only if rights allow |
| Links | Culture page, festival, craft, instrument, artisan |
| Trust | Source, rights note, who verified it, whether it may be downloaded |

The team confirms the final list of types, occasions and shelf names.

## 3. Singers get their own pages

- Photo, short bio, home region, kinds of music, all their songs.
- Singer names on songs are tappable. A "Singers & groups" row on the Music home.
- Groups (mandali, dayro troupe, garba group) work the same way.
- Verified by the team like artisan pages.

## 4. Finding songs

- Search by song, singer, lyricist, instrument or village; tolerates one typo.
- Combinable filters: singer, region, type, occasion, instrument, release year or decade.
- Sort: newest, oldest, A to Z, most liked. Only filters that have songs are shown.

## 5. Features

**Phase 1: player**
- Music home with "Today's pick" and shelves.
- Full player: play/pause, next/previous, seek, shuffle, speed, lyrics view (rights permitting).
- Mini player above the tabs (like audio stories).
- Plays with the screen off, with lock-screen and notification controls (the biggest technical piece, built first).

**Phase 2: personal**
- Liked songs, playlists, queue, recently played, continue listening; all backed up to the account.
- Search across songs, singers and instruments.

**Phase 3: Gujarati extras**
- "Music through the decades" timeline.
- More by this singer; more like this (same region and type).
- Region radio (only Kutch songs, etc.).
- Instrument spotlight.
- Festival playlists that appear on time (Navratri songs when it is near).
- Song facts card; "Did you know" card with one short sourced fact, written by the team.
- Passport stamps for each region and kind of music; counts toward the traveller level.
- Offline downloads, only for tracks whose rights note allows it.

## 6. Design: Gujarati touches

- **Now Playing:** picture inside a slowly turning mirror-work (abhla) frame; a toran over the top.
- **Progress bar:** a garba ring of dots that light up as the song moves; speed follows the speed setting.
- **Loading:** garba loader. **Refresh:** Uttarayan kite. **Like:** mirror glint.
- **Each shelf wears a craft border:**

  | Shelf | Border / colour |
  |---|---|
  | Garba & Raas | Bandhani dots, bright festival colours |
  | Bhajan & Prabhatiya | Sankheda lacquer lines, calm gold and maroon |
  | Lagna Geet | Patola, marigold touches |
  | Halarda (lullabies) | Soft Ajrakh indigo |
  | Dayro & Lokgeet | Lippan mud and mirror, terracotta |
  | Instruments | Kairi buds |

- Songs take their region's colour (same as the Journey map).
- Gujarati first (Baloo Bhai 2 headings, English as the second line). Light and night player themes.
- Instrument drawings in the app's hand-drawn style (team confirms which ones).
- Time-of-day greetings (શુભ પ્રભાત, શુભ સંધ્યા); festival mode recolours the Music home.
- **Care with sacred things:** bhajans and devotional songs get calm styling, no decorative images of deities, no party animations. No real deity images or ritual art unless the team supplies them with permission. Nothing implies an artist endorses a song unless they agreed.

## 7. What gets built behind it

- `tracks` and `singers` collections, linked to each other.
- Admin panel: a Music section with Singers and Tracks tabs, with the same draft, review and publish steps as other content. Checks such as: release year not in the future; no publishing without a source and rights note.
- Security rules: everyone reads published tracks and singers; only verifiers publish.
- A background audio player with lock-screen controls.
- Storage: Firebase Storage needs the paid plan, so recordings live on a second Firebase Hosting site (free limits in [tools/media](../tools/media/README.md)).
- Filtering uses fields stored on each track so it stays fast.

## 8. Suggested order

| Step | What | Result |
|---|---|---|
| 1 | Background player and mini player | Plays with the screen off |
| 2 | Tracks and singers in the database, admin Music section, rules | The team can add songs |
| 3 | Music home, shelves, full player, singer pages, search and filters | The Spotify-style look |
| 4 | Likes, playlists, queue | Personal library |
| 5 | Culture links, festival playlists, region radio, offline | The Gujarati extras |

Steps 1 to 3 give a working music app; 4 and 5 can follow once there are 20 to 30 tracks.
Like crafts, the page looks empty until songs are published.
