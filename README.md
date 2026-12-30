# kintsugios-look

What KintsugiOS looks like: theme, icons, pointer, wallpaper, boot screen and the defaults of new
users. The model is macOS Tahoe; **Apple's artwork is not included**.

| Package | Contents |
|---|---|
| `kintsugios-look` | theme, icons, pointer and wallpaper, and for the Cutefish desktop the look and the defaults. Needs no Cinnamon |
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
| MacTahoe theme and icons, WhiteSur pointers | [`tools/make-theme.sh`](tools/make-theme.sh) downloads them when building, pinned to a commit and checked by sha256, and removes the icons that imitate Apple's |
| Own icons, wallpaper, boot screen | [`data/`](data), drawn by [`tools/generate.py`](tools/generate.py): run it by hand after a change and commit the results |
| Cutefish: glass of the dock, menus and control center | [`look.json`](data/cutefish/looks/kintsugios/tahoe/look.json), rules in [cutefishos/looks](https://github.com/cutefishos/looks) |
| Cutefish: defaults of new users | [`data/cutefish/skel`](data/cutefish/skel/.config/cutefish); the same values are in [`bin/kintsugios-look`](bin/kintsugios-look) |
| Cinnamon: menu bar, dock, font, window buttons | [`zz_kintsugios-desktop.gschema.override`](data/schemas/zz_kintsugios-desktop.gschema.override) |
| Cinnamon: wallpaper, Mint's login screen | [`zz_kintsugios-look.gschema.override`](data/schemas/zz_kintsugios-look.gschema.override) |

The defaults only apply where a user has not chosen anything else. `zz_` makes sure that they are read
after Mint's.

The own icons are in the MacTahoe theme under the names of Mint's icons. So they win without changing a
file of another package. Cutefish's own programs show Cutefish's icons: the theme links to them,
otherwise the desktop puts a white plate behind them.

## Build

```sh
tools/build-deb.sh          # into build/, needs the internet
```

The list `APPLE_LOOKALIKES` and the commit of the icon theme must match
[mac-extras](https://github.com/kintsugios/mac-extras), which brings back exactly these icons on request.

## Licenses

Our own part: BSD-3-Clause. MacTahoe-gtk-theme: MIT. MacTahoe-icon-theme and WhiteSur-cursors: GPL-3.0.
Those three are by [vinceliuice](https://github.com/vinceliuice); their license texts are in the package.
