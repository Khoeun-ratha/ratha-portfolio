"""Project showcase images for the details dialog (run from the project root):

    python scripts/make_showcase.py <desktop.png> <mobile.png> <domain> <#color1> <#color2> <out.jpg> [--store]

--store: the phone image is an App Store screenshot that already has a
status bar (otherwise one is drawn above the page).

Puts a desktop screenshot in a browser window and a phone screenshot in a
phone frame, on a gradient in the project's colors. 1600x900 (16:9, the
dialog's screenshot ratio). Screenshots: scripts/screenshot.mjs.
"""
import sys

import numpy as np

from PIL import Image, ImageDraw, ImageFilter, ImageFont

W, H = 1600, 900
SS = 2  # supersample for smooth edges
FONT = 'C:/Windows/Fonts/segoeui.ttf'
FONT_B = 'C:/Windows/Fonts/seguisb.ttf'


def hex_rgb(h):
    h = h.lstrip('#')
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def lerp(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def background(c1, c2):
    w, h = W * SS, H * SS
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    t = (xx / w * 0.65 + yy / h * 0.35)[..., None]
    arr = np.array(c1, np.float32) * (1 - t) + np.array(c2, np.float32) * t
    img = Image.fromarray(arr.clip(0, 255).astype(np.uint8), 'RGB')
    glow = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    g = ImageDraw.Draw(glow)
    light = lerp(c1, (255, 255, 255), 0.35)
    g.ellipse((-w * 0.15, -h * 0.4, w * 0.55, h * 0.6), fill=light + (90,))
    g.ellipse((w * 0.6, h * 0.45, w * 1.2, h * 1.4), fill=(0, 0, 0, 70))
    img = Image.alpha_composite(img.convert('RGBA'), glow.filter(ImageFilter.GaussianBlur(120 * SS)))
    d = ImageDraw.Draw(img)
    for y in range(24 * SS, h, 30 * SS):
        for x in range(24 * SS, w, 30 * SS):
            d.ellipse((x - SS, y - SS, x + SS, y + SS), fill=(255, 255, 255, 26))
    return img


def shadow(canvas, box, radius, blur=40, offset=24, alpha=120):
    x0, y0, x1, y1 = box
    sh = Image.new('RGBA', canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(sh).rounded_rectangle(
        (x0, y0 + offset * SS, x1, y1 + offset * SS), radius, fill=(0, 0, 0, alpha))
    return Image.alpha_composite(canvas, sh.filter(ImageFilter.GaussianBlur(blur * SS)))


def rounded_paste(canvas, img, xy, radius):
    mask = Image.new('L', img.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, img.width - 1, img.height - 1), radius, fill=255)
    canvas.paste(img, xy, mask)


def browser(canvas, shot, domain, box):
    x0, y0, x1, y1 = [v * SS for v in box]
    bar = 44 * SS
    r = 16 * SS
    canvas = shadow(canvas, (x0, y0, x1, y1), r)
    frame = Image.new('RGBA', (x1 - x0, y1 - y0), (0, 0, 0, 0))
    d = ImageDraw.Draw(frame)
    d.rounded_rectangle((0, 0, frame.width - 1, frame.height - 1), r, fill=(30, 33, 41, 255))
    for i, c in enumerate([(255, 95, 87), (254, 188, 46), (40, 200, 64)]):
        cx, cy = (22 + i * 20) * SS, bar // 2
        d.ellipse((cx - 6 * SS, cy - 6 * SS, cx + 6 * SS, cy + 6 * SS), fill=c)
    uw = min(420 * SS, frame.width - 200 * SS)
    ux = (frame.width - uw) // 2
    d.rounded_rectangle((ux, 10 * SS, ux + uw, bar - 10 * SS), 12 * SS, fill=(48, 52, 63))
    font = ImageFont.truetype(FONT, 14 * SS)
    tb = d.textbbox((0, 0), domain, font=font)
    d.text((ux + (uw - (tb[2] - tb[0])) / 2, bar / 2 - (tb[3] - tb[1]) / 2 - tb[1]),
           domain, font=font, fill=(214, 219, 228))
    screen_w, screen_h = frame.width, frame.height - bar
    s = shot.convert('RGB')
    s = s.resize((screen_w, round(s.height * screen_w / s.width)), Image.LANCZOS)
    s = s.crop((0, 0, screen_w, min(screen_h, s.height)))
    frame.paste(s, (0, bar))
    mask = Image.new('L', frame.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, frame.width - 1, frame.height - 1), r, fill=255)
    canvas.paste(frame, (x0, y0), mask)
    ImageDraw.Draw(canvas).rounded_rectangle((x0, y0, x1, y1), r, outline=(255, 255, 255, 40), width=SS)
    return canvas


def phone(canvas, shot, box, own_status_bar=False):
    x0, y0, x1, y1 = [v * SS for v in box]
    r = 46 * SS
    bez = 11 * SS
    canvas = shadow(canvas, (x0, y0, x1, y1), r, blur=36, offset=26, alpha=150)
    d = ImageDraw.Draw(canvas)
    d.rounded_rectangle((x0, y0, x1, y1), r, fill=(12, 13, 16))
    d.rounded_rectangle((x0, y0, x1, y1), r, outline=(80, 84, 94), width=2 * SS)
    sw, sh = x1 - x0 - 2 * bez, y1 - y0 - 2 * bez
    s = shot.convert('RGB')
    s = s.resize((sw, round(s.height * sw / s.width)), Image.LANCZOS)
    if own_status_bar:  # app store screenshots already have one
        screen = s.crop((0, 0, sw, min(sh, s.height)))
        rounded_paste(canvas, screen, (x0 + bez, y0 + bez), r - bez)
        return canvas
    # status bar (time, signal, battery) above the page, like a real phone
    bar = 44 * SS
    top = s.getpixel((sw // 2, 2))
    light = sum(top) / 3 > 140
    ink = (20, 20, 24) if light else (245, 246, 250)
    screen = Image.new('RGB', (sw, sh), top)
    screen.paste(s.crop((0, 0, sw, sh - bar)), (0, bar))
    sd = ImageDraw.Draw(screen)
    sd.text((30 * SS, 12 * SS), '9:41', font=ImageFont.truetype(FONT_B, 15 * SS), fill=ink)
    bx = sw - 34 * SS
    sd.rounded_rectangle((bx, 16 * SS, bx + 22 * SS, 27 * SS), 3 * SS, outline=ink, width=SS)
    sd.rectangle((bx + 2 * SS, 18 * SS, bx + 17 * SS, 25 * SS), fill=ink)
    for i in range(4):
        hx = bx - 32 * SS + i * 5 * SS
        sd.rectangle((hx, 27 * SS - (i + 1) * 3 * SS, hx + 3 * SS, 27 * SS), fill=ink)
    rounded_paste(canvas, screen, (x0 + bez, y0 + bez), r - bez)
    # dynamic island
    iw, ih = 92 * SS, 26 * SS
    cx = (x0 + x1) // 2
    d.rounded_rectangle((cx - iw // 2, y0 + bez + 10 * SS, cx + iw // 2, y0 + bez + 10 * SS + ih),
                        ih // 2, fill=(0, 0, 0))
    return canvas


def main(desktop, mobile, domain, c1, c2, out, mode=''):
    img = background(hex_rgb(c1), hex_rgb(c2))
    img = browser(img, Image.open(desktop), domain, (70, 80, 1250, 820))
    ph_w = 300
    ph_h = round(ph_w * 2.08)
    img = phone(img, Image.open(mobile), (1250 - 30, 900 - ph_h - 50, 1250 - 30 + ph_w, 900 - 50),
                own_status_bar=mode == '--store')
    img = img.convert('RGB').resize((W, H), Image.LANCZOS)
    img.save(out, quality=86, optimize=True, progressive=True)
    print(out, img.size)


def app_promo(logo, phones, title, subtitle, tags, c1, c2, out):
    """Mobile-only projects: logo + text on the left, two phones right."""
    img = background(hex_rgb(c1), hex_rgb(c2))
    # phones (back one first)
    ph_w, ph_h = 300, 624
    img = phone(img, Image.open(phones[1]), (1210, 150, 1210 + ph_w, 150 + ph_h), True)
    img = phone(img, Image.open(phones[0]), (900, 90, 900 + ph_w, 90 + ph_h), True)
    d = ImageDraw.Draw(img)
    # logo tile
    x, y = 110 * SS, 230 * SS
    lg = Image.open(logo).convert('RGBA')
    tw, th = 300 * SS, 130 * SS
    img = shadow(img, (x, y, x + tw, y + th), 28 * SS, blur=30, offset=14, alpha=90)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle((x, y, x + tw, y + th), 28 * SS, fill=(255, 255, 255))
    pad = 22 * SS
    lg.thumbnail((tw - 2 * pad, th - 2 * pad), Image.LANCZOS)
    img.alpha_composite(lg, (x + (tw - lg.width) // 2, y + (th - lg.height) // 2))
    d = ImageDraw.Draw(img)
    bold = ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf', 54 * SS)
    reg = ImageFont.truetype(FONT, 26 * SS)
    d.text((x, y + th + 40 * SS), title, font=bold, fill=(255, 255, 255))
    d.text((x, y + th + 118 * SS), subtitle, font=reg, fill=(255, 240, 230))
    cx = x
    chip = ImageFont.truetype(FONT_B, 20 * SS)
    for t in tags:
        tb = d.textbbox((0, 0), t, font=chip)
        w = tb[2] - tb[0] + 34 * SS
        cy = y + th + 180 * SS
        layer = Image.new('RGBA', img.size, (0, 0, 0, 0))
        ImageDraw.Draw(layer).rounded_rectangle(
            (cx, cy, cx + w, cy + 42 * SS), 21 * SS,
            fill=(255, 255, 255, 40), outline=(255, 255, 255, 140), width=SS)
        img = Image.alpha_composite(img, layer)
        d = ImageDraw.Draw(img)
        d.text((cx + 17 * SS, cy + 21 * SS - (tb[3] + tb[1]) / 2), t, font=chip, fill=(255, 255, 255))
        cx += w + 12 * SS
    img = img.convert('RGB').resize((W, H), Image.LANCZOS)
    img.save(out, quality=86, optimize=True, progressive=True)
    print(out, img.size)


if __name__ == '__main__':
    if sys.argv[1] == '--app':
        # --app <logo.png> <phone1.png> <phone2.png> <title> <subtitle> <tag,tag> <#c1> <#c2> <out>
        a = sys.argv[2:]
        app_promo(a[0], a[1:3], a[3], a[4], a[5].split(','), a[6], a[7], a[8])
    else:
        main(*sys.argv[1:8])
