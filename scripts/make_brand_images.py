"""Generate the site's brand images (run from the project root):

    python scripts/make_brand_images.py

- web/favicon.png, web/icons/Icon-192/512.png: profile photo (zoomed on the
  face) in the aurora ring (blue -> violet -> cyan). Icon-maskable-192/512:
  the photo full-bleed. monogram() keeps the old "KR" icon if needed.
- web/og-image.png (1200x630): link preview card for LinkedIn/Telegram/...
  with photo, name, role and stack.

Fonts: Windows Segoe UI (C:/Windows/Fonts). Colors match lib/theme.
"""
import math
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

FONTS = 'C:/Windows/Fonts'
BOLD = os.path.join(FONTS, 'segoeuib.ttf')
SEMI = os.path.join(FONTS, 'seguisb.ttf')
REG = os.path.join(FONTS, 'segoeui.ttf')

BLUE = (37, 99, 235)      # ctaStart (dark) / brand blue
VIOLET = (124, 58, 237)   # accent / ctaEnd
CYAN = (34, 211, 238)     # accent2
BG = (6, 9, 18)           # dark background
TEXT = (232, 237, 247)
MUTED = (148, 163, 184)


def lerp(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def aurora(size, angle_deg=135):
    """Diagonal blue -> violet -> cyan gradient."""
    w, h = size
    img = Image.new('RGB', size)
    px = img.load()
    a = math.radians(angle_deg)
    dx, dy = math.cos(a), math.sin(a)
    proj = [x * dx + y * dy for x, y in ((0, 0), (w, 0), (0, h), (w, h))]
    lo, hi = min(proj), max(proj)
    for y in range(h):
        for x in range(w):
            t = ((x * dx + y * dy) - lo) / (hi - lo)
            c = lerp(BLUE, VIOLET, t / 0.6) if t < 0.6 else lerp(VIOLET, CYAN, (t - 0.6) / 0.4)
            px[x, y] = c
    return img


def monogram(size, maskable=False):
    s = size * 4  # supersample
    grad = aurora((s, s)).convert('RGBA')
    if maskable:
        icon = grad  # full bleed; the OS applies its own mask
        text_scale = 0.34
    else:
        mask = Image.new('L', (s, s), 0)
        ImageDraw.Draw(mask).rounded_rectangle((0, 0, s - 1, s - 1), radius=int(s * 0.24), fill=255)
        icon = Image.new('RGBA', (s, s), (0, 0, 0, 0))
        icon.paste(grad, (0, 0), mask)
        text_scale = 0.46
    # soft highlight
    hl = Image.new('RGBA', (s, s), (0, 0, 0, 0))
    ImageDraw.Draw(hl).ellipse((-s * 0.3, -s * 0.6, s * 0.9, s * 0.45), fill=(255, 255, 255, 38))
    hl = hl.filter(ImageFilter.GaussianBlur(s * 0.06))
    icon = Image.alpha_composite(icon, Image.composite(hl, Image.new('RGBA', (s, s)), icon.split()[3]))
    d = ImageDraw.Draw(icon)
    font = ImageFont.truetype(BOLD, int(s * text_scale))
    box = d.textbbox((0, 0), 'KR', font=font)
    tw, th = box[2] - box[0], box[3] - box[1]
    d.text(((s - tw) / 2 - box[0], (s - th) / 2 - box[1]), 'KR', font=font, fill=(255, 255, 255, 255))
    return icon.resize((size, size), Image.LANCZOS)


def photo_icon(path, size, maskable=False):
    """Profile photo zoomed on the face. Normal: circle in the aurora ring
    on a transparent background. Maskable: full-bleed square (the OS crops)."""
    s = size * 4
    im = Image.open(path).convert('RGB')
    side = min(im.size)
    # zoom towards the face (head-and-shoulders photo): 70% of the short side
    crop = int(side * 0.70)
    cx, cy = im.width // 2, int(im.height * 0.40)
    box = (cx - crop // 2, max(0, cy - crop // 2), cx + crop // 2, max(0, cy - crop // 2) + crop)
    face = im.crop(box)
    if maskable:
        return face.resize((size, size), Image.LANCZOS)
    ring = int(s * 0.07)
    gap = int(s * 0.025)
    icon = Image.new('RGBA', (s, s), (0, 0, 0, 0))
    m = Image.new('L', (s, s), 0)
    ImageDraw.Draw(m).ellipse((0, 0, s - 1, s - 1), fill=255)
    icon.paste(aurora((s, s)).convert('RGBA'), (0, 0), m)
    inner = s - 2 * ring
    m2 = Image.new('L', (inner, inner), 0)
    ImageDraw.Draw(m2).ellipse((0, 0, inner - 1, inner - 1), fill=255)
    icon.paste(Image.new('RGBA', (inner, inner), (255, 255, 255, 255)), (ring, ring), m2)
    ph = inner - 2 * gap
    m3 = Image.new('L', (ph, ph), 0)
    ImageDraw.Draw(m3).ellipse((0, 0, ph - 1, ph - 1), fill=255)
    icon.paste(face.resize((ph, ph), Image.LANCZOS), (ring + gap, ring + gap), m3)
    return icon.resize((size, size), Image.LANCZOS)


def circle_photo(path, d):
    im = Image.open(path).convert('RGB')
    side = min(im.size)
    im = im.crop(((im.width - side) // 2, (im.height - side) // 2,
                  (im.width + side) // 2, (im.height + side) // 2)).resize((d, d), Image.LANCZOS)
    m = Image.new('L', (d * 4, d * 4), 0)
    ImageDraw.Draw(m).ellipse((0, 0, d * 4 - 1, d * 4 - 1), fill=255)
    out = Image.new('RGBA', (d, d))
    out.paste(im, (0, 0), m.resize((d, d), Image.LANCZOS))
    return out


def og_image(photo, out):
    W, H = 1200, 630
    img = Image.new('RGBA', (W, H), BG + (255,))
    glow = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    g = ImageDraw.Draw(glow)
    for (cx, cy, r, c, a) in [(900, 220, 420, BLUE, 120), (1050, 520, 360, VIOLET, 110), (120, 600, 380, CYAN, 60)]:
        g.ellipse((cx - r, cy - r, cx + r, cy + r), fill=c + (a,))
    img = Image.alpha_composite(img, glow.filter(ImageFilter.GaussianBlur(140)))
    d = ImageDraw.Draw(img)
    # dot grid
    for y in range(20, H, 28):
        for x in range(20, W, 28):
            d.ellipse((x - 1, y - 1, x + 1, y + 1), fill=(148, 163, 184, 28))

    # photo with gradient ring
    D = 300
    cx, cy = 900, 315
    ring = aurora((D + 24, D + 24)).convert('RGBA')
    rm = Image.new('L', (D + 24, D + 24), 0)
    ImageDraw.Draw(rm).ellipse((0, 0, D + 23, D + 23), fill=255)
    img.paste(ring, (cx - (D + 24) // 2, cy - (D + 24) // 2), rm)
    d.ellipse((cx - D // 2 - 4, cy - D // 2 - 4, cx + D // 2 + 4, cy + D // 2 + 4), fill=BG + (255,))
    ph = circle_photo(photo, D)
    img.alpha_composite(ph, (cx - D // 2, cy - D // 2))

    # text
    x0 = 80
    pill_font = ImageFont.truetype(SEMI, 22)
    # translucent pill: draw on its own layer, then blend
    pill = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(pill).rounded_rectangle(
        (x0, 150, x0 + 300, 190), radius=20, fill=(74, 222, 128, 34), outline=(74, 222, 128, 130), width=2)
    img = Image.alpha_composite(img, pill)
    d = ImageDraw.Draw(img)
    d.ellipse((x0 + 18, 164, x0 + 30, 176), fill=(74, 222, 128, 255))
    d.text((x0 + 42, 155), 'Open to opportunities', font=pill_font, fill=(74, 222, 128, 255))

    name_font = ImageFont.truetype(BOLD, 84)
    name = 'Khoeun Ratha'
    nb = d.textbbox((0, 0), name, font=name_font)
    nw, nh = nb[2] - nb[0], nb[3] - nb[1]
    grad = aurora((nw + 10, nh + 30), angle_deg=0).convert('RGBA')
    m = Image.new('L', grad.size, 0)
    ImageDraw.Draw(m).text((-nb[0], -nb[1] + 5), name, font=name_font, fill=255)
    img.paste(grad, (x0, 215), m)

    role_font = ImageFont.truetype(SEMI, 38)
    d.text((x0, 330), 'Software Developer', font=role_font, fill=TEXT + (255,))
    sub = ImageFont.truetype(REG, 28)
    d.text((x0, 385), 'Full-stack web & mobile  ·  CloudNET', font=sub, fill=MUTED + (255,))
    chip_font = ImageFont.truetype(SEMI, 24)
    x = x0
    for label in ['Flutter', 'Angular', 'Vue', 'Laravel']:
        tb = d.textbbox((0, 0), label, font=chip_font)
        w = tb[2] - tb[0] + 36
        d.rounded_rectangle((x, 450, x + w, 496), radius=23, fill=(22, 30, 49, 255), outline=(31, 42, 64, 255))
        d.text((x + 18, 456), label, font=chip_font, fill=TEXT + (255,))
        x += w + 12
    d.text((x0, 540), 'ratha-portfolio.web.app', font=ImageFont.truetype(SEMI, 26), fill=(96, 165, 250, 255))
    img.convert('RGB').save(out, quality=90, optimize=True)


if __name__ == '__main__':
    photo = 'assets/images/profile-2026.jpg'
    photo_icon(photo, 64).save('web/favicon.png', optimize=True)
    for n in (192, 512):
        photo_icon(photo, n).save(f'web/icons/Icon-{n}.png', optimize=True)
        photo_icon(photo, n, maskable=True).save(f'web/icons/Icon-maskable-{n}.png', optimize=True)
    og_image(photo, 'web/og-image.png')
    for f in ['web/favicon.png', 'web/icons/Icon-192.png', 'web/icons/Icon-512.png',
              'web/icons/Icon-maskable-512.png', 'web/og-image.png']:
        print(f, Image.open(f).size, os.path.getsize(f) // 1024, 'KB')
