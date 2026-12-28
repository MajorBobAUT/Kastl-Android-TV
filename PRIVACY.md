# Privacy Policy — Kastl for Android TV

**Effective date:** December 28, 2026
**App:** Kastl for Android TV (`at.kastl.tv`)
**Developer:** MajorBobAUT
**Contact:** [majorbobdev@gmail.com](mailto:majorbobdev@gmail.com)

[Deutsche Kurzfassung](#datenschutzhinweis-kurzfassung-auf-deutsch)

## 1. Overview

Kastl is a local-first media player. **The app collects no personal data and sends nothing to the developer.**

- **No Kastl servers:** there is no developer-owned cloud, proxy, sync or relay server.
- **No telemetry, analytics or ads:** no analytics, crash-reporting or advertising libraries, and no tracking across apps.
- **No Kastl account.**
- **Support requests:** if you write an e-mail or open a GitHub issue, the developer receives what you send (for example your e-mail address or GitHub user name and your message) and uses it to answer and to fix problems. Downloads and issues on GitHub are covered by [GitHub's privacy statement](https://docs.github.com/en/site-policy/privacy-policies/github-privacy-statement).

## 2. What stays on your device

- Sources, profiles, watch history and progress, watchlist, favorites, rows, channel folders, channel lists, programme guide, cached images and metadata, and settings are stored in the app's private storage.
- Passwords, access tokens, API keys and Trakt/Simkl tokens are encrypted with a key held in the **Android Keystore** (AES-256-GCM).
- Android cloud backup and device-to-device transfer are switched off for the app.
- Kastl keeps a limited log on the device to help with troubleshooting. Passwords, tokens, API keys, PINs and signed stream or playlist addresses are removed before anything is written. Logs can still contain server addresses and titles. They are never uploaded automatically.

## 3. Connections to your sources

Your device connects **directly** to the servers, shares and providers you set up.

- **Plex, Jellyfin, Emby, WebDAV** receive your sign-in or token, what you browse and play (including watch progress), your IP address and details about the app (name, version, platform and a random installation ID). Signing in to Plex contacts `plex.tv` ([Plex privacy policy](https://www.plex.tv/about/privacy-legal/)).
- **IPTV providers, playlist and guide addresses** receive your login or address, your IP address and the app's User-Agent (or one you set yourself).
- **Images and logos** are loaded from the addresses your sources name, so those hosts see your IP address.
- Kastl can use unencrypted HTTP, because many home servers and IPTV services only offer that. Whoever can watch that network connection can read it.

How your server or provider handles your data is governed by their own rules.

## 4. Optional services

Kastl contains no API keys. These services are contacted only if you set them up or use the function. Each of them receives your IP address.

- **TMDB** (with your key): selected language, search words, and titles, years or IDs of movies and series. [Privacy policy](https://www.themoviedb.org/privacy-policy). *This product uses the TMDB API but is not endorsed or certified by TMDB.*
- **OMDb** (with your key): IMDb ID and season, for ratings. [Terms](https://www.omdbapi.com/legal.htm)
- **IntroDB** (only when switched on): IMDb ID, season and episode, for skip times. [Terms](https://introdb.app/docs/terms)
- **Trakt and Simkl** (when connected): watch progress, watched state and, for Trakt, watchlist changes. [Trakt](https://trakt.tv/privacy) · [Simkl](https://simkl.com/about/policies/privacy/)
- **Speed test** (only when you start it, under Settings → Streams): downloads test data from Cloudflare (`speed.cloudflare.com`) and can measure a recent stream from your own server. [Cloudflare privacy policy](https://www.cloudflare.com/privacypolicy/)
- **Trailers:** YouTube trailers open in an installed app such as YouTube or SmartTube, whose privacy policy applies ([Google](https://policies.google.com/privacy)). Trailer files offered by your sources play inside Kastl.

## 5. Update check

Kastl never checks for updates on its own.

Version 1.5.0 has a **Check for Updates** button under Settings → Help & Info. When you press it, the app asks GitHub (`api.github.com`) for the latest release of its source code project. That project is private, so GitHub answers "not found" and the app shows that no public release is available. Nothing is downloaded or installed. The request contains your IP address, the app's name and version, and standard web request details; no device ID, sign-in or usage data.

New versions are downloaded by you from this repository's releases page.

## 6. Transfer and logs over your home network

Both functions run only while their screen is open, only in your local network, and send nothing to external servers. Each shows a QR code and an address, protected by a 6-digit code that changes after 5 wrong attempts and locks after 15.

- **Wi-Fi config transfer:** lets another device upload a backup to the TV or download one. A backup downloaded this way contains no passwords, API keys or playlist addresses.
- **Log server:** offers the cleaned logs for download and stops after 15 minutes or when you leave the screen.

This local connection is **not encrypted**. Use it only in a network you trust.

**Backup files:** a backup exported with "Include Credentials" contains your passwords and keys as readable text. Treat it like a password list.

## 7. Android TV home screen

Kastl can put Continue Watching entries and rows on your TV's home screen and lets the system search find titles. This happens on the device; the developer receives nothing.

## 8. Permissions

| Permission | Why |
| --- | --- |
| Internet, network state | Connect to your sources and the services above |
| Wi-Fi state | Show the TV's local address for transfer and logs |
| Read/write TV guide data | Home screen entries on Android TV |
| Keep awake | Playback |
| Install packages | Only for an in-app update that you confirm; not used while the update check finds nothing |

## 9. Deleting your data

- Remove sources, profiles, history, API keys and Trakt/Simkl connections in **Settings**.
- **Android settings → Apps → Kastl → Clear cache / Clear data.**
- Uninstalling the app deletes everything it stored, including in-app backups and keys.
- Data on your servers and accounts is managed there.

## 10. Children

Kastl collects no personal data and runs no servers, so the developer does not knowingly collect information from children.

## 11. Changes and contact

This policy may change when the app changes. Updates appear here with a new effective date.

E-mail [majorbobdev@gmail.com](mailto:majorbobdev@gmail.com) · [GitHub Issues](https://github.com/MajorBobAUT/Kastl-Android-TV/issues)

---

## Datenschutzhinweis (Kurzfassung auf Deutsch)

**Gültig ab:** 28. Dezember 2026 · **App:** Kastl für Android TV (`at.kastl.tv`) · **Entwickler:** MajorBobAUT ([majorbobdev@gmail.com](mailto:majorbobdev@gmail.com))

- **Keine Telemetrie:** Kastl betreibt keine eigenen Server und enthält keine Analyse-, Werbe- oder Absturzberichts-Bibliotheken. An den Entwickler werden keine Daten gesendet.
- **Lokale Speicherung:** Quellen, Verlauf, Profile, Senderlisten, Programmführer und Einstellungen bleiben auf deinem Gerät. Passwörter, Tokens und API-Schlüssel werden verschlüsselt gespeichert (Android Keystore). Cloud-Backups sind deaktiviert.
- **Direkte Verbindungen:** Dein Gerät verbindet sich direkt mit deinen Quellen und, nur wenn du sie nutzt, mit TMDB, OMDb, IntroDB, Trakt, Simkl, Plex, dem Speedtest von Cloudflare und Trailer-Apps.
- **Update-Prüfung:** nur auf Knopfdruck. Version 1.5.0 fragt dabei bei GitHub nach dem (privaten) Quellcode-Projekt, bekommt „nicht gefunden“ und lädt nichts herunter.
- **Heimnetz-Funktionen:** Übertragung und Log-Server laufen nur bei geöffnetem Bildschirm, mit 6-stelligem Code und unverschlüsselt. Nutze sie nur in einem vertrauenswürdigen Netz.
- **Daten löschen:** in den Einstellungen, über **Android-Einstellungen → Apps → Kastl → Daten löschen** oder durch Deinstallieren.
