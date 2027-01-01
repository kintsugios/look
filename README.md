# kintsugios-look

What KintsugiOS looks like: icons, pointer, wallpaper, boot screen and the defaults of new users. The
| zsh: defaults of new users | [`data/skel/.zshrc`](data/skel/.zshrc), with the prompt of a Mac |
model is macOS Tahoe; **neither Apple's artwork nor copies of it are included**. Icons and the look of
GTK programs are Cutefish's. Who wants the original look installs
[mac-extras](https://github.com/kintsugios/mac-extras).

| Package | Contents |
|---|---|
| `kintsugios-look` | own icons, pointer and wallpaper, and for the Cutefish desktop the look and the defaults. Needs no Cinnamon |
| `kintsugios-boot-screen` | boot screen (Plymouth), comes along as a recommendation |
| `kintsugios-look-cinnamon` | defaults for Cinnamon and Mint's login screen |

The packages are in the ISO of KintsugiOS and in its [apt repository](https://github.com/kintsugios/apt).

## Switch the look on

New users get it by themselves. If you already have an account, run this in the Cutefish desktop you
are logged in to, without `sudo`:

```sh
kintsugios-look apply           # switch it on, works at once
kintsugios-look apply --force   # also change values you chose yourself
kintsugios-look reset           # bring the previous values back
```

`apply` only changes what is still at Cutefish's default, and says what it leaves alone. It never
changes the programs pinned to the dock. Run `reset` before you remove the package.

## What is where

| Part | Where |
|---|---|
| WhiteSur pointers | [`tools/make-theme.sh`](tools/make-theme.sh) downloads them when building, pinned to a commit and checked by sha256 |
| Own icons, wallpaper, boot screen | [`data/`](data), drawn by [`tools/generate.py`](tools/generate.py): run it by hand after a change and commit the results |
| Cutefish: glass of the dock, menus and control center | [`look.json`](data/cutefish/looks/kintsugios/tahoe/look.json), rules in [cutefishos/looks](https://github.com/cutefishos/looks) |
| Cutefish: defaults of new users | [`data/cutefish/skel`](data/cutefish/skel/.config/cutefish); the same values are in [`bin/kintsugios-look`](bin/kintsugios-look) |
| `/Users` and `/Users/Shared` as on a Mac: a link to `/home` and a folder for all users in it | [`kintsugios-look.tmpfiles`](debian/kintsugios-look.tmpfiles). `/home` stays the real place |
| apt: Cutefish only from KintsugiOS's source | [`kintsugios.pref`](data/apt/kintsugios.pref) |
| Cinnamon: menu bar, dock, font, window buttons | [`zz_kintsugios-desktop.gschema.override`](data/schemas/zz_kintsugios-desktop.gschema.override) |
| Cinnamon: wallpaper, Mint's login screen | [`zz_kintsugios-look.gschema.override`](data/schemas/zz_kintsugios-look.gschema.override) |

The defaults only apply where a user has not chosen anything else. `zz_` makes sure that they are read
after Mint's.

The own icons are added to Cutefish's icon theme under the names of Mint's icons, for programs it has
none for. Elsewhere the desktop would put a white plate behind them.

## Build

```sh
tools/build-deb.sh          # into build/, needs the internet
```

## Licenses

Our own part: BSD-3-Clause. WhiteSur-cursors: GPL-3.0, by [vinceliuice](https://github.com/vinceliuice);
the license text is in the package.
