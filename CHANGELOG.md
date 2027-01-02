# What's new

Versions before 1.5.1 are listed for completeness; they are not offered for download here.

## 1.9.4

- **New: spoiler protection for series**, off by default. One switch blurs the pictures of episodes you have neither watched nor started, the other hides their descriptions. Switch them on under **Settings → Appearance & Language**. On Android TV's home screen such an episode shows the series' picture and description instead.
- A watchlist entry, favorite or "watched" mark you change while the Kastl Account sync runs is no longer brought back or lost.
- A TMDB key that TMDB rejects is now named as such, with a button that leads to the key. Before, the message pointed to your sources.

## 1.9.3

Everything new since 1.9.1 (1.9.2 was never published).

- **New default rows on Home** for new installations: Continue Watching, Watchlist, Genres, Awards and Trending and Popular movies and series are on, in this order. Favorites, Top Rated and all rows from your sources are off. Switch them on under **Settings → Home & Navigation** (phone: **Settings → Home**).
- Existing installations keep their rows, switches and order. Only rows added from now on, for a new source or library, come switched off.
- **Restore Default Rows** now asks first and then really restores the defaults: Kastl's and TMDB's rows come back in the default order with their default switches and names, all other rows follow, switched off. If you want the new default view after updating, use this button. Your own order, switches and row names are lost, with the Kastl Account sync on also on your other devices.
- A source without any visible row no longer leaves Home looking empty: it says that rows are still switched off and leads to the setting.
- Removing a TMDB key and entering it again leaves your rows as they were.
- Settings, sources and Home rows changed while the Kastl Account sync runs are no longer lost or reverted.

## 1.9.1

Everything new since 1.8.0 (1.9.0 was never published).

- **New: Kastl for phones and tablets** (`kastl-phone-v1.9.1.apk`), a separate app next to the TV app, for Android 8 or newer: your own sources, Home, Search, library, Live TV, picture-in-picture, downloads from your own media server (not IPTV), the optional Kastl Account and signing in a TV. This is its first version.
- Packages prepared for your account are no longer reported again and again: while everything they brought is on the device, they stay hidden. Delete one of those sources or keys and the package is offered again. A package you took over before shows up once more after this update.
- The recovery key of a new sync passphrase is shown again if the app was closed before you confirmed it.
- A WebDAV file named like `Film (2020)` keeps its full title.

## 1.8.0

- New welcome screen after a fresh install: sign in by QR code and code on the TV, or with the sign-in options on a phone or tablet, or choose **Local Account**.
- Existing installations do not see it.
- On a TV the welcome screen requests a sign-in code from the server before you sign in (see [PRIVACY.md](PRIVACY.md)).

## 1.7.0

- Ready-made packages: take over sources and API keys prepared for your Kastl Account with one click.
- Your existing sources stay.
- TMDB and OMDb keys come as separate packages.
- The operator can withdraw provided sources and keys; the app then removes them on all devices of that account. Withdrawing TMDB or OMDb removes the key entered there, even your own; keys you enter afterwards stay.

## 1.6.0

- Optional Kastl Account: your profiles, progress and lists on all your devices.
- Sources and settings sync end-to-end encrypted, only with your sync passphrase.
- Kastl starts again after many kinds of damage, and offers a rescue screen.
- Many fixes for Live TV, the player, sources and backups.

## 1.5.2

- Smoother navigation on TVs with weak chips: lighter focus shadows and backgrounds.
- New setting **Reduce effects** (Settings → Appearance & Language): Auto, On or Off.
- Auto switches it on for low-memory and 32-bit devices: no shadows, no picture fade-in.

## 1.5.1 — first public download

**Updates from inside the app**
- **Update app**, the first entry in Settings, shows your version and what is new, and installs the update. Android asks you to confirm.
- Kastl looks for a new version at most once a day and only shows a hint. You can switch this off.
- Coming from 1.5.0 or older, install 1.5.1 by hand once. Your data is kept.

**Playback**
- Jumping in catch-up to a point without data goes back to where it was playing, instead of marking the stream as broken.
- A server's short placeholder video for a missing file no longer counts as the film or episode: it is not marked watched and the next episode doesn't start.

**Fixes**
- The next episode no longer shows a full progress bar, and watched ticks on the detail page appear right after playback.
- Search no longer loses letters typed quickly on a connected keyboard.
- "M3U playlist" is translated.
- The privacy, support and problem-report links in the app open public pages.

## 1.5.0

**Settings and home screen**
- Settings are grouped under your profile card, and each entry shows its current value. Rarely needed options moved to "Advanced" pages.
- Home rows show 10 to 30 titles (you choose) and end in "See All". The header can show new titles or your watchlist.
- Search also accepts a connected keyboard and the remote's number keys.

**Streams and playback**
- Filter the stream list by audio language. The choice is remembered and also applies to the next episode.
- Intro and credits can be skipped for copies picked from the stream list too.
- Once the credits start, a title counts as watched, however you leave the player.
- A copy that never played no longer leaves a resume point.

**Live TV**
- A frozen picture or a channel the provider refuses for a moment is picked up again.
- Large channel lists open faster and use less memory.
- The guide follows the channel buttons and also loads for channels far down the list.

**Fixes**
- A wrong password or unreachable server is explained in your language.
- Fewer repeated sign-ins at IPTV providers, and a refused password is not sent again on its own.
- Faster start, and many smaller fixes.

*Includes everything from 1.4.0.*

## 1.4.0 — not released on its own

- ExoPlayer is now the player for everything. mpv is used only if you switch it on.
- The Live TV preview and full screen share one connection.
- Kastl picks a copy your device can play before opening it.
- The remote's focus stays where you were.

## 1.3.0

- Genres and Awards rows on the home screen (with your own TMDB key).
- Better choice of streams; if a copy fails, the next one starts at the same position.
- Very large channel lists and programme guides load.
- A failed refresh keeps your previous channels and guide.
- Many fixes for playback, sign-in and the remote.

## 1.2.0

- Channel buttons and number keys switch channels in full screen, with a "now and next" banner.
- YouTube and SmartTube trailers.
- QR codes for transfer and logs.
- More reliable playlist and guide updates, and an option to hide providers' divider entries.
- Added an update check in the settings.

## 1.1.1

- Fixes for programme guide matching, channel names and search, live playback and the guide view.
- Download for 32-bit devices with mpv.

## 1.1.0

- German and English interface.
- Optional mpv player with styled subtitles and upscaling.
- Permanent signing key, so later versions install over earlier ones.

## 1.0.0

- First version: Plex, Jellyfin, Emby, WebDAV, Xtream Codes, M3U and XMLTV; Live TV with guide and multiview; profiles, accent colors, Trakt and Simkl; backup and transfer over the home network.
