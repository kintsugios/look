# kintsugios-look

So sieht KintsugiOS aus: Theme, Icons, Mauszeiger, Hintergrundbild, Boot-Bildschirm und die
Voreinstellungen neuer Benutzer. Vorbild ist macOS Tahoe, **Apple-Grafiken sind nicht enthalten**.

| Paket | Inhalt |
|---|---|
| `kintsugios-look` | Theme, Icons, Mauszeiger, Hintergrundbild, dazu für den Cutefish-Desktop der Look und die Voreinstellungen. Braucht kein Cinnamon |
| `kintsugios-boot-screen` | Boot-Bildschirm (Plymouth), kommt als Empfehlung mit |
| `kintsugios-look-cinnamon` | Voreinstellungen für Cinnamon und Mints Anmeldebildschirm |

Die Pakete werden vom [iso-builder](https://github.com/kintsugios/iso-builder) gebaut und in das ISO
aufgenommen.

## Aussehen einschalten

Neue Benutzer bekommen es von selbst. Wer schon ein Konto hat, startet im angemeldeten
Cutefish-Desktop, ohne `sudo`:

```sh
kintsugios-look apply           # einschalten, wirkt sofort
kintsugios-look apply --force   # auch Werte ändern, die du selbst gewählt hast
kintsugios-look reset           # vorherige Werte zurückholen
```

`apply` ändert nur, was noch auf Cutefishs Voreinstellung steht, und sagt, was es stehen lässt. Die
angehefteten Programme im Dock ändert es nie. Vor dem Entfernen des Pakets `reset` ausführen.

## Was wo liegt

| Teil | Wo |
|---|---|
| MacTahoe-Theme und -Icons, WhiteSur-Mauszeiger | [`tools/make-theme.sh`](tools/make-theme.sh) lädt sie beim Bauen, fest auf einen Commit und per sha256 geprüft, und entfernt die Icons, die Apples nachbilden |
| Eigene Icons, Hintergrundbild, Boot-Bildschirm | [`data/`](data), gezeichnet von [`tools/generate.py`](tools/generate.py): nach einer Änderung von Hand ausführen und die Ergebnisse einchecken |
| Cutefish: Glas von Dock, Menüs und Kontrollzentrum | [`look.json`](data/cutefish/looks/kintsugios/tahoe/look.json), Regeln in [cutefishos/looks](https://github.com/cutefishos/looks) |
| Cutefish: Voreinstellungen neuer Benutzer | [`data/cutefish/skel`](data/cutefish/skel/.config/cutefish); dieselben Werte stehen in [`bin/kintsugios-look`](bin/kintsugios-look) |
| Cinnamon: Menüleiste, Dock, Schrift, Fensterknöpfe | [`zz_kintsugios-desktop.gschema.override`](data/schemas/zz_kintsugios-desktop.gschema.override) |
| Cinnamon: Hintergrundbild, Anmeldebildschirm von Mint | [`zz_kintsugios-look.gschema.override`](data/schemas/zz_kintsugios-look.gschema.override) |

Die Voreinstellungen gelten nur, wo ein Benutzer nichts anderes gewählt hat. `zz_` sorgt dafür, dass
sie nach denen von Mint gelesen werden.

Die eigenen Icons liegen unter den Namen von Mints Icons im MacTahoe-Theme. So gewinnen sie, ohne eine
Datei eines anderen Pakets zu ändern. Cutefishs eigene Programme zeigen Cutefishs Icons: Das Theme
verlinkt sie, sonst legt der Desktop eine weiße Platte darunter.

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
