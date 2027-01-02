<p align="center">
  <img src="images/banner.png" alt="Kastl für Android TV" width="480">
</p>

<h1 align="center">Kastl für Android TV</h1>

<p align="center"><a href="README.md">English</a> · <strong>Deutsch</strong></p>

Kastl ist ein Mediaplayer für deinen Fernseher. Er bringt deine eigenen Medienserver, IPTV-Playlists und Live-TV in einer App zusammen, die du bequem mit der Fernbedienung nutzt.

**Kastl liefert keine Inhalte, keine Sender und keine Zugänge zu Diensten.** Du verbindest, was du schon hast.

**[⬇ Neueste Version herunterladen](https://github.com/MajorBobAUT/Kastl-Android-TV-pub/releases/latest)**

[Screenshots](#screenshots) · [Funktionen](#was-kastl-kann) · [Voraussetzungen](#voraussetzungen) · [Welche Datei?](#welche-datei-brauche-ich) · [Installieren](#installieren) · [Handy](#handy-und-tablet) · [Aktualisieren](#aktualisieren) · [Erste Schritte](#erste-schritte) · [Fernbedienung](#fernbedienung) · [Konto](#kastl-konto-freiwillig) · [Geräte](#welche-geräte) · [Umziehen](#einrichtung-mitnehmen) · [Hilfe](#probleme-und-fragen)

## Screenshots

| Startseite | Details |
| :---: | :---: |
| ![Startseite mit Weiterschauen und Filmreihen](images/home.jpg) | ![Filmseite mit Beschreibung und Besetzung](images/detail.jpg) |
| **Suche** | **Quellen** |
| ![Suche mit Bildschirmtastatur](images/search.jpg) | ![Liste der Quellen, die man hinzufügen kann](images/sources.jpg) |
| **Akzentfarbe** | **Live-TV-Einstellungen** |
| ![Farbauswahl mit Gold](images/accent-color.jpg) | ![Live-TV-Einstellungen](images/livetv-settings-de.jpg) |
| **Übertragung per WLAN** | **Diagnose** |
| ![WLAN-Übertragung mit Adresse, Code und QR-Code](images/wifi-transfer.jpg) | ![Diagnose mit Protokoll-Einstellungen](images/diagnostics.jpg) |

<sub>Die Screenshots stammen aus früheren Versionen; Details können heute anders aussehen. Filmdaten und Bilder stammen von TMDB. This product uses the TMDB API but is not endorsed or certified by TMDB.</sub>

## Was Kastl kann

- **Alle Quellen an einem Ort:** Plex, Jellyfin, Emby und WebDAV, dazu IPTV über Xtream Codes oder M3U-Playlists mit XMLTV-Programmführer.
- **Eine aufgeräumte Startseite:** Weiterschauen, Watchlist und Favoriten, Reihen mit „Alle anzeigen“. Mit deinem eigenen kostenlosen TMDB-Key bekommst du außerdem Poster, Infos, Trailer sowie Reihen für Trends, Genres und Film- und Serienpreise. Reihen deiner Quellen, Favoriten und Bestbewertete sind anfangs aus; du schaltest sie unter **Einstellungen → Start & Navigation** ein (Handy: **Einstellungen → Startseite**).
- **Den passenden Stream wählen:** Du suchst dir eine Fassung aus und filterst nach Tonsprache. Kastl merkt sich die Sprache und probiert zuerst, was dein Gerät abspielen kann.
- **Keine Spoiler:** Auf Wunsch zeigen Folgen, die du weder gesehen noch angefangen hast, ein unscharfes Bild und keinen Text.
- **Vorspann und Abspann überspringen:** mit den Markierungen deines Jellyfin-, Emby- oder Plex-Servers oder dem optionalen Dienst IntroDB. Sobald der Abspann beginnt, gilt der Titel als gesehen.
- **Live-TV:** Programmführer, eine Vorschau, die ohne neue Verbindung ins Vollbild wechselt, Programmtasten und Zifferntasten, Favoriten und Ordner, Catch-up (wenn dein Anbieter es unterstützt), bis zu vier Sender gleichzeitig und eigene 24/7-Sender aus deinen Sammlungen.
- **Suchen** über deine Quellen, mit der Bildschirmtastatur, einer angeschlossenen Tastatur oder den Zifferntasten.
- **Ganz deins:** Profile, Akzentfarben, Deutsch und Englisch.
- **Immer abgeglichen:** optional mit dem Kastl-Konto zwischen deinen Geräten sowie mit Trakt und Simkl.
- **Teil deines Fernsehers:** Weiterschauen und Suche auf dem Startbildschirm von Android TV / Google TV.
- **Leicht umziehen:** Backups und Übertragung im Heimnetz per QR-Code.
- **Leicht aktualisieren:** Neue Versionen installierst du direkt in der App.
- **Zwei Player:** Standard ist ExoPlayer. Die größeren Downloads enthalten zusätzlich **mpv**, das du bei Bedarf einschaltest, etwa für aufwendig gestaltete Untertitel oder ein Format, das dein Gerät nicht abspielt.

## Voraussetzungen

- **Android TV** oder **Google TV** ab Android 8, oder **Fire TV** ab Fire OS 7. Fire-TV-Geräte mit **Vega OS** können keine Android-Apps installieren.
- Eigene Quellen: ein Medienserver, eine Netzwerkfreigabe oder ein IPTV-Abo.
- Kastl gibt es in keinem App-Store. Du installierst die App selbst aus der Datei unten.

**Getestet** wurde vor allem im Android-TV-Emulator, nicht auf jedem Fernseher, jeder Box und jedem Stick. Ob 4K, HDR, **Dolby Vision**, **DTS** oder andere Surround-Formate funktionieren, hängt von deinem Gerät und deiner Tonanlage ab.

## Welche Datei brauche ich?

Jedes [Release](https://github.com/MajorBobAUT/Kastl-Android-TV-pub/releases/latest) enthält drei APK-Dateien für den TV (`kastl.apk` ist eine Kopie der ersten, für den Downloader-Code):

| Dateiname endet auf | Für | mit mpv |
| --- | --- | :---: |
| `compact-universal.apk` | **Unsicher? Nimm diese.** Läuft auf jedem unterstützten Gerät und ist klein. | nein |
| `libmpv-armeabi-v7a.apk` | 32-Bit-Geräte: die meisten Streaming-Sticks und viele Fernseher, z. B. Fire TV Stick, Chromecast mit Google TV, Google TV Streamer | ja |
| `libmpv-arm64-v8a.apk` | Geräte mit 64-Bit-System, z. B. NVIDIA Shield TV Pro | ja |

Ein starker Prozessor heißt noch nicht 64-Bit-System. Meldet dein Fernseher, dass die App nicht installiert wurde, nimm eine andere Datei.

## Installieren

### Mit der App „Downloader“ (ohne Computer)

**Google TV / Android TV**

1. Installiere **Downloader** (von AFTVnews) aus dem Play Store auf deinem Fernseher.
2. Erlaube der App, andere Apps zu installieren: **Einstellungen → Apps → Sicherheit & Einschränkungen → Unbekannte Quellen → Downloader**. Die Menünamen sind je nach Hersteller etwas anders; vielleicht fragt dein Fernseher auch beim ersten Mal selbst.

**Fire TV**

1. Installiere **Downloader** aus dem Amazon Appstore.
2. Fehlen unter **Einstellungen → Mein Fire TV** die „Entwickleroptionen“, öffne **Info** und wähle sieben Mal den Gerätenamen.
3. Gehe zu **Einstellungen → Mein Fire TV → Entwickleroptionen → Apps unbekannter Herkunft installieren** und schalte **Downloader** ein.

**Dann auf beiden**

1. Öffne Downloader und tippe den Code **6200819** in das Adressfeld ein.
2. Der Download startet. Bestätige **Installieren**.

Der Code lädt immer die neueste kleine Version (`compact-universal`), die auf allen unterstützten Geräten läuft. Willst du die größere mpv-Version oder geht der Code bei dir nicht, gib stattdessen `github.com/MajorBobAUT/Kastl-Android-TV-pub/releases/latest` ein, scrolle zu **Assets** und wähle die APK für dein Gerät.

Du kannst die APK auch am Computer laden und mit USB-Stick und Dateimanager oder per `adb install -r <Datei>.apk` auf den Fernseher bringen.

### Download prüfen (freiwillig)

Jedes Release enthält `SHA256SUMS.txt`. Vergleiche am Computer den Wert deiner Datei mit dem in der Liste:

```bash
shasum -a 256 kastl-tv-*.apk              # macOS
sha256sum kastl-tv-*.apk                  # Linux
certutil -hashfile <Datei>.apk SHA256     # Windows
```

`kastl.apk` (das lädt der Code) ist dieselbe Datei wie `...-compact-universal.apk`: Vergleiche ihren Wert mit dieser Zeile.

Alle APKs sind mit demselben Schlüssel signiert. Der SHA-256-Wert des Zertifikats ist
`7dcbd67cf508197348905bc24950456e99e50e3fdac712008f0710dcfb6807b2`
(`apksigner verify --print-certs <Datei>.apk` zeigt ihn an).

## Handy und Tablet

Seit 1.9.1 gibt es auch **Kastl für Handys und Tablets**: eine eigene App neben der TV-App, ab Android 8. Es ist ihre erste Version.

- **Datei:** `kastl-phone-v<Version>.apk` im [neuesten Release](https://github.com/MajorBobAUT/Kastl-Android-TV-pub/releases/latest). Der Downloader-Code und `kastl.apk` bleiben die TV-App.
- **Installieren:** Datei aufs Handy laden, öffnen und dem Browser oder Dateimanager das Installieren erlauben, wenn Android fragt.
- **Deine Quellen wie am TV:** Plex, Jellyfin, Emby, WebDAV und IPTV, mit Home, Suche, Mediathek, Profilen und dem freiwilligen Kastl-Konto, mit dem du auch einen TV anmeldest.
- **Live-TV** mit Programmführer.
- **Downloads:** Filme und Folgen von deinem eigenen Medienserver speichern und ohne Netz ansehen. IPTV lässt sich nicht herunterladen.
- **Bild-in-Bild** und Wiedergabesteuerung in der Benachrichtigung und auf dem Sperrbildschirm.
- **Aktualisieren** direkt in der App, in den Einstellungen. Sie lädt nur ihre eigene Datei.

## Aktualisieren

Kastl ab Version 1.5.1 aktualisiert sich selbst. **App aktualisieren** ist der erste Eintrag in den **Einstellungen**:

1. Öffne **Einstellungen → App aktualisieren**. Kastl sucht nach einer neuen Version und zeigt, was neu ist.
2. Drück **Aktualisieren**. Kastl lädt dieselbe Art von Datei, die du installiert hast, und prüft sie.
3. Bestätige die Installation im Android-Installer.

Beim ersten Mal braucht Kastl deine Erlaubnis, Apps zu installieren: Drück **Erlauben**, schalte es für Kastl ein und geh mit **Zurück** wieder zurück.

Kastl sucht auch selbst, höchstens einmal am Tag nach dem Öffnen und nie während der Wiedergabe. Es gibt kein Pop-up, nur einen Hinweis bei den **Einstellungen**. Ausschalten kannst du das auf derselben Seite mit **Automatisch nach Updates suchen**.

**Du hast 1.5.0 oder älter?** Dann aktualisiere einmal von Hand: Lade die neue APK und [installiere sie](#installieren) über die alte.

Quellen, Anmeldungen, Favoriten und Fortschritt bleiben erhalten.

- **Vorher nicht deinstallieren.** Dabei gehen alle App-Daten verloren, auch die in der App gespeicherten Backups.
- Android installiert keine ältere Version über eine neuere.

## Erste Schritte

1. Eine neue Installation beginnt mit einem Willkommens-Bildschirm: Melde dich bei einem Kastl-Konto an (am TV per QR-Code mit dem Handy) oder wähle **Lokales Konto**. Dann gehe zu **Einstellungen → Quellen**. Füge deinen Server, deine Freigabe oder deinen IPTV-Zugang hinzu. Plex zeigt dir einen Code, den du auf `plex.tv/link` eingibst.
2. Freiwillig: Unter **Einstellungen → Konten & Metadaten** kannst du einen kostenlosen [TMDB-API-Key](https://www.themoviedb.org/settings/api) für Poster, Infos und Entdecken-Reihen eintragen. Dort richtest du auch Trakt und Simkl ein.
3. Öffne **Live-TV**. Große Senderlisten samt Programmführer brauchen beim ersten Mal etwas Zeit.
4. Die Sprache änderst du unter **Einstellungen → Darstellung & Sprache**.

## Fernbedienung

| Taste | Wirkung |
| --- | --- |
| Pfeile | Bewegen |
| OK | Öffnen oder auswählen; während eines Films: Pause / weiter |
| OK gedrückt halten | Weitere Optionen, z. B. Watchlist, Favorit, gesehen; bei Sendern auch Multiview |
| Zurück | Zurück, schließen |
| ◀ ▶ während eines Films | Spulen |
| ▲ ▼ während der Wiedergabe | Player-Menü zeigen (Ton, Untertitel, Streams, …) |
| Play / Pause, Zurückspulen, Vorspulen | Wiedergabe |
| **CH+ / CH-** | Nächster / voriger Sender |
| **0–9** | Direkt zur Sendernummer |
| Guide, Suche (falls vorhanden) | Live-TV öffnen, Suche öffnen |

Im Live-TV-Vollbild wechseln nur **CH+ / CH-** und die **Zifferntasten** den Sender. Die Pfeile nie.

## Einrichtung mitnehmen

Kastl verwendet dasselbe Backup-Format wie Kastl auf Apple-Geräten. Beide Geräte müssen im selben Heimnetz sein.

**Vom iPhone, iPad oder Mac**

1. Am Fernseher: **Einstellungen → Sicherung & Übertragung → Konfiguration von anderem Gerät empfangen**.
2. Am Apple-Gerät: **Einstellungen → Speicher & Backup → Hochladen…**
3. Folge den Schritten am Fernseher: QR-Code scannen (oder die Adresse im Browser eingeben) und den 6-stelligen Code eintippen.

**Von einem anderen Android TV**

1. Öffne am alten Fernseher denselben Bildschirm, scanne den QR-Code und lade das Backup auf Handy oder Computer.
2. Öffne den Bildschirm am neuen Fernseher und lade diese Datei hoch.

Ein vom Fernseher heruntergeladenes Backup enthält **keine Passwörter, API-Keys oder Playlist-Adressen**, die gibst du also neu ein. Ein Backup, das sie enthält, ist reiner Text: Behalte es für dich und lösch es danach.

## Kastl-Konto (freiwillig)

Kastl funktioniert vollständig ohne Konto. Mit Konto sind Profile, Fortschritt, Merkliste und Favoriten auf deinen Geräten gleich. Du richtest es unter **Einstellungen → Kastl-Konto** ein, gleich auf dem Willkommens-Bildschirm einer neuen Installation oder später dort, am Fernseher mit E-Mail oder indem du den angezeigten Code bestätigst: in Kastl auf dem Handy oder auf der Webseite hinter dem QR-Code.

Quellen, Anmeldedaten und Einstellungen werden erst abgeglichen, wenn du eine **Sync-Passphrase** festlegst, und sind dann Ende-zu-Ende verschlüsselt. Bewahre Passphrase und Wiederherstellungsschlüssel auf: Niemand kann sie für dich wiederherstellen. Verlauf, Listen, Profile und Profilbilder sind **nicht** Ende-zu-Ende verschlüsselt. Das Konto kannst du in der App löschen. Mehr dazu: [PRIVACY.md](PRIVACY.md)

**Fertige Pakete:** Wurde für dein Konto ein Paket mit Quellen und API-Schlüsseln bereitgestellt, siehst du es dort und übernimmst es mit einem Klick; vorhandene Quellen bleiben. Ein solches Paket bleibt **ohne** Ende-zu-Ende-Verschlüsselung auf dem Server, auch nachdem du es übernommen hast, bis es zurückgezogen wird oder du es ablehnst; Ablehnen gilt für das ganze Konto. Solange alles daraus auf einem Gerät ist, wird es dort nicht erneut angeboten; löschst du eine dieser Quellen oder einen Schlüssel, erscheint es wieder (siehe [PRIVACY.md](PRIVACY.md)).

## Welche Geräte?

- **Google TV / Android TV** ab Android 8.
- **Fire TV** mit Fire OS 7 oder 8, zum Beispiel Stick 4K Max, Stick 4K (2023), Stick HD (2024), Stick 3. Gen., Stick Lite, Cube 2. und 3. Gen.
- **Zu alt:** Fire OS 5 und 6, zum Beispiel der **erste Stick 4K (2018)**, Stick 2. Gen. und viele Fire-TV-Fernseher von 2017–2019.
- **Geht nicht:** Vega OS, also Stick 4K Select, Stick HD (2026) und Stick 4K 3. Gen. (2026).

Dein Modell findest du unter **Einstellungen → Mein Fire TV → Info**. Die Liste richtet sich nach Amazons Systemversionen; **auf echter Fire-TV-Hardware wurde Kastl noch nicht ausprobiert**.

## Probleme und Fragen

<details>
<summary><strong>Kastl startet nicht</strong></summary>

Nach wiederholt gescheiterten Starts zeigt Kastl einen Rettungsbildschirm. Probier der Reihe nach: <strong>Erneut starten</strong>, <strong>Ohne automatisches Laden starten</strong>, <strong>Zwischenspeicher und Senderdaten zurücksetzen</strong> (Quellen, Verlauf und Einstellungen bleiben). <strong>Alles zurücksetzen</strong> löscht alle Daten. <strong>Fehlertext anzeigen</strong> hilft beim Melden.
</details>

<details>
<summary><strong>Ein Problem melden (Tester)</strong></summary>

<a href="https://github.com/MajorBobAUT/Kastl-Android-TV-pub/issues/new/choose">Eröffne ein Issue</a> oder schreib eine E-Mail: Gerät und Kastl-Version, was du getan hast und was passiert ist. Ein Protokoll hilft: <strong>Einstellungen → Hilfe &amp; Info → Detaillierte Protokollierung &amp; Log-Server</strong>, Protokollierung einschalten, das Problem wiederholen, dann <strong>Protokolle im Netzwerk senden</strong>. <strong>Lies das Protokoll, bevor du es weitergibst</strong>, und entferne Serveradressen, Titel und anderes Private. Stelle nichts Privates öffentlich ein.
</details>

<details>
<summary><strong>„App wurde nicht installiert“</strong></summary>

Probier eine der anderen APK-Dateien (siehe <a href="#welche-datei-brauche-ich">welche Datei</a>) und prüfe die <a href="#voraussetzungen">Voraussetzungen</a>.
</details>

<details>
<summary><strong>Ein Titel hat kein Bild oder keinen Ton</strong></summary>

Vielleicht kann dein Gerät das Format nicht, zum Beispiel Dolby Vision oder DTS. Wähle unter <strong>Streams</strong> eine andere Fassung. Mit einer der libmpv-Dateien kannst du auch <strong>Einstellungen → Player → mpv-Engine verwenden</strong> einschalten.
</details>

<details>
<summary><strong>Ein Live-Sender startet nicht</strong></summary>

Viele IPTV-Zugänge erlauben nur eine Verbindung gleichzeitig. Beende die Wiedergabe auf anderen Geräten und versuch es noch einmal.
</details>

<details>
<summary><strong>Keine Poster oder Beschreibungen</strong></summary>

Trage unter <strong>Einstellungen → Konten &amp; Metadaten</strong> einen TMDB-API-Key ein.
</details>

<details>
<summary><strong>Wo finde ich die Protokolle?</strong></summary>

<strong>Einstellungen → Hilfe &amp; Info → Detaillierte Protokollierung &amp; Log-Server</strong>. Passwörter und Tokens werden entfernt, Serveradressen und Titel können aber enthalten sein. Poste Protokolle nicht öffentlich.
</details>

## Datenschutz

Keine Werbung, kein Tracking. Ohne das freiwillige Kastl-Konto gehen keine persönlichen Daten an den Entwickler; einzige Ausnahme: Ein TV fordert einen Anmeldecode an, solange er den Willkommens- oder Konto-Bildschirm zeigt. Deine Anmeldedaten werden verschlüsselt gespeichert. Die App verbindet sich mit deinen Quellen, den Diensten, die du nutzt, und für neue Versionen mit GitHub (die automatische Suche ist abschaltbar). Mehr dazu: [PRIVACY.md](PRIVACY.md)

## Hilfe und Kontakt

- Fehler oder Idee: [Issue eröffnen](https://github.com/MajorBobAUT/Kastl-Android-TV-pub/issues/new/choose). **Poste niemals Anmeldedaten, Playlist-Adressen oder Serveradressen.**
- Privates: [majorbobdev@gmail.com](mailto:majorbobdev@gmail.com)

## Versionen und Lizenzen

- [Was ist neu](CHANGELOG.md) (Englisch)
- Kastl für Android TV und für Handys: © 2026, kostenlos nutzbar. Hier findest du Downloads und Infos, nicht den Quellcode der App.
- Open-Source-Bestandteile: [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md). Quellen und Bauanleitung der LGPL-Bibliotheken: [lgpl/](lgpl/README.md)

Spiele nur Inhalte ab, die du sehen darfst. Genannte Produktnamen gehören ihren Inhabern; Kastl steht mit ihnen in keiner Verbindung.
