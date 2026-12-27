# Forever Loot voor Mac (DMG) 🗺️🏰

Mac-versie van Forever Loot v5.3 (warme dungeon-art, 3D-achtige
wereld, unieke stats op elke drop en kwaliteit-rollen met kans op
epic): dezelfde HTML5-versie als op CachyOS/Steam Deck en itch.io,
verpakt als echte Mac-app (Swift + WKWebView) en geleverd als DMG.
De DMG-bestandsnaam en release-tag heten nog 3.0; de inhoud is v5.3.

## Installeren

1. Download `ForeverLoot-3.0-macos-arm64.dmg` bij de
   [releases](https://github.com/evilwes/forever-loot/releases)
   (Apple Silicon, macOS 11 of nieuwer).
2. Open de DMG en sleep **ForeverLoot.app** naar **Programma's**.
3. Eerste keer openen: macOS blokkeert apps die niet door Apple zijn
   ondertekend. Ga naar **Systeeminstellingen → Privacy en beveiliging**
   en klik onderaan op **Open toch**. Daarna start hij gewoon.

## Besturing

Zelfde als op pc/Deck: WASD/pijltjes bewegen, aanvallen automatisch,
1/2/3 of ◀ ▶ + Enter voor keuzes, G granaat, Tab kaart, P pauze,
M geluid. Volledig scherm: **⌃⌘F** of de groene knop linksboven.
Een aangesloten controller werkt via de Gamepad API van WKWebView
(klik eerst in het venster als toetsen niet reageren).

Highscores en instellingen blijven bewaard op deze Mac.

## Zelf bouwen

De GitHub Actions-workflow `.github/workflows/macos-dmg.yml` bouwt
de app op een Intel-runner (`macos-15-intel`) met
`swiftc -target arm64-apple-macos11.0`, maakt het icoon uit
`icon.png.b64`, bundelt `forever-loot.html` in Resources, signeert
ad-hoc en maakt met `hdiutil` een DMG met Applications-symlink.
Release-tag: `v3.0-macos`.
