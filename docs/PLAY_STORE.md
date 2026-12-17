# Play Store listing and forms

Everything to copy into Google Play Console for the first release.
Steps that need your own accounts and keys are in [RELEASE_ANDROID.md](RELEASE_ANDROID.md).

## Links (live after the admin site is deployed)

| What Play asks for | URL |
|---|---|
| Privacy policy | https://gujarat-safar.web.app/legal/privacy.html |
| Delete account (Data safety → "Data deletion") | https://gujarat-safar.web.app/legal/delete-account.html |

## App details

- **App name:** ગુજરાત સફર – Gujarat Safar  (30 characters max)
- **Default language:** Gujarati (gu). Add English (en-IN) as a second listing language.
- **Category:** Travel & Local
- **Tags:** Travel guide, Culture, Arts
- **Contact email:** required by Play. *Still to decide.* Use the same address for Profile → Contact in the app.
- **Price:** Free. **Ads:** No. **In-app purchases:** No.

## Short description (80 characters max)

- gu: `ગુજરાતની કલા, કારીગરો, ઉત્સવો અને સ્થળો શોધો, તમારી સફર સાચવો`
- en: `Discover Gujarat's crafts, artisans, festivals and places. Save your journey.`

## Full description

### ગુજરાતી

ગુજરાત સફર ગુજરાતની જીવંત સંસ્કૃતિની એપ છે: ભરતકામ અને બાંધણી જેવી હસ્તકલા, તેને બનાવતા કારીગરો, ઉત્સવો અને મેળા, લોકકથાઓ અને જોવા જેવાં સ્થળો.

• પ્રદેશ પ્રમાણે શોધો: કચ્છ, સૌરાષ્ટ્ર, ઉત્તર, મધ્ય, પૂર્વ અને દક્ષિણ ગુજરાત
• કારીગરોને મળો: તેમની કલા, તેમનાં ઉત્પાદનો, અને તેમની સંમતિથી સીધો સંપર્ક. એપ કંઈ વેચતી નથી અને કોઈ કમિશન લેતી નથી
• ઉત્સવ કેલેન્ડર: સત્તાવાર સ્રોત સાથે ઉત્સવો અને મેળાની તારીખો
• સાંભળો: દરેક પાનું ગુજરાતી કે અંગ્રેજીમાં સાંભળી શકાય
• યાત્રા આયોજન: સ્થળો ઉમેરો, દિવસ પ્રમાણે ગોઠવો અને નકશામાં માર્ગ ખોલો
• મારી સફર: હાથે ભરેલો ગુજરાતનો નકશો, મુલાકાતની ડાયરી અને હસ્તકલા પાસપોર્ટ
• ઑફલાઇન: કોઈ પ્રદેશ ડાઉનલોડ કરો અને ઇન્ટરનેટ વગર વાંચો
• સૂચનો: ખૂટતું સ્થળ કે સુધારો સૂચવો; ટીમ તપાસીને ઉમેરે છે

દરેક માહિતી સ્રોત સાથે ચકાસાયેલી છે. જાહેરાતો નથી. એકાઉન્ટ વગર પણ આખી એપ ચાલે છે; સાઇન ઇન કરવાથી તમારો સંગ્રહ નવા ફોન પર પાછો આવે છે.

### English

Gujarat Safar is an app about Gujarat's living culture: crafts such as embroidery and Bandhani, the artisans who make them, festivals and fairs, folk stories and places worth visiting.

• Explore by region: Kutch, Saurashtra, North, Central, East and South Gujarat
• Meet the artisans: their craft, their products, and direct contact with their consent. The app sells nothing and takes no commission
• Festival calendar: festival and fair dates with official sources
• Listen: every page can be read aloud in Gujarati or English
• Trip planner: add places, arrange them by day and open the route in Maps
• My journey: a hand-stitched map of Gujarat, a travel diary and a craft passport
• Offline: download a region and read it without internet
• Suggestions: suggest a missing place or a correction; the team checks it before adding

Every entry is verified with a source. No ads. The whole app works without an account; signing in brings your collection back on a new phone.

## Graphics (you make these)

- App icon 512 × 512 PNG: export from the launcher icon design in the root design folder.
- Feature graphic 1024 × 500.
- Phone screenshots: 2 to 8, for example Home, a region, a craft page, the journey map, the festival calendar, the trip planner. Take them in Gujarati for the gu listing and English for en-IN.

## Data safety form

Answer as follows. It matches [the privacy policy](../tools/admin-panel/public/legal/privacy.html) and the code.

**Does your app collect or share any of the required user data types?** Yes.
**Is all user data encrypted in transit?** Yes (Firebase uses HTTPS).
**Do you provide a way for users to request that their data is deleted?** Yes: in the app (Profile → Delete account) and the web page above.

| Data type | Collected | Shared | Optional? | Why |
|---|---|---|---|---|
| Personal info → Email address | Yes | No | Optional (only if the user signs in) | Account management |
| Personal info → Name | Yes | No | Optional (required only to create an account) | Account management, app functionality |
| Personal info → Phone number | Yes | No | Optional (sign-up profile; never used to call or text) | App functionality, account management |
| Personal info → Address (only the district, state or country, and city or village; no street address) | Yes | No | Optional (sign-up profile) | App functionality, personalization |
| Personal info → Other info (age group, interests, app language, "About me") | Yes | No | Optional (sign-up profile) | App functionality, personalization |
| App activity → Other user-generated content (suggestions) | Yes | No | Optional | App functionality |
| App activity → Other actions (saved items, journey, visits, trips and music library backup: likes, recently played, followed singers, playlists) | Yes | No | Optional (signed-in users) | App functionality |
| App activity → App interactions | Yes | No | Optional (only with consent) | Analytics (linked to a random app-instance ID, not the advertising ID) |
| App info and performance → Crash logs, Diagnostics | Yes | No | Optional (only with consent) | App functionality (crash fixing) |

Not collected: precise or approximate device location (the app never reads GPS; the place in the profile is typed by the user), contacts, photos, audio, messages, payment info, health, calendar, web history. Opening a place in Maps or adding a festival to Google Calendar hands over to those apps; the app itself reads none of that.

**YouTube videos:** dance pages can play videos in YouTube's embedded player, which loads only after a tap. YouTube then handles the viewer's data under its own policy, and may show its own adverts in a video. The app itself sends YouTube nothing about the user. Before submitting, check Google's current guidance on whether an embedded player changes the answers here, or the "No ads" answer below.

**Advertising ID:** in App content → Advertising ID, answer **No**. The app shows no ads, and the build removes the AD_ID permission that Firebase Analytics would otherwise add.

## Other App content forms

- **Ads:** No ads.
- **App access:** All features work without signing in; no special access needed for review. Reviewers can create their own account in the app (Profile → Create account).
- **Content rating:** Reference questionnaire. No violence, sexual content, gambling or drugs; users can send text suggestions, which are reviewed by staff and never published automatically.
- **Target audience:** 13+ is the simplest choice (13–15, 16–17, 18+). Choosing under 13 brings the Families policy and extra rules.
- **Foreground service permissions:** the app uses `FOREGROUND_SERVICE_MEDIA_PLAYBACK`. Choose **Media playback**. Description: "Songs keep playing with the screen off or in another app, with controls in the notification and on the lock screen. The user starts playback by tapping a song and can stop it at any time." Google also asks for a short video: show tapping a song, locking the phone, then pausing from the lock screen.
- **News app:** No. **Government app:** No. **Financial features:** None. **Health:** None.
