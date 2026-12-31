#!/usr/bin/env python3
"""Draw the KintsugiOS look: wallpaper, logo, icons and boot screen.

Run by hand after a change and commit the results:  python3 tools/generate.py
Needs Pillow and Chromium. The reference is macOS Tahoe, but everything is
drawn here: no Apple graphics.
"""
import math
import os
import subprocess
import tempfile

from PIL import Image

HERE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "data")
# The K, broken in two, in a 200 x 200 box
K = '<path d="M40 40h32v120H40z"/><path d="M164.500 57.800 136.300 100l28.200 42.200-23.300 15.600L102.600 100l38.600-57.800z"/>'


def svg(w, h, body, box=None):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" '
            f'viewBox="{box or f"0 0 {w} {h}"}">{body}</svg>\n')


def save(path, text):
    with open(os.path.join(HERE, path), "w", encoding="utf-8") as f:
        f.write(text)
    return os.path.join(HERE, path)


def render(text, w, h):
    # In the home directory: Chromium as a snap can't read /tmp
    with tempfile.TemporaryDirectory(dir=os.path.expanduser("~")) as tmp:
        page, png = os.path.join(tmp, "a.html"), os.path.join(tmp, "a.png")
        with open(page, "w", encoding="utf-8") as f:
            f.write(f'<body style="margin:0;background:transparent">{text}')
        subprocess.run(["chromium", "--headless", "--no-sandbox", "--disable-gpu", "--hide-scrollbars",
                        "--default-background-color=00000000", f"--window-size={w},{h}",
                        f"--screenshot={png}", "file://" + page], check=True, capture_output=True)
        with Image.open(png) as image:
            return image.convert("RGBA")


def tile(start, end, glyph):
    """An app icon: a rounded tile with a glyph."""
    return svg(256, 256, f'''<defs><linearGradient id="a" x1=".3" y1="0" x2=".7" y2="1"><stop stop-color="{start}"/>\
<stop offset="1" stop-color="{end}"/></linearGradient></defs><rect x="20" y="24" width="216" height="216" rx="52" \
fill="#000" opacity=".18"/><rect x="20" y="20" width="216" height="216" rx="52" fill="url(#a)"/><rect x="21.500" y="21.500" \
width="213" height="213" rx="50.500" fill="none" stroke="#fff" stroke-opacity=".45" stroke-width="3"/>{glyph}''')


def wallpaper(w=2560, h=1600):
    def wave(y, a, phase, freq, a2):
        pts = []
        for i in range(61):
            u = i / 60
            pts.append((-100 + (w + 200) * u, y - 270 + a * math.sin(2 * math.pi * freq * u + phase)
                        + a2 * math.sin(4.2 * math.pi * freq * u + phase * 1.7)))
        return pts

    def points(pts):
        return " ".join(f"{x:.0f},{y:.0f}" for x, y in pts)

    bands = [(560, 250, .3, .75, 30, "#8fd0ff", "#1f6fe8", .55), (820, 230, 1.0, .8, 40, "#4aa3ff", "#0b49c9", .62),
             (1050, 240, 1.7, .75, 36, "#2f86ff", "#0a2f9e", .7), (1290, 200, 2.3, .8, 30, "#1c5fe0", "#071f70", .8),
             (1500, 170, 2.9, .7, 20, "#123fae", "#040f3d", .9)]
    out = ('<defs><linearGradient id="bg" x1="0" y1="0" x2=".35" y2="1"><stop stop-color="#d6efff"/><stop offset=".35" '
           'stop-color="#7cc0fb"/><stop offset="1" stop-color="#0b2f8f"/></linearGradient><filter id="b" x="-20%" y="-20%" '
           'width="140%" height="140%"><feGaussianBlur stdDeviation="46"/></filter><filter id="e"><feGaussianBlur '
           'stdDeviation="2.2"/></filter>')
    for i, b in enumerate(bands):
        out += (f'<linearGradient id="g{i}" x2="1" y2=".5"><stop stop-color="{b[5]}"/><stop offset=".55" '
                f'stop-color="{b[6]}"/><stop offset="1" stop-color="{b[5]}"/></linearGradient>')
    out += '</defs><rect width="100%" height="100%" fill="url(#bg)"/>'
    for i, b in enumerate(bands):
        edge = wave(*b[:5])
        area = points(edge + [(w + 100, h + 200), (-100, h + 200)])
        out += (f'<polygon points="{area}" fill="#03124a" opacity=".34" filter="url(#b)" transform="translate(0,-14)"/>'
                f'<polygon points="{area}" fill="url(#g{i})" opacity="{b[7]}"/>'
                f'<polyline points="{points(edge)}" fill="none" stroke="#fff" stroke-width="5" opacity=".5" filter="url(#e)"/>'
                f'<polyline points="{points([(x, y + 26) for x, y in edge])}" fill="none" stroke="#cfe9ff" '
                'stroke-width="34" opacity=".16" filter="url(#b)"/>')
    return out


def main():
    # The size of the panel icon; GTK recolours symbolic icons
    save("icons/kintsugios-logo-symbolic.svg", svg(16, 16, f'<g fill="#bebebe">{K}</g>', "20 20 164 160"))
    white = f'<g fill="#fff" transform="translate(62 66) scale(.63)">{K}</g>'
    save("icons/kintsugios-installer.svg", tile("#5ab8ff", "#0b49c9", white))
    # Software: a shopping bag
    bag = ('<path d="M78 104h100l10 84a12 12 0 0 1-12 13H80a12 12 0 0 1-12-13z" fill="#fff"/><path d="M100 122V94a28 28 0 0 1 56 '
           '0v28" fill="none" stroke="#fff" stroke-width="11" stroke-linecap="round"/><path d="M128 134v42M107 155h42" '
           'stroke="#0a6cf0" stroke-width="11" stroke-linecap="round"/>')
    save("icons/kintsugios-software.svg", tile("#4cc2ff", "#0a5fe8", bag))
    # Music (Sidra): a single note, in violet to stay clear of Apple's red icon
    note = ('<ellipse cx="106" cy="174" rx="25" ry="20" transform="rotate(-18 106 174)" fill="#fff"/><path d="M125 170V72c8 26 '
            '44 28 44 66" fill="none" stroke="#fff" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>')
    save("icons/kintsugios-music.svg", tile("#b794ff", "#5636d6", note))
    boot = "plymouth/kintsugios/"
    render(svg(160, 160, f'<g fill="#fff">{K}</g>', "20 20 164 160"), 160, 160).save(os.path.join(HERE, boot, "logo.png"))
    render(svg(192, 192, '<circle cx="96" cy="96" r="96" fill="#636366"/>'), 192, 192).save(os.path.join(HERE, boot, "circle.png"))
    # The password prompt, drawn at twice its size for Retina displays
    render(svg(440, 72, '<rect x="1" y="1" width="438" height="70" rx="35" fill="#fff" fill-opacity=".14" '
               'stroke="#fff" stroke-opacity=".28" stroke-width="2"/>'), 440, 72).save(os.path.join(HERE, boot, "field.png"))
    render(svg(14, 14, '<circle cx="7" cy="7" r="7" fill="#fff"/>'), 14, 14).save(os.path.join(HERE, boot, "dot.png"))
    for name, colour in (("bar-background", "#3a3a3c"), ("bar", "#ffffff")):
        render(svg(230, 6, f'<rect width="230" height="6" rx="3" fill="{colour}"/>'), 230, 6).save(
            os.path.join(HERE, boot, name + ".png"))

    size = (3840, 2400)
    render(svg(*size, wallpaper(), "0 0 2560 1600"), *size).convert("RGB").save(
        os.path.join(HERE, "kintsugios-glass.jpg"), quality=93, optimize=True)


if __name__ == "__main__":
    main()
