# Gujarat Safar — full review & improvement plan

Reviewed 12 Dec 2026 on a real phone (CPH2521, Android 16) with the live
Firestore content (11 culture items, 2 artisans, 1 product, 1 region), plus a
code and data audit. Status: ☐ to do · ◐ in progress · ☑ done.

---

## Phase A — Fix what users hit today (bugs)

| # | Problem found | Fix | Status |
|---|---|---|---|
| A1 | Tag, material, availability and "other regions" chips are almost invisible (pale text on pale pink) on culture, product and region pages | Fix chip theme contrast app-wide | ☑ |
| A2 | Every place page has a video that spins forever: `videoUrl` holds a web page, not a video | Player rejects non-video links and times out with a clear "video unavailable" state; section hidden when the link is not a video | ☑ |
| A3 | Product card on Home has no photo: `thumbUrl` is a web page | Image fields that aren't images are ignored; fall back to the first gallery image | ☑ |
| A4 | Home never shows any of the 10 published places; "ગુજરાત શોધો" appears twice in a row | Load places onto Home (featured first, else latest); rename the hero/section | ☑ |
| A5 | Journey labels the White Rann "સંસ્કૃતિ" (culture); an empty region counts as "explored" | Places labelled "સ્થળ"; only regions with content count | ☑ |
| A6 | Sources are raw, untappable URLs | Tappable source links showing the site name | ☑ |
| A7 | Going back from any page stutters: on a 120 Hz phone 60–95% of Back frames missed their deadline (12–17 ms vs 8.3 ms). Cause: ~700 Bandhani corner dots redrawn every frame | Dots drawn once into a cached image; content pages slide instead of cross-fade. Back frames now ~6 ms, 0–1 slow | ☑ |

## Phase B — Content quality & backend integrity

| # | Problem found | Fix | Status |
|---|---|---|---|
| B1 | Admin tools accept any https link in image/video fields | Validator: image/video fields must be image/video files; web pages rejected; third-party hosts need a rights note | ☑ |
| B2 | Photos hotlinked from shops, Pinterest, news and magazine sites; product photo has a "@smitaBera" watermark | **Team task:** upload photos you have rights to via `media-upload` / `media-promote --rights`, replace links (list in section "Data fixes") | ☐ team |
| B3 | Links go one way: product → artisan exists, artisan → products doesn't; region page shows only places, not Kutch embroidery or Kutch artisans | Artisan page lists their products; region page gets crafts, artisans and products sections | ☐ |

## Phase C — Better experience & design

| # | Improvement | Status |
|---|---|---|
| C1 | Place pages use place wording ("About the place", "Watch the video", no "How it is made") and a **Plan your visit** card with *Open in Maps* | ☐ |
| C2 | Region page: immersive full-width header, readable overline, richer sections (B3) | ☐ |
| C3 | Home: a single-item section shows one full-width card instead of half-empty row; cards lose the blank space at the bottom | ☐ |
| C4 | Search results show a photo and the type (craft / artisan / product / place) | ☐ |
| C5 | Explore: categories without content marked "coming soon" so users don't hit 8 empty pages | ☐ |
| C6 | Video shows its poster image instead of a blank brown box | ☐ |
| C7 | About page: mission, how content is verified, sources & credits | ☐ |

## Phase D — Accounts & backend features

| # | Feature | Needs | Status |
|---|---|---|---|
| D1 | Back up saved items, journey and visited places to the signed-in account (Firestore `users/{uid}`), restore on a new phone | — | ☐ |
| D2 | Contact / Buy: "Ask about this product" and Profile → Contact | Team contact email / WhatsApp | ☐ |
| D3 | Notifications for new content (FCM) | Enable Cloud Messaging in Firebase console | ☐ |
| D4 | Real Gujarat map on Journey | Licensed, accurate outline data | ☐ |

## Phase E — Release

| # | Step | Needs | Status |
|---|---|---|---|
| E1 | Play Store: upload key, app bundle, hosted privacy policy, store listing (gu/en) | Upload key, Play Console account | ☐ |
| E2 | iOS release | Mac + Apple developer account | ☐ |

---

## Data fixes for the content team

Published documents whose media fields point to web pages (the app now
ignores them, but they should be corrected in the admin panel):

- `culture/place-001` … `place-010` — `videoUrl` is a tourism web page. Remove it,
  or upload a real MP4 you have rights to.
- `products/product-001` — `thumbUrl` is a handicrafts.nic.in web page; product
  photo (Pinterest) carries a "@smitaBera" watermark — needs a photo you have rights to.
- `culture/place-004` — no image.
- Images hotlinked from itokri.com, cdn.sanity.io, i.pinimg.com, static.dezeen.com,
  cdn.gujaratsamachar.com, gujarattourism.com, cdn.s3waas.gov.in, rannutsavgujarat.in,
  commons.wikimedia.org — move to Firebase Storage with a rights note
  (Wikimedia Commons files are fine if the licence and author are credited).
