# Privacy Policy — Kastl for Android TV and Android phones

**Effective date:** December 31, 2026
**Apps:** Kastl for Android TV (`at.kastl.tv`) and Kastl for Android, the app for phones and tablets (`at.kastl.mobile`; see section 13)
**Developer:** MajorBobAUT
**Contact:** [majorbobdev@gmail.com](mailto:majorbobdev@gmail.com)

[Deutsche Kurzfassung](#datenschutzhinweis-kurzfassung-auf-deutsch)

## 1. Overview

Kastl is a local-first media player. **Without the optional Kastl Account, the app sends no personal data to the developer — with one exception on a TV: the request for a sign-in code (section 2).**

- **No relay servers:** your media and IPTV traffic never passes through a server of the developer.
- **No telemetry, analytics or ads:** no analytics, crash-reporting or advertising libraries, and no tracking across apps.
- **No account needed:** everything works without signing in (choose **Local Account** on the welcome screen). The optional account keeps your devices in step (section 2).
- **Support requests:** if you write an e-mail or open a GitHub issue, the developer receives what you send (for example your e-mail address or GitHub user name and your message) and uses it to answer and to fix problems. Downloads and issues on GitHub are covered by [GitHub's privacy statement](https://docs.github.com/en/site-policy/privacy-policies/github-privacy-statement).

## 2. Optional Kastl Account and sync

Signing in is optional. If you never sign in, nothing in this section happens, apart from the TV sign-in code described next. If you do, the app talks over HTTPS to the developer's project at **Supabase** (sign-in, database and file storage, in the EU, region `eu-west-1`, Ireland). [Supabase privacy policy](https://supabase.com/privacy)

**TV sign-in code, before any sign-in:** on a TV, the welcome screen of a new installation and the account page (while signed out) show a code and a QR code. To get one, the TV sends the server its device name (the model), the platform, a one-time public key and the app's public access key, then asks every few seconds whether the code was confirmed. No identifier of you or of the installation and nothing about your sources is sent. The server keeps the code, a hash of the TV's secret for it, the name, platform, public key, state and expiry time. The code is valid for 10 minutes; its record is deleted once it has been expired for more than an hour, the next time any TV asks for a code. As with any request, the server sees your IP address and keeps technical logs. The requests stop when you leave that screen or choose **Local Account**. A phone or tablet sends nothing to the server until you pick a way to sign in.

**Sign-in data:** your e-mail address and, if you set one, a password (stored only as a hash), or the identity Google or Apple return if you use them to sign in. Confirmation, sign-in code and password reset e-mails are sent to that address. The server sees your IP address and keeps technical logs.

**Not end-to-end encrypted.** These are protected by per-account access rules, but the developer, who runs the database, can technically read them:

- profiles: name, avatar and **profile photo**
- watch progress (including which source and version you last used), watched episodes, watchlist, favorites and learned intro/credits times
- for the titles in those lists: title, type, year, TMDB/IMDb IDs, description and artwork addresses. Passwords and tokens are removed from the addresses; an address can still show where your server or provider is
- your device list: device name, platform, app version, a random installation ID and when it was last active

**End-to-end encrypted.** Only after you set a sync passphrase: your sources with addresses, user names, passwords and tokens, playlist and guide addresses, API keys, Trakt/Simkl tokens, app settings, home rows, channel folders, own channels and favorite channels. Your device encrypts them before sending (AES-256-GCM; the key is protected with a key derived from your passphrase by PBKDF2-HMAC-SHA256, 600,000 iterations). The server only holds encrypted data. If you lose both the passphrase and the recovery key, they cannot be recovered.

**Ready-made packages:** the developer can prepare a package with sources, sign-ins and API keys for your account. It is **not end-to-end encrypted**: its contents are stored readably on the server, and the developer can read them. A package has no 24-hour limit: it normally stays on the server without an expiry, **also after you have taken it over**, so that you can take it over again or on another device, until the developer withdraws it or you dismiss it. Dismissing deletes the contents on the server and counts for your whole account, on all devices. A one-time package is deleted as soon as it is taken over, one with an expiry date can no longer be taken over after that date, and deleting your account deletes the packages with it. Its name and list of source names can remain until then. Your device notes which packages it added (their identifiers and what they brought, no sign-ins), so that it does not offer them again while that is still there.

**Withdrawing:** the developer can take back sources and API keys that were provided to you, also TMDB or OMDb keys from their own packages. Each of your devices on this account removes them the next time it checks. Withdrawing TMDB or OMDb removes the key entered there, even your own; keys you enter afterwards stay. For this the server stores the kind of item, its identifier, a label, the times and who withdrew it, but no sign-ins or keys, until the item is provided again or the account is deleted.

**Signing in a TV with another device:** when you confirm the code in Kastl on your phone, the phone passes the encryption key on in a form only that TV can open. The QR code opens a web page served by GitHub Pages, where you can sign in and confirm the code without the app; that sends no key.

**On your device:** the session and encryption key are stored encrypted with the Android Keystore. Signing out removes them; your library and settings stay.

**Deleting the account:** **Settings → Kastl Account → Delete account**. This asks the server to delete the account and what is stored for it, and you choose whether to keep or erase the data on the device. You can also use the [account deletion page](https://majorbobaut.github.io/kastl-web/delete-account.html) or write an e-mail. Copies in the provider's backups expire on the provider's schedule. Uninstalling the app does not delete the account.

## 3. What stays on your device

- Sources, profiles, watch history and progress, watchlist, favorites, rows, channel folders, channel lists, programme guide, cached images and metadata, and settings are stored in the app's private storage.
- Passwords, access tokens, API keys and Trakt/Simkl tokens are encrypted with a key held in the **Android Keystore** (AES-256-GCM).
- Android cloud backup and device-to-device transfer are switched off for the app.
- Kastl keeps a limited log on the device to help with troubleshooting. Passwords, tokens, API keys, PINs and signed stream or playlist addresses are removed before anything is written. Logs can still contain server addresses and titles. They are never uploaded automatically.

## 4. Connections to your sources

Your device connects **directly** to the servers, shares and providers you set up.

- **Plex, Jellyfin, Emby, WebDAV** receive your sign-in or token, what you browse and play (including watch progress), your IP address and details about the app (name, version, platform and a random installation ID). Signing in to Plex contacts `plex.tv` ([Plex privacy policy](https://www.plex.tv/about/privacy-legal/)).
- **IPTV providers, playlist and guide addresses** receive your login or address, your IP address and the app's User-Agent (or one you set yourself).
- **Images and logos** are loaded from the addresses your sources name, so those hosts see your IP address.
- Kastl can use unencrypted HTTP, because many home servers and IPTV services only offer that. Whoever can watch that network connection can read it.

How your server or provider handles your data is governed by their own rules.

## 5. Optional services

Kastl contains no API keys. These services are contacted only if you set them up or use the function. Each of them receives your IP address.

- **TMDB** (with your key): selected language, search words, and titles, years or IDs of movies and series. [Privacy policy](https://www.themoviedb.org/privacy-policy). *This product uses the TMDB API but is not endorsed or certified by TMDB.*
- **OMDb** (with your key): IMDb ID and season, for ratings. [Terms](https://www.omdbapi.com/legal.htm)
- **IntroDB** (only when switched on): IMDb ID, season and episode, for skip times. [Terms](https://introdb.app/docs/terms)
- **Trakt and Simkl** (when connected): watch progress, watched state and, for Trakt, watchlist changes. [Trakt](https://trakt.tv/privacy) · [Simkl](https://simkl.com/about/policies/privacy/)
- **Speed test** (only when you start it, under Settings → Streams): downloads test data from Cloudflare (`speed.cloudflare.com`) and can measure a recent stream from your own server. [Cloudflare privacy policy](https://www.cloudflare.com/privacypolicy/)
- **Trailers:** YouTube trailers open in an installed app such as YouTube or SmartTube, whose privacy policy applies ([Google](https://policies.google.com/privacy)). Trailer files offered by your sources play inside Kastl.

## 6. App updates (GitHub)

Kastl updates itself from this public repository, [`MajorBobAUT/Kastl-Android-TV-pub`](https://github.com/MajorBobAUT/Kastl-Android-TV-pub). It asks GitHub without any sign-in or token.

- **When:** automatically at most once a day, shortly after the app was opened and never during playback. It also asks when you open **Settings → Update app**. There is no pop-up: a found version only shows as a hint at **Settings** and at **Update app**. You can switch the automatic check off under **Settings → Update app**; the check you start there yourself stays available.
- **Address:** `https://api.github.com/repos/MajorBobAUT/Kastl-Android-TV-pub/releases/latest`; the APK and `SHA256SUMS.txt` are downloaded from the addresses that answer names, which GitHub serves.
- **Data sent:** standard HTTPS request headers (`User-Agent: Kastl-AndroidTV/<version>`, `Accept`) and, as with any internet request, your IP address. No device identifier, no installation identifier, no credentials and no usage data.
- **Download and checks:** an APK is downloaded only when you choose **Update**, into the app's private cache. It is handed to Android's package installer only if its **SHA-256 checksum** matches and it is Kastl, not older than the installed version and signed with the same key. Otherwise it is deleted. Android asks you before it installs anything.
- [GitHub Privacy Statement](https://docs.github.com/en/site-policy/privacy-policies/github-privacy-statement)

## 7. Transfer and logs over your home network

Both functions run only while their screen is open, only in your local network, and send nothing to external servers. Each shows a QR code and an address, protected by a 6-digit code that changes after 5 wrong attempts and locks after 15.

- **Wi-Fi config transfer:** lets another device upload a backup to the TV or download one. A backup downloaded this way contains no passwords, API keys or playlist addresses.
- **Log server:** offers the cleaned logs for download and stops after 15 minutes or when you leave the screen.

This local connection is **not encrypted**. Use it only in a network you trust.

**Backup files:** a backup exported with "Include Credentials" contains your passwords and keys as readable text. Treat it like a password list.

## 8. Android TV home screen

Kastl can put Continue Watching entries and rows on your TV's home screen and lets the system search find titles. This happens on the device; the developer receives nothing.

## 9. Permissions

| Permission | Why |
| --- | --- |
| Internet, network state | Connect to your sources, the services above, the optional Kastl Account and GitHub for app updates |
| Wi-Fi state | Show the TV's local address for transfer and logs |
| Read/write TV guide data | Home screen entries on Android TV |
| Keep awake | Playback |
| Install packages | Hand an update you chose, once checked, to Android's package installer |

## 10. Deleting your data

- Kastl Account: see section 2.
- Remove sources, profiles, history, API keys and Trakt/Simkl connections in **Settings**.
- **Android settings → Apps → Kastl → Clear cache / Clear data.**
- Uninstalling the app deletes everything it stored, including in-app backups and keys.
- Data on your servers and accounts is managed there.

## 11. Children

Without an account, the developer receives no personal data beyond what the TV sign-in code request in section 2 involves. The developer does not knowingly collect information from children; don't create an account for a child without a parent's permission.

## 12. Changes and contact

This policy may change when the app changes. Updates appear here with a new effective date.

E-mail [majorbobdev@gmail.com](mailto:majorbobdev@gmail.com) · [GitHub Issues](https://github.com/MajorBobAUT/Kastl-Android-TV-pub/issues)

## 13. Kastl for Android (phones and tablets)

Everything above also applies to the phone app (`at.kastl.mobile`), with these differences:

- **Nothing before you choose.** The phone app shows no sign-in code, so it sends nothing to the developer's server until you pick a way to sign in.
- **Profile photos.** You pick a picture with Android's photo picker. The app sees only that picture, asks for no storage or camera permission, scales it down and keeps a copy in its private storage. It leaves the device only with an optional Kastl Account (section 2).
- **Camera.** The app does not use the camera. To sign in a TV you type its code, or scan its QR code with your phone's own camera app.
- **Downloads.** A movie or episode you save for offline viewing is fetched directly from your own media server (Plex, Jellyfin, Emby, WebDAV); IPTV cannot be downloaded. The file, its subtitles, pictures and title details are kept in the app's private storage, outside any backup, and are not sent anywhere else. What you watch offline is reported to that server once it can be reached again. A download stays until you delete it or uninstall the app, also if you remove its server from Kastl.
- **Notifications.** Used to show playback controls and the progress of downloads. They are created on the device; no push service is involved. Android 13 and later asks before an app may show notifications.
- **Sending your setup to a TV.** From **Settings → Backup & Transfer** the phone can send a backup of your setup, with or without sign-ins, straight to a TV on your home network, protected by the code on the TV's screen. Like the other local tools this connection is unencrypted (section 7); use it only on a network you trust.
- **Sharing the log.** **Settings → Help & Info** hands the redacted error log to Android's share sheet. It goes only where you send it.
- **Clipboard and autofill.** The app reads the clipboard only when you tap **Paste**. Your password manager can fill in sign-in fields; a recovery key you copy is marked as sensitive.
- **App updates.** As in section 6, but the phone app takes only its own file from the release (`kastl-phone-…apk`) and names itself `Kastl-Android/<version>`.
- **No TV integration.** Watch Next, home screen channels and TV search (section 8) do not exist on a phone, and the app does not request their permission.

Permissions of the phone app, besides those in section 9 (it asks for no TV guide access):

| Permission | Why |
| --- | --- |
| Foreground service (media playback, data transfer) | Keep sound and downloads going while the app is hidden |
| Notifications | Playback controls and download progress |
| Run after restart | Continue downloads that were waiting |
| Keep awake | Playback and downloads |

---

## Datenschutzhinweis (Kurzfassung auf Deutsch)

**Gültig ab:** 31. Dezember 2026 · **Apps:** Kastl für Android TV (`at.kastl.tv`) und Kastl für Handys und Tablets (`at.kastl.mobile`) · **Entwickler:** MajorBobAUT ([majorbobdev@gmail.com](mailto:majorbobdev@gmail.com))

- **Keine Telemetrie:** Kastl enthält keine Analyse-, Werbe- oder Absturzberichts-Bibliotheken. Medien und IPTV laufen nie über Server des Entwicklers. Ohne Kastl-Konto gehen keine persönlichen Daten an den Entwickler – Ausnahme am TV: die Anfrage nach einem Anmeldecode (nächster Punkt).
- **Anmeldecode am TV (schon vor einer Anmeldung):** Der Willkommens-Bildschirm einer neuen Installation und die Konto-Seite (ohne Anmeldung) zeigen einen Code mit QR-Code. Dafür sendet der TV Gerätenamen (Modell), Plattform, einen Einmal-Schlüssel und den öffentlichen App-Schlüssel an den Server und fragt dann alle paar Sekunden nach, ob der Code bestätigt wurde. Der Server speichert Code, einen Hash des TV-Geheimnisses, Name, Plattform, Schlüssel, Status und Ablaufzeit. Der Code gilt 10 Minuten; der Eintrag wird gelöscht, sobald er mehr als eine Stunde abgelaufen ist und das nächste Mal irgendein TV einen Code anfordert. Der Server sieht wie bei jeder Anfrage die IP-Adresse. Mit **Lokales Konto** oder beim Verlassen des Bildschirms enden die Anfragen. Ein Handy oder Tablet sendet nichts, bevor du eine Anmeldeart wählst.
- **Freiwilliges Kastl-Konto (Supabase, EU, Irland):** Gespeichert werden E-Mail-Adresse bzw. Google-/Apple-Anmeldung, Passwort nur als Hash.
  - **Nicht Ende-zu-Ende verschlüsselt** (der Entwickler kann es technisch lesen): Profile samt Namen und Profilbildern, Wiedergabestand und Verlauf, Merkliste, Favoriten, Intro-/Abspannzeiten, Angaben zu diesen Titeln und eine Geräteliste (Name, Plattform, App-Version, zufällige Kennung, zuletzt aktiv).
  - **Fertige Pakete:** Der Entwickler kann für dein Konto ein Paket mit Quellen, Zugangsdaten und API-Schlüsseln bereitstellen. Es ist **nicht Ende-zu-Ende verschlüsselt** und für den Entwickler lesbar. Eine 24-Stunden-Frist gibt es nicht: Es bleibt in der Regel ohne Ablauf auf dem Server, **auch nachdem du es übernommen hast**, bis der Entwickler es zurückzieht oder du es ablehnst. Ablehnen löscht den Inhalt und gilt für das ganze Konto. Ein einmaliges Paket wird beim Übernehmen gelöscht, eines mit Ablaufdatum lässt sich danach nicht mehr übernehmen, mit dem Konto werden auch die Pakete gelöscht. Name und Liste der Quellennamen können bis dahin bleiben. Dein Gerät merkt sich, welche Pakete es übernommen hat (ohne Zugangsdaten), um sie nicht erneut anzubieten, solange alles noch da ist.
  - **Entzug:** Der Entwickler kann bereitgestellte Quellen und API-Schlüssel (auch TMDB und OMDb als einzelne Pakete) wieder entziehen. Jedes Gerät mit diesem Konto entfernt sie bei der nächsten Abfrage. Ein Entzug von TMDB oder OMDb entfernt den eingetragenen Schlüssel, auch einen eigenen; danach neu eingetragene bleiben. Der Server speichert dazu Art, Kennung, Bezeichnung, Zeitpunkte und wer entzogen hat, aber keine Zugangsdaten, bis der Eintrag neu bereitgestellt oder das Konto gelöscht wird.
  - **Ende-zu-Ende verschlüsselt** (nur mit Sync-Passphrase): Quellen, Zugangsdaten, API-Schlüssel und Einstellungen. Ohne Passphrase und Wiederherstellungsschlüssel sind sie verloren.
- **Konto löschen:** in der App unter **Einstellungen → Kastl-Konto → Konto löschen**, über die [Löschseite](https://majorbobaut.github.io/kastl-web/delete-account.html) oder per E-Mail. Kopien in Sicherungen des Anbieters laufen nach dessen Fristen aus.
- **Lokale Speicherung:** Quellen, Verlauf, Profile, Senderlisten, Programmführer und Einstellungen liegen auf deinem Gerät und verlassen es für Kastl nur mit Konto. Passwörter, Tokens und API-Schlüssel werden verschlüsselt gespeichert (Android Keystore). Cloud-Backups sind deaktiviert.
- **Direkte Verbindungen:** Dein Gerät verbindet sich direkt mit deinen Quellen und, nur wenn du sie nutzt, mit TMDB, OMDb, IntroDB, Trakt, Simkl, Plex, dem Speedtest von Cloudflare und Trailer-Apps.
- **App-Updates:** Kastl fragt höchstens einmal am Tag kurz nach dem Öffnen (nie während der Wiedergabe) und wenn du **Einstellungen → App aktualisieren** öffnest bei GitHub nach einer neuen Version (`MajorBobAUT/Kastl-Android-TV-pub`), ohne Anmeldung und ohne Geräte-Kennung; GitHub sieht deine IP-Adresse und die App-Version. Es gibt kein Pop-up, nur einen Hinweis bei den Einstellungen. Die automatische Suche kannst du unter **Einstellungen → App aktualisieren** abschalten. Eine APK wird erst auf deinen Wunsch geladen und nur dann an Androids Paketinstaller übergeben, wenn die **SHA-256-Prüfsumme** stimmt und es Kastl ist, nicht älter als die installierte Version und mit demselben Schlüssel signiert.
- **Heimnetz-Funktionen:** Übertragung und Log-Server laufen nur bei geöffnetem Bildschirm, mit 6-stelligem Code und unverschlüsselt. Nutze sie nur in einem vertrauenswürdigen Netz.
- **Daten löschen:** in den Einstellungen, über **Android-Einstellungen → Apps → Kastl → Daten löschen** oder durch Deinstallieren.

### Handy-App (Kastl for Android)

Alles oben Gesagte gilt auch auf dem Handy, mit diesen Unterschieden:

- **Profilbilder:** Du wählst ein Bild über Androids Fotoauswahl; die App sieht nur dieses Bild, braucht keine Speicher- oder Kameraberechtigung und speichert eine verkleinerte Kopie auf dem Gerät. Es verlässt das Gerät nur mit Kastl-Konto.
- **Kamera:** Die App nutzt die Kamera nicht. Zum Anmelden eines TV gibst du den Code ein oder scannst den QR-Code mit der Kamera-App des Handys.
- **Downloads:** Gespeicherte Filme und Folgen kommen direkt von deinem eigenen Medienserver (Plex, Jellyfin, Emby, WebDAV); IPTV lässt sich nicht herunterladen. Datei, Untertitel, Bilder und Angaben zum Titel liegen im privaten Speicher der App, außerhalb jeder Sicherung, und gehen an niemanden sonst. Was du offline ansiehst, wird dem Server gemeldet, sobald er wieder erreichbar ist. Ein Download bleibt, bis du ihn löschst oder die App deinstallierst – auch wenn du den Server aus Kastl entfernst.
- **Benachrichtigungen:** Für die Wiedergabesteuerung und den Fortschritt von Downloads, erzeugt auf dem Gerät, ohne Push-Dienst. Ab Android 13 fragt Android vorher um Erlaubnis.
- **An den TV senden:** Das Handy kann eine Sicherung deiner Einrichtung (mit oder ohne Zugangsdaten) direkt an einen TV im Heimnetz schicken, geschützt durch den Code am TV. Die Verbindung ist unverschlüsselt; nutze sie nur in einem Netz, dem du vertraust.
- **Protokoll teilen, Zwischenablage:** Das bereinigte Fehlerprotokoll geht nur dorthin, wohin du es teilst. Die Zwischenablage wird nur beim Tippen auf **Einfügen** gelesen.
- **Updates:** Die Handy-App lädt nur ihre eigene Datei aus der Veröffentlichung (`kastl-phone-…apk`).
