# kintsugios-look

What KintsugiOS looks like: theme, icons, pointer, wallpaper, boot screen and the defaults of new
users. The model is macOS Tahoe; **Apple's artwork is not included**.

This branch is the edition for Cinnamon. The one for the Cutefish desktop is the branch `cutefish`.

| Part | Where |
|---|---|
| MacTahoe theme and icons, WhiteSur pointers | [`tools/make-theme.sh`](tools/make-theme.sh) downloads them when building, pinned to a commit and checked by sha256, and removes the icons that imitate Apple's |
| Own icons, wallpaper, boot screen | [`data/`](data), drawn by [`tools/generate.py`](tools/generate.py): run it by hand after a change and commit the results |
| Menu bar, dock, font, window buttons | [`zz_kintsugios-desktop.gschema.override`](data/schemas/zz_kintsugios-desktop.gschema.override) |
| Wallpaper, Mint's login screen | [`zz_kintsugios-look.gschema.override`](data/schemas/zz_kintsugios-look.gschema.override) |

The defaults only apply where a user has not chosen anything else. `zz_` makes sure that they are read
after Mint's.

The own icons are in the MacTahoe theme under the names of Mint's icons. So they win without changing a
file of another package.

## Build

```sh
tools/build-deb.sh          # into build/, needs the internet
```

The list `APPLE_LOOKALIKES` and the commit of the icon theme must match
[mac-extras](https://github.com/kintsugios/mac-extras), which brings back exactly these icons on request.

## Licenses

Our own part: BSD-3-Clause. MacTahoe-gtk-theme: MIT. MacTahoe-icon-theme and WhiteSur-cursors: GPL-3.0.
Those three are by [vinceliuice](https://github.com/vinceliuice); their license texts are in the package.
