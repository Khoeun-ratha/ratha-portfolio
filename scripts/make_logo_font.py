"""Build assets/fonts/TechLogos.ttf (run from the project root):

    python scripts/make_logo_font.py

1. Subsets Simple Icons (CC0, from the simple_icons pub package cache) to
   the logos the site uses (CODEPOINTS below), ~10 KB instead of 1.3 MB.
2. Adds a LinkedIn mark at U+E000 drawn here, because Simple Icons no
   longer ships LinkedIn.

To add a logo: find its codepoint in simple_icons' icon_data.g.dart, add it
to CODEPOINTS, re-run, then add the IconData + color in
lib/widgets/tech_icon.dart.
"""
import glob
import math
import os
import subprocess
import sys

from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont

OUT = 'assets/fonts/TechLogos.ttf'
LINKEDIN = 0xE000

CODEPOINTS = [
    0xEA81, 0xEB85, 0xECA0, 0xECBA, 0xED16, 0xEDB8, 0xEDD7, 0xEDF4, 0xEE4D,
    0xEE55, 0xEE5E, 0xEEAB, 0xEEB3, 0xEF48, 0xEFC1, 0xEFDE, 0xF05A, 0xF18E,
    0xF1DB, 0xF239, 0xF2BA, 0xF2CE, 0xF35C, 0xF56E, 0xF62A, 0xF697, 0xF6B2,
    0xEDA7,  # facebook
    0xF58E,  # telegram
    0xEA7E,  # android
    0xEAC3,  # apple
    0xEABE,  # app store
]


def source_font():
    pattern = os.path.expanduser(
        '~/AppData/Local/Pub/Cache/hosted/pub.dev/simple_icons-*/fonts/SimpleIcons.ttf')
    found = sorted(glob.glob(pattern))
    if not found:
        sys.exit('SimpleIcons.ttf not found: run `flutter pub add simple_icons` once, '
                 'then `flutter pub remove simple_icons`.')
    return found[-1]


# --- LinkedIn mark on a 24x24 grid (y down), scaled to 1200 units (y up) ---
S = 50


def pt(x, y):
    return (round(x * S), round((24 - y) * S))


def area(points):
    a = 0
    for i in range(len(points)):
        x1, y1, _ = points[i]
        x2, y2, _ = points[(i + 1) % len(points)]
        a += x1 * y2 - x2 * y1
    return a / 2


def draw(pen, points, clockwise):
    """points: [(x, y, on_curve)], first point on-curve. TrueType wants
    outer contours clockwise and holes counter-clockwise."""
    if (area(points) < 0) != clockwise:
        points = [points[0]] + points[1:][::-1]
    pen.moveTo(points[0][:2])
    i = 1
    while i < len(points):
        x, y, on = points[i]
        if on:
            pen.lineTo((x, y))
            i += 1
        else:
            nxt = points[(i + 1) % len(points)]
            pen.qCurveTo((x, y), nxt[:2])
            i += 2
    pen.closePath()


def P(path):
    return [(*pt(x, y), on) for x, y, on in path]


def rounded_square(r=2.2):
    a, b = 0, 24
    return P([
        (a + r, a, True), (b - r, a, True), (b, a, False), (b, a + r, True),
        (b, b - r, True), (b, b, False), (b - r, b, True),
        (a + r, b, True), (a, b, False), (a, b - r, True),
        (a, a + r, True), (a, a, False),
    ])


def circle(cx, cy, r, n=8):
    pts = []
    k = r / math.cos(math.pi / n)
    for i in range(n):
        a = 2 * math.pi * i / n
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a), True))
        b = a + math.pi / n
        pts.append((cx + k * math.cos(b), cy + k * math.sin(b), False))
    return P(pts)


def rect(x0, y0, x1, y1):
    return P([(x0, y0, True), (x1, y0, True), (x1, y1, True), (x0, y1, True)])


def letter_n():
    return P([
        (9.0, 20.45, True), (9.0, 9.0, True), (12.3, 9.0, True), (12.3, 10.5, True),
        (13.4, 8.7, False), (16.3, 8.7, True), (20.45, 8.7, False), (20.45, 13.4, True),
        (20.45, 20.45, True), (17.0, 20.45, True), (17.0, 14.3, True),
        (17.0, 11.9, False), (15.1, 11.9, True), (12.4, 11.9, False), (12.4, 14.6, True),
        (12.4, 20.45, True),
    ])


def linkedin_glyph(glyph_set):
    pen = TTGlyphPen(glyph_set)
    draw(pen, rounded_square(), clockwise=True)
    draw(pen, circle(5.34, 5.43, 2.06), clockwise=False)
    draw(pen, rect(3.56, 9.0, 7.12, 20.45), clockwise=False)
    draw(pen, letter_n(), clockwise=False)
    return pen.glyph()


def main():
    unicodes = ','.join(f'U+{c:04X}' for c in CODEPOINTS)
    subprocess.run([sys.executable, '-m', 'fontTools.subset', source_font(),
                    f'--unicodes={unicodes}', f'--output-file={OUT}',
                    '--no-hinting', '--desubroutinize'], check=True)
    font = TTFont(OUT)
    name = 'linkedin'
    glyf = font['glyf']
    glyf[name] = linkedin_glyph(font.getGlyphSet())  # also appends to glyphOrder
    font.setGlyphOrder(list(glyf.glyphOrder))
    font['hmtx'][name] = (1200, 0)
    for table in font['cmap'].tables:
        if table.isUnicode():
            table.cmap[LINKEDIN] = name
    font['maxp'].numGlyphs = len(font.getGlyphOrder())
    font.save(OUT)
    print(OUT, os.path.getsize(OUT) // 1024, 'KB,', len(font.getBestCmap()), 'logos')


if __name__ == '__main__':
    main()
