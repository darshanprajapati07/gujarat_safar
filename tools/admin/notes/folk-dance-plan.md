# Folk Dance, part 2: every dance, with history and video

Status on 17 Dec 2026: research finished, nothing built yet. The app still has
the 12 drafts in `drafts/folk-dances.json` and no YouTube player.

## How videos should work

- The app's player only plays video files. Dance videos stay on YouTube and
  play in YouTube's own player inside the app (free, and the owner keeps the
  credit). Never copy or re-upload them.
- Add `webview_flutter`. Load our own page with the YouTube IFrame API, with
  `https://com.gujaratsafar.gujarat_safar` as its base address (YouTube refuses
  players that don't say which app they are in).
- Load the player only after a tap. Show the channel's name and an "Open in
  YouTube" button. Slow speeds are allowed; don't mirror or cover the player.
- New field `videos` on culture items: a list of link, channel name and title.
  It needs the Dart model and mapper, `schema.js`, `validate.js`, the admin form
  and tests. Mention YouTube in the app's privacy text and `privacy.html`.
- Dance page: a "watch" shelf, dances grouped by kind, video near the top of
  each dance. New things in the hands: pots, scarves, props.

## Videos found

YouTube reported all of these as playable in other apps. Nobody has watched
them through yet: check that each one shows the right dance.

| Dance | YouTube id | Channel |
|---|---|---|
| Garba | 4xrxfFkefKw, TJ6t7qDYIRw | UNESCO; Sangeet Natak Akademi |
| Dandiya Raas | wRFt2nZqoqw | West Zone Cultural Centre |
| Maniyaro / Mer Raas | 4RqrFkALKx0, 596wixx6Aag, Plgow3PKmEQ | West Zone; Sahapedia; CYSCA |
| Kanabi Raas | Fk8dZprHc2E | Sahapedia |
| Talwar Raas | DU57lmcj4Xo, dzEc00zubD0 | Sahapedia; West Zone |
| Padhar Raas | GO4QCERBCfM, Xs95bw7uFaI | Sahapedia |
| Hudo | xmPM7aJZZHo (19 s, upright) | CYSCA |
| Gop / Mishra Raas | r4LSzcRNnpQ, FfoWf1ZCx1Q | Sahapedia; West Zone |
| Tippani | IKV9R3B3Xs4 (49 s, upright) | CYSCA |
| Siddi Dhamal | e1frbY6AUqY, mECtAiQL5-Y | West Zone; Ministry of Tribal Affairs |
| Dangi | zNYQkD3Vn4o, TIEqAQGcPuo | West Zone; SCSTRTI Odisha |
| Bhavai | DrcdfnxUk38 | CYSCA |
| Goph gunthan | 941CdOSv1CE | CYSCA |
| Kutchi Raas | _IMRdFa4ycQ | CYSCA |
| Gheriya | IAl95X3rQqs | CYSCA |
| Rathwa ni Gher | JGw9wb7_rnA, PqhQlK87pa8 | Sangeet Natak Akademi; CYSCA |
| Adivasi talwar (Dahod) | IcIurmPDzY0 | CYSCA |
| Pavari / Bhaya | W646ArX9KpI, 1o-B3L9mZKM | CYSCA; Dang Darshan |
| Tur | plmaBm7LdI4 | CYSCA |
| Gamit dhol | 5CkCOFGpwD8 | CYSCA |
| Vasava | jnxxQVVAi3Y | CYSCA |
| Adivasi Holi | wuHA2eyP8XU | CYSCA |
| Mevado (Patan) | 6LVBVqN2mRQ (upright) | CYSCA |
| Bhavada | vmeGNus7QQE | UT of Dadra & Nagar Haveli |
| Mewasi | u_6TMvBN0j0 | West Zone |
| Beda Raas | lSYDpmXN4Nk | West Zone |
| Turi Barot | bzvfkpRBgyY | West Zone |
| Garbi (Porbandar) | 95MDHYuBiZw | News18 Gujarati |
| Randal no ghodo | oTJqGuHeKSQ | Harish Shishangiya |
| Dholo Rano | 4NnEs452Zak | Dharmeshanand |
| Thakarya | z5no8iKOgV4 | Shailesh.Gramshilpi |
| Mandva | cxgfNNNN9Mw | Parth Parmar |
| Kachchhi ghodi | fIxBgdI9mns | Saliya Family's |

CYSCA is the Gujarat government's Commissionerate of Youth Services and Cultural
Activities. Its video descriptions also give facts about each dance.

No good video found: Aleni-Haleni, Dera, Agva, Thaga, Ashva, Titodo, Shikar,
Kakda, Jag, Ramli.

## Dances to write

With a source: garbi, hinch, Randal no ghodo, jag, titodo, rasda, chabkhi,
doka raas, goph gunthan, gheriya, Tadvi gheriya, Aleni-Haleni, adivasi talwar,
shikar, agva, kakda, Gamit, Panchmahal, mandva, tur, dera, bhaya / pavari,
thakarya, ramli, bhavada, Rathwa ni gher, Vasava, thaga, Dholo Rano, ashva,
rumal, kachchhi ghodi, mevado. Also add history to the 12 existing drafts.

Still need a written source: Mewasi, Beda Raas, Turi Barot, Kutchi Raas (little
detail), Merayo, Matukdi, Timli. Leave them out until there is one.

Main sources (write in our own words, never copy):

- https://gujarativishwakosh.org/ગુજરાત-6/ (folk dance section)
- https://gujarativishwakosh.org/ગરબી-ગરબો/
- https://gujarativishwakosh.org/હીંચ-હમચી/
- https://paramparaproject.org/traditions_rathva-geri.html
- https://www.sahapedia.org/raas-traditions-of-gujarat

Don't use the Vishwakosh's separate Siddi article: its wording about race is
outdated.
