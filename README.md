<p align="center">
  <img src="images/banner.png" alt="Kastl for Android TV" width="480">
</p>

<h1 align="center">Kastl for Android TV</h1>

<p align="center"><strong>English</strong> · <a href="README.de.md">Deutsch</a></p>

Kastl is a media player for your TV. It brings your own media servers, IPTV playlists and Live TV together in one app that works with the remote.

**Kastl ships no content, no channels and no sign-ins for any service.** You connect what you already have.

**[⬇ Download the latest version](https://github.com/MajorBobAUT/Kastl-Android-TV-pub/releases/latest)**

[Screenshots](#screenshots) · [Features](#what-it-can-do) · [Requirements](#requirements) · [Which file?](#which-file-do-i-need) · [Install](#install) · [Phones](#phones-and-tablets) · [Update](#update) · [First steps](#first-steps) · [Remote](#remote-control) · [Account](#kastl-account-optional) · [Devices](#which-devices) · [Move your setup](#move-your-setup) · [Help](#problems-and-questions)

## Screenshots

| Home | Details |
| :---: | :---: |
| ![Home screen with Continue Watching and movie rows](images/home.jpg) | ![Movie page with description and cast](images/detail.jpg) |
| **Search** | **Sources** |
| ![Search with on-screen keyboard](images/search.jpg) | ![List of source types that can be added](images/sources.jpg) |
| **Accent color** | **Live TV settings (German)** |
| ![Accent color picker set to Gold](images/accent-color.jpg) | ![Live TV settings in German](images/livetv-settings-de.jpg) |
| **Transfer over Wi-Fi** | **Diagnostics** |
| ![Wi-Fi transfer with address, code and QR code](images/wifi-transfer.jpg) | ![Diagnostics with logging options](images/diagnostics.jpg) |

<sub>The screenshots were taken with earlier versions; details may look different today. Movie data and images are from TMDB. This product uses the TMDB API but is not endorsed or certified by TMDB.</sub>

## What it can do

- **All your sources in one place:** Plex, Jellyfin, Emby and WebDAV, plus IPTV via Xtream Codes or M3U playlists with an XMLTV programme guide.
- **A tidy home screen:** Continue Watching, your watchlist and favorites, rows with "See All". With your own free TMDB key you also get posters, details, trailers and rows for trends, genres and film and series awards. Rows from your sources, favorites and top rated start switched off; you switch them on under **Settings → Home & Navigation** (phone: **Settings → Home**).
- **Pick the right stream:** choose between copies of a title and filter them by audio language. Kastl remembers the language and tries copies your device can play first.
- **No spoilers:** if you like, episodes you have not watched or started show a blurred picture and no description.
- **Skip intro and credits:** uses the markers of your Jellyfin, Emby or Plex server, or the optional IntroDB service. Once the credits start, the title counts as watched.
- **Live TV:** programme guide, a preview that continues into full screen without reconnecting, channel buttons and number keys, favorites and folders, catch-up (if your provider offers it), up to four channels at once, and your own 24/7 channels made from your collections.
- **Search** across your sources with the on-screen keyboard, a connected keyboard or the remote's number keys.
- **Make it yours:** profiles, accent colors, English and German.
- **Stay in sync:** optional Kastl Account across devices, and Trakt and Simkl.
- **Part of your TV:** Continue Watching and search on the Android TV / Google TV home screen.
- **Easy moving:** backups and transfer over your home network with a QR code.
- **Easy updating:** new versions install from inside the app.
- **Two players:** ExoPlayer plays by default. The larger downloads also contain **mpv**, which you can switch on if you need it, for example for elaborately styled subtitles or a format your device cannot play.

## Requirements

- **Android TV** or **Google TV** with Android 8 or newer, or **Fire TV** with Fire OS 7 or newer. Fire TV devices with **Vega OS** cannot install Android apps.
- Your own sources: a media server, a network share or an IPTV subscription.
- Kastl is not in an app store. You install it yourself from the file below.

**Tested** mainly on the Android TV emulator, not on every TV, box or stick. Whether 4K, HDR, **Dolby Vision**, **DTS** or other surround formats work depends on your device and your sound system.

## Which file do I need?

Each [release](https://github.com/MajorBobAUT/Kastl-Android-TV-pub/releases/latest) has three APK files for the TV (`kastl.apk` is a copy of the first one, for the Downloader code):

| File name ends in | For | mpv included |
| --- | --- | :---: |
| `compact-universal.apk` | **Not sure? Take this one.** Runs on every supported device and is small. | no |
| `libmpv-armeabi-v7a.apk` | 32-bit devices: most streaming sticks and many TVs, e.g. Fire TV Stick, Chromecast with Google TV, Google TV Streamer | yes |
| `libmpv-arm64-v8a.apk` | 64-bit Android systems, e.g. NVIDIA Shield TV Pro | yes |

A powerful processor does not mean a 64-bit system. If your TV says the app was not installed, try another file.

## Install

### With the Downloader app (no computer needed)

**Google TV / Android TV**

1. Install **Downloader** (by AFTVnews) from the Play Store on your TV.
2. Allow it to install apps: **Settings → Apps → Security & restrictions → Unknown sources → Downloader**. The menu names differ a little between makers; your TV may also simply ask the first time.

**Fire TV**

1. Install **Downloader** from the Amazon Appstore.
2. If you don't see "Developer options" under **Settings → My Fire TV**: open **About** and select your device name seven times.
3. Go to **Settings → My Fire TV → Developer options → Install unknown apps** and switch on **Downloader**.

**Then, on both**

1. Open Downloader and type the code **6200819** into the address field.
2. The download starts. Confirm **Install**.

The code always loads the latest small version (`compact-universal`), which runs on every supported device. If you want the larger mpv version, or the code doesn't work for you, enter `github.com/MajorBobAUT/Kastl-Android-TV-pub/releases/latest` instead, scroll to **Assets** and select the APK for your device.

You can also download the APK on a computer and bring it to the TV with a USB stick and a file manager, or with `adb install -r <file>.apk`.

### Check your download (optional)

Every release contains `SHA256SUMS.txt`. On a computer, compare the value of your file with the one in that list:

```bash
shasum -a 256 kastl-tv-*.apk              # macOS
sha256sum kastl-tv-*.apk                  # Linux
certutil -hashfile <file>.apk SHA256      # Windows
```

`kastl.apk` (what the code downloads) is the same file as `...-compact-universal.apk`: compare its value with that line.

All APKs are signed with the same key. Its certificate SHA-256 is
`7dcbd67cf508197348905bc24950456e99e50e3fdac712008f0710dcfb6807b2`
(`apksigner verify --print-certs <file>.apk` shows it).

## Phones and tablets

Since 1.9.1 there is also **Kastl for phones and tablets**: a separate app next to the TV app, for Android 8 or newer. This is its first version.

- **File:** `kastl-phone-v<version>.apk` on the [latest release](https://github.com/MajorBobAUT/Kastl-Android-TV-pub/releases/latest). The Downloader code and `kastl.apk` remain the TV app.
- **Install:** download the file on your phone, open it, and allow your browser or file manager to install apps when Android asks.
- **Your sources, as on the TV:** Plex, Jellyfin, Emby, WebDAV and IPTV, with Home, Search, your library, profiles and the optional Kastl Account, which also signs in a TV.
- **Live TV** with the programme guide.
- **Downloads:** save films and episodes from your own media server to watch offline. IPTV cannot be downloaded.
- **Picture-in-picture**, and playback controls in the notification and on the lock screen.
- **Update** from inside the app, in its settings. It only takes its own file.

## Update

Kastl 1.5.1 and newer updates itself. **Update app** is the first entry in **Settings**:

1. Open **Settings → Update app**. Kastl looks for a new version and shows what is new.
2. Press **Update**. Kastl downloads the same kind of file you installed and checks it.
3. Confirm Android's installer.

The first time, Kastl needs your permission to install apps: press **Allow**, switch it on for Kastl and come back with **Back**.

Kastl also looks by itself, at most once a day after you open it and never during playback. It shows no pop-up, only a hint at **Settings**. You can switch this off with **Look for updates automatically** on the same page.

**Coming from 1.5.0 or older?** Update by hand once: download the new APK and [install it](#install) over the old one.

Your sources, sign-ins, favorites and watch progress are kept.

- **Don't uninstall first.** That deletes all app data, including backups stored in the app.
- Android does not install an older version over a newer one.

## First steps

1. A new installation starts with a welcome screen: sign in to a Kastl Account (on a TV by scanning the QR code with your phone) or choose **Local Account**. Then go to **Settings → Sources**. Add your server, share or IPTV login. Plex shows a code you enter at `plex.tv/link`.
2. Optional: under **Settings → Accounts & Metadata**, add a free [TMDB API key](https://www.themoviedb.org/settings/api) for posters, details and the discovery rows. Trakt and Simkl are set up there too.
3. Open **Live TV**. A large channel list and its guide can take a while to load the first time.
4. Change the language under **Settings → Appearance & Language**.

## Remote control

| Button | What it does |
| --- | --- |
| Arrows | Move around |
| OK | Open or select; during a film: play / pause |
| Hold OK | More options, e.g. watchlist, favorite, watched; on a channel also multiview |
| Back | Go back, close |
| ◀ ▶ during a film | Seek |
| ▲ ▼ during playback | Show the player controls (audio, subtitles, streams, …) |
| Play / Pause, Rewind, Fast forward | Playback |
| **CH+ / CH-** | Next / previous channel |
| **0–9** | Jump to a channel number |
| Guide, Search (if your remote has them) | Open Live TV, open Search |

In full-screen Live TV, only **CH+ / CH-** and the **number keys** change the channel. The arrows never do.

## Move your setup

Kastl uses the same backup format as Kastl on Apple devices. Both devices must be in the same home network.

**From an iPhone, iPad or Mac**

1. On the TV: **Settings → Backup & Transfer → Receive Config from Another Device**.
2. On the Apple device: **Settings → Storage & Backup → Upload…**
3. Follow the steps on the TV: scan the QR code (or type the address into a browser) and enter the 6-digit code.

**From another Android TV**

1. On the old TV, open the same screen, scan the QR code and download the backup to your phone or computer.
2. On the new TV, open the screen again and upload that file.

A backup downloaded from the TV contains **no passwords, API keys or playlist addresses**, so enter those again. A backup that does contain them is plain text: keep it private and delete it when you are done.

## Kastl Account (optional)

Kastl works fully without an account. With one, your profiles, watch progress, watchlist and favorites are the same on your devices. Set it up under **Settings → Kastl Account**, on the welcome screen of a new installation or later under that setting: on the TV with e-mail or by confirming the code it shows, in Kastl on your phone or on the web page behind the QR code.

Sources, sign-ins and settings are only synced after you set a **sync passphrase**, and are then end-to-end encrypted. Keep the passphrase and the recovery key: nobody can restore them for you. History, lists, profiles and profile photos are **not** end-to-end encrypted. You can delete the account in the app. Details: [PRIVACY.md](PRIVACY.md)

**Ready-made packages:** if someone set up a package with sources and API keys for your account, you see it there and take it over with one click; your existing sources stay. Such a package stays on the server **without** end-to-end encryption, also after you have taken it over, until it is withdrawn or you decline it; declining counts for your whole account. While everything it brought is on a device, it is not offered there again; delete one of those sources or keys and it is (see [PRIVACY.md](PRIVACY.md)).

## Which devices?

- **Google TV / Android TV** with Android 8 or newer.
- **Fire TV** with Fire OS 7 or 8, for example Stick 4K Max, Stick 4K (2023), Stick HD (2024), Stick 3rd gen., Stick Lite, Cube 2nd and 3rd gen.
- **Too old:** Fire OS 5 and 6, for example the **first Stick 4K (2018)**, Stick 2nd gen. and many Fire TV sets from 2017–2019.
- **Not possible:** Vega OS, that is Stick 4K Select, Stick HD (2026) and Stick 4K 3rd gen. (2026).

Find your model under **Settings → My Fire TV → About**. This list follows Amazon's system versions; Kastl has **not been tried on real Fire TV hardware** yet.

## Problems and questions

<details>
<summary><strong>Kastl doesn't start</strong></summary>

After repeated failed starts Kastl shows a rescue screen. Try in this order: <strong>Start again</strong>, <strong>Start without automatic loading</strong>, <strong>Clear cache and channel data</strong> (sources, history and settings stay). <strong>Reset everything</strong> deletes all data. <strong>Show error text</strong> helps when you report the problem.
</details>

<details>
<summary><strong>Reporting a problem (testers)</strong></summary>

<a href="https://github.com/MajorBobAUT/Kastl-Android-TV-pub/issues/new/choose">Open an issue</a> or write an e-mail: your device and Kastl version, what you did and what happened. A log helps: <strong>Settings → Help &amp; Info → Detailed Logging &amp; Network Log Server</strong>, switch logging on, repeat the problem, then <strong>Send logs over the network</strong>. <strong>Read the log before you share it</strong> and remove server addresses, titles or anything else private. Don't post private data publicly.
</details>

<details>
<summary><strong>"App not installed"</strong></summary>

Try one of the other APK files (see <a href="#which-file-do-i-need">which file</a>). Check that your device meets the <a href="#requirements">requirements</a>.
</details>

<details>
<summary><strong>A title has no picture or no sound</strong></summary>

Your device may not support the format, for example Dolby Vision or DTS. Choose another copy under <strong>Streams</strong>. With one of the libmpv files you can also switch on <strong>Settings → Player → Use the mpv engine</strong>.
</details>

<details>
<summary><strong>A live channel doesn't start</strong></summary>

Many IPTV accounts allow only one connection at a time. Stop playback on other devices and try again.
</details>

<details>
<summary><strong>No posters or descriptions</strong></summary>

Add a TMDB API key under <strong>Settings → Accounts &amp; Metadata</strong>.
</details>

<details>
<summary><strong>Where do I find the logs?</strong></summary>

<strong>Settings → Help &amp; Info → Detailed Logging &amp; Network Log Server</strong>. Passwords and tokens are removed, but logs can still show server addresses and titles. Don't post them publicly.
</details>

## Privacy

No ads, no tracking. Without the optional Kastl Account, no personal data goes to the developer; the one exception is that a TV requests a sign-in code while it shows the welcome or account screen. Your sign-ins are stored encrypted. The app connects to your own sources, to the services you use and, to look for new versions, to GitHub (the automatic check can be switched off). Details: [PRIVACY.md](PRIVACY.md)

## Support

- Bug or idea: [open an issue](https://github.com/MajorBobAUT/Kastl-Android-TV-pub/issues/new/choose). **Never post logins, playlist URLs or server addresses.**
- Private matters: [majorbobdev@gmail.com](mailto:majorbobdev@gmail.com)

## Versions and licences

- [What's new](CHANGELOG.md)
- Kastl for Android TV and for phones: © 2026, free to use. This repository holds the downloads and information, not the app's source code.
- Open-source components: [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md). Sources and build instructions for the LGPL libraries: [lgpl/](lgpl/README.md)

Only play content you have the right to watch. Product names mentioned here belong to their owners; Kastl is not affiliated with them.
