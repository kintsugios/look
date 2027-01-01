#!/bin/bash
# make-theme.sh <directory>: put the WhiteSur cursors and KintsugiOS's own icons into
# <directory>/usr/share. debian/rules runs it.
#
# The cursors come from vinceliuice's repository (GPL-3.0), pinned by commit and checksum.
# Everything else a user sees is Cutefish's: KintsugiOS ships no artwork that copies Apple's.
# Who wants that installs kintsugios-mac-extras, which fetches it for the computer it runs on.
set -euo pipefail

COMMIT=e190baf618ed95ee217d2fd45589bd309b37672b
SHA256=35c817c2c26bc4d2c06801cfe6c924a068ad771d3846c5203b04d1c893dd5664   # of GitHub's archive
DATA=$(cd "$(dirname "$0")/../data" && pwd)
mkdir -p "$1/usr/share/icons" "$1/usr/share/doc/kintsugios-look"
SHARE=$(cd "$1/usr/share" && pwd)
SRC=$(mktemp -d)
trap 'rm -rf "${SRC}"' EXIT

curl -fsSL --retry 3 -o "${SRC}/cursors.tar.gz" \
  "https://codeload.github.com/vinceliuice/WhiteSur-cursors/tar.gz/${COMMIT}"
echo "${SHA256}  ${SRC}/cursors.tar.gz" | sha256sum -c --quiet -
tar -xzf "${SRC}/cursors.tar.gz" -C "${SRC}" --strip-components=1
cp -r "${SRC}/dist" "${SHARE}/icons/WhiteSur-cursors"
[ -d "${SHARE}/icons/WhiteSur-cursors/cursors" ] || { echo >&2 "The WhiteSur cursors are missing"; exit 1; }
install -m 644 "${SRC}/LICENSE" "${SHARE}/doc/kintsugios-look/WhiteSur-cursors.LICENSE"

# Our icons for programs that Cutefish's icon theme has none for: the installer, the
# Software Manager and Sidra ("Music"). In that theme, as the desktop puts a white plate
# behind every app icon that the chosen theme does not have itself.
install -D -m 644 "${DATA}/icons/kintsugios-installer.svg" "${SHARE}/icons/Cutefish/apps/scalable/live-installer.svg"
install -D -m 644 "${DATA}/icons/kintsugios-software.svg" "${SHARE}/icons/Cutefish/apps/scalable/mintinstall.svg"
install -D -m 644 "${DATA}/icons/kintsugios-music.svg" "${SHARE}/icons/Cutefish/apps/scalable/sidra.svg"

# For the menu bar of Cutefish, whatever icon theme is chosen
install -D -m 644 "${DATA}/icons/kintsugios-logo-symbolic.svg" \
  "${SHARE}/icons/hicolor/scalable/apps/kintsugios-logo-symbolic.svg"
