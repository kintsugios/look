#!/bin/bash
# make-theme.sh <directory>: put the MacTahoe theme and icons and the WhiteSur cursors into
# <directory>/usr/share, changed for KintsugiOS. debian/rules runs it.
#
# They come from vinceliuice's repositories, pinned by commit and checksum: MacTahoe GTK,
# Cinnamon and window theme (MIT), MacTahoe icons (GPL-3.0), WhiteSur cursors (GPL-3.0).
# Their wallpapers are left out.
set -euo pipefail

SOURCES=(  # repository commit sha256 of GitHub's archive
  "MacTahoe-gtk-theme 0aa2a2ba1e07277a49dae9a3b90881c899d2afbe 53842037acac3cde6fed384e54878d8cc2aef2d7662287639ba1bbabdf454bb8"   # tag 2026-09-10
  "MacTahoe-icon-theme 839848b9a8a38a92a6936e30c4abe35cc6f2546d 00cb36a3883e40687ade9f57a0c1dd3e14fda84b73efc69aa86e2be67f32ab0a"  # tag 2026-09-10
  "WhiteSur-cursors e190baf618ed95ee217d2fd45589bd309b37672b 35c817c2c26bc4d2c06801cfe6c924a068ad771d3846c5203b04d1c893dd5664"
)
DATA=$(cd "$(dirname "$0")/../data" && pwd)
mkdir -p "$1/usr/share/themes" "$1/usr/share/icons" "$1/usr/share/doc/kintsugios-look"
SHARE=$(cd "$1/usr/share" && pwd)
SRC=$(mktemp -d)
trap 'rm -rf "${SRC}"' EXIT

for source in "${SOURCES[@]}"; do
  read -r repo commit sha256 <<<"${source}"
  curl -fsSL --retry 3 -o "${SRC}/${repo}.tar.gz" "https://codeload.github.com/vinceliuice/${repo}/tar.gz/${commit}"
  echo "${sha256}  ${SRC}/${repo}.tar.gz" | sha256sum -c --quiet -
  mkdir "${SRC}/${repo}"
  tar -xzf "${SRC}/${repo}.tar.gz" -C "${SRC}/${repo}" --strip-components=1
done

# The theme from its prebuilt release archives: its install.sh installs
# packages, needs sassc and may even set the clock, which has no place in a build.
for variant in Dark Light Dark-solid Light-solid; do
  theme=${SHARE}/themes/MacTahoe-${variant}
  tar -xJf "${SRC}/MacTahoe-gtk-theme/release/MacTahoe-${variant}.tar.xz" -C "${SHARE}/themes" --no-same-owner
  # Only what Cinnamon uses; the GNOME Shell part carries an Apple logo
  rm -rf "${theme}"/{gnome-shell,plank,unity,xfwm4,labwc}
  sed -i -e 's/^IconTheme=.*/IconTheme=MacTahoe-dark/' -e 's/^CursorTheme=.*/CursorTheme=WhiteSur-cursors/' \
    "${theme}/index.theme"
  for file in cinnamon/cinnamon.css gtk-3.0/gtk.css gtk-4.0/gtk.css metacity-1/metacity-theme-3.xml; do
    [ -f "${theme}/${file}" ] || { echo >&2 "Missing in MacTahoe-${variant}: ${file}"; exit 1; }
  done
done

# The icon theme's install.sh only copies files and builds the light and dark
# variants as links into the base theme
(cd "${SRC}/MacTahoe-icon-theme" && bash ./install.sh -d "${SHARE}/icons" >/dev/null </dev/null)
# Icons that copy Apple's own: the Apple logo (start-here, folder-apple) and
# the app icons of Finder (file-manager), App Store (softwarecenter,
# system-software-install), Photos (shotwell), Safari, System Settings
# (preferences, preferences-system, application-default-icon), Calculator
# (calc), Disk Utility (gnome-disks) and the iMac (computer), both with the
# Apple logo, QuickTime Player (smplayer), Safari again (web-browser), Mail
# (internet-mail), Maps (gnome-maps), Preview (eog) and Activity Monitor
# (utilities-system-monitor). Without them, Cutefish
# and Mint-Y, which the theme then inherits from, give their icons and logo.
# kintsugios-mac-extras has the same list.
APPLE_LOOKALIKES=(start-here start-here-symbolic folder-apple folder-apple-symbolic file-manager
  softwarecenter system-software-install shotwell safari preferences preferences-system
  application-default-icon calc gnome-disks computer smplayer web-browser internet-mail gnome-maps eog
  utilities-system-monitor)
THEMES=("${SHARE}/icons/MacTahoe" "${SHARE}/icons/MacTahoe-light" "${SHARE}/icons/MacTahoe-dark")
for theme in "${THEMES[@]}"; do
  for name in "${APPLE_LOOKALIKES[@]}"; do
    find "${theme}" -name "${name}.svg" ! -type l -delete
  done
  # A symbolic icon that points to a coloured one comes out as a black square
  find "${theme}" -path '*/apps*/scalable/mark-location-symbolic.svg' -delete
  # Everything that pointed to them, also through other links. The light and
  # dark variants link into the base theme, so this runs after it.
  find "${theme}" -xtype l -delete
  sed -i 's/^Inherits=.*/Inherits=Cutefish,Mint-Y,Adwaita,hicolor/' "${theme}/index.theme"
done
for name in "${APPLE_LOOKALIKES[@]}" nemo mintinstall; do
  if find -L "${THEMES[@]}" -path '*/apps*' -name "${name}.svg" -print -quit | grep -q .; then
    echo >&2 "An icon that copies Apple's is left in the MacTahoe icons: ${name}"
    exit 1
  fi
done

# Cutefish's desktop puts a white plate under every app icon that the chosen theme does not have
# itself, so inheriting is not enough for its own programs. office-calendar is Cutefish's because
# it shows today's date. Where Cutefish is not installed the links lead nowhere, the icon cache
# leaves them out and Mint-Y's icons are used.
CUTEFISH_ICONS=(cutefish-application-plate system-file-manager preferences-system cutefish-clock
  accessories-calculator cutefish-overview cutefish-preview gnome-disks office-calendar
  multimedia-video-player cutefish-music cutefish-voice-memos utilities-system-monitor)

# Our icons. Under the names of Mint's icons they win over Mint's own without
# changing a file of a package: the logo of the global menu, the installer, the
# Software Manager and Sidra ("Music").
for theme in "${THEMES[@]}"; do
  install -m 644 "${DATA}/icons/kintsugios-logo-symbolic.svg" "${theme}/apps/symbolic/linuxmint-logo-ring-symbolic.svg"
  install -m 644 "${DATA}/icons/kintsugios-installer.svg" "${theme}/apps/scalable/live-installer.svg"
  install -m 644 "${DATA}/icons/kintsugios-software.svg" "${theme}/apps/scalable/mintinstall.svg"
  install -m 644 "${DATA}/icons/kintsugios-music.svg" "${theme}/apps/scalable/sidra.svg"
  for name in "${CUTEFISH_ICONS[@]}"; do
    ln -sf "/usr/share/icons/Cutefish/apps/scalable/${name}.svg" "${theme}/apps/scalable/${name}.svg"
  done
  # The package's trigger makes the cache on the installed system
  rm -f "${theme}/icon-theme.cache"
done

# For the menu bar of Cutefish, whatever icon theme is chosen
install -D -m 644 "${DATA}/icons/kintsugios-logo-symbolic.svg" \
  "${SHARE}/icons/hicolor/scalable/apps/kintsugios-logo-symbolic.svg"

cp -r "${SRC}/WhiteSur-cursors/dist" "${SHARE}/icons/WhiteSur-cursors"
[ -d "${SHARE}/icons/WhiteSur-cursors/cursors" ] || { echo >&2 "The WhiteSur cursors are missing"; exit 1; }

install -m 644 "${SRC}/MacTahoe-gtk-theme/COPYING" "${SHARE}/doc/kintsugios-look/MacTahoe-gtk-theme.LICENSE"
install -m 644 "${SRC}/MacTahoe-icon-theme/COPYING" "${SHARE}/doc/kintsugios-look/MacTahoe-icon-theme.LICENSE"
install -m 644 "${SRC}/WhiteSur-cursors/LICENSE" "${SHARE}/doc/kintsugios-look/WhiteSur-cursors.LICENSE"
