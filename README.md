# kintsugios-look

So sieht KintsugiOS aus: Theme, Icons, Mauszeiger, Hintergrundbild, Boot-Bildschirm und die
Voreinstellungen neuer Benutzer. Vorbild ist macOS Tahoe, **Apple-Grafiken sind nicht enthalten**.

Das Paket wird vom [iso-builder](https://github.com/kintsugios/iso-builder) gebaut und in das ISO
aufgenommen.

| Teil | Wo |
|---|---|
| MacTahoe-Theme und -Icons, WhiteSur-Mauszeiger | [`tools/make-theme.sh`](tools/make-theme.sh) lädt sie beim Bauen, fest auf einen Commit und per sha256 geprüft, und entfernt die Icons, die Apples nachbilden |
| Eigene Icons, Hintergrundbild, Boot-Bildschirm | [`data/`](data), gezeichnet von [`tools/generate.py`](tools/generate.py): nach einer Änderung von Hand ausführen und die Ergebnisse einchecken |
| Menüleiste, Dock, Schrift, Fensterknöpfe | [`zz_kintsugios-desktop.gschema.override`](data/schemas/zz_kintsugios-desktop.gschema.override) |
| Hintergrundbild, Anmeldebildschirm von Mint | [`zz_kintsugios-look.gschema.override`](data/schemas/zz_kintsugios-look.gschema.override) |

Die Voreinstellungen gelten nur, wo ein Benutzer nichts anderes gewählt hat. `zz_` sorgt dafür, dass
sie nach denen von Mint gelesen werden.

Die eigenen Icons liegen unter den Namen von Mints Icons im MacTahoe-Theme. So gewinnen sie, ohne eine
Datei eines anderen Pakets zu ändern.

## Bauen

```sh
tools/build-deb.sh          # nach build/, braucht Internet
```

Die Liste `APPLE_LOOKALIKES` und der Commit des Icon-Themes müssen zu
[mac-extras](https://github.com/kintsugios/mac-extras) passen: Das holt genau diese Icons auf Wunsch
zurück.

## Lizenzen

MacTahoe-gtk-theme: MIT. MacTahoe-icon-theme und WhiteSur-cursors: GPL-3.0. Alle von
[vinceliuice](https://github.com/vinceliuice), die Lizenztexte liegen im Paket.
