"""Generates the launcher icon in the violet-nebula glow theme.

Art: curly braces { } holding three stacked widget layers, inside a
three-quarter "level" ring with a gold star in the open quarter. Colours
come from lib/theme/glow_theme.dart (forest / deepNight background,
GlowColors.glow accent, gold star). lib/screens/splash_screen.dart draws
the same art (AppLogoPainter), so keep the proportions in sync.

Usage (from the repository root):
    python3 docs/app_icon_generator.py            # writes all icon files
    python3 docs/app_icon_generator.py --preview  # also writes previews
Needs Pillow.
"""
import math
import os
import sys

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, 'android', 'app', 'src', 'main', 'res')

S = 2048  # working size of one adaptive layer (108dp)
C = S / 2


def hexc(h, a=255):
    h = h.lstrip('#')
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (a,)


# GlowColors
DEEP_NIGHT, FOREST, MOSS_LIGHT = '0B0716', '130C24', '2E2150'
GLOW, CYAN, GOLD, MIST = hexc('C4A1FF'), hexc('5FD9C8'), hexc('F2CF5E'), hexc('F3EEFF')

# Proportions (fractions of the 108dp layer). Mirrored in AppLogoPainter.
RING_R, RING_W = 0.272, 0.034
STROKE = 0.034
BRACE_X, BRACE_H, BRACE_A = 0.128, 0.118, 0.046
LAYERS = [  # (y, x0, x1, colour)
    (-0.056, -0.062, 0.030, GLOW),
    (0.000, -0.046, 0.046, CYAN),
    (0.056, -0.030, 0.062, MIST),
]
STAR_R = 0.054


def background():
    """Violet gradient with a soft glow up top and a faint hex pattern,
    like GlowBackground in the app."""
    small = 256
    bg = Image.new('RGB', (small, small))
    px = bg.load()
    top, mid, edge = hexc(MOSS_LIGHT)[:3], hexc(FOREST)[:3], hexc(DEEP_NIGHT)[:3]
    cx, cy = small / 2, small * 0.36
    for y in range(small):
        for x in range(small):
            d = min(1.0, math.hypot(x - cx, y - cy) / (small * 0.75))
            a, b, t = (top, mid, d / 0.5) if d < 0.5 else (mid, edge, (d - 0.5) / 0.5)
            px[x, y] = tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))
    bg = bg.resize((S, S), Image.BICUBIC).convert('RGBA')

    hexes = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(hexes)
    r = S * 0.05
    w = math.sqrt(3) * r
    row = 0
    y = S * 0.55
    while y < S + r:
        x = (w / 2) * (row % 2) - w
        while x < S + w:
            pts = [(x + r * math.cos(math.radians(60 * k + 30)),
                    y + r * math.sin(math.radians(60 * k + 30))) for k in range(6)]
            alpha = int(22 * min(1, (y - S * 0.55) / (S * 0.3)))
            d.polygon(pts, outline=hexc("C4A1FF", alpha), width=4)
            x += w
        y += r * 1.5
        row += 1
    return Image.alpha_composite(bg, hexes)


def cubic(p0, p1, p2, p3, n=24):
    out = []
    for i in range(n + 1):
        t = i / n
        mt = 1 - t
        out.append(tuple(mt ** 3 * p0[k] + 3 * mt * mt * t * p1[k]
                         + 3 * mt * t * t * p2[k] + t ** 3 * p3[k] for k in (0, 1)))
    return out


def brace_points(side):
    """Left brace for side=-1, right for +1, centred on the icon."""
    bx, h, a = -BRACE_X, BRACE_H, BRACE_A
    top = cubic((bx + a, -h), (bx, -h), (bx, -h), (bx, -h + a))
    top += [(bx, -a)]
    top += cubic((bx, -a), (bx, -a * 0.35), (bx - a * 0.35, 0), (bx - a, 0))
    pts = top + [(x, -y) for x, y in reversed(top)]
    return [(C + side * -x * S, C + y * S) for x, y in pts]


def poly(d, pts, color, w):
    d.line(pts, fill=color, width=int(w))
    r = w / 2
    for x, y in pts:  # round caps and joins
        d.ellipse([x - r, y - r, x + r, y + r], fill=color)


def star(d, cx, cy, r, color):
    pts = []
    for i in range(10):
        a = -math.pi / 2 + i * math.pi / 5
        rr = r if i % 2 == 0 else r * 0.45
        pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    d.polygon(pts, fill=color)


def art(mono=False):
    """Foreground art; everything stays inside the 66dp safe circle."""
    layer = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    col = (lambda c: (255, 255, 255, 255)) if mono else (lambda c: c)

    # Level ring: faint full track, then a bright three-quarter arc.
    rr = (RING_R - RING_W / 2) * S
    box = [C - rr, C - rr, C + rr, C + rr]
    w = int(RING_W * S)
    if not mono:
        d.arc(box, 0, 360, fill=hexc('C4A1FF', 56), width=w)
    d.arc(box, -90, 180, fill=col(GLOW), width=w)
    for deg in (-90, 180):  # round caps
        x = C + (rr - w / 2 + w / 2) * math.cos(math.radians(deg))
        y = C + (rr - w / 2 + w / 2) * math.sin(math.radians(deg))
        x -= (w / 2) * math.cos(math.radians(deg))
        y -= (w / 2) * math.sin(math.radians(deg))
        d.ellipse([x - w / 2, y - w / 2, x + w / 2, y + w / 2], fill=col(GLOW))

    sw = STROKE * S
    for side in (-1, 1):
        poly(d, brace_points(side), col(MIST), sw)
    for y, x0, x1, c in LAYERS:
        poly(d, [(C + x0 * S, C + y * S), (C + x1 * S, C + y * S)], col(c), sw)

    off = RING_R * 0.68 * S
    star(d, C - off, C - off, STAR_R * S, col(GOLD))
    return layer


def with_glow(layer):
    out = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    for radius, k in ((S * 0.045, 0.6), (S * 0.018, 0.85)):
        b = layer.filter(ImageFilter.GaussianBlur(radius))
        b.putalpha(b.split()[3].point(lambda v, k=k: int(v * k)))
        out = Image.alpha_composite(out, b)
    return Image.alpha_composite(out, layer)


def circle_mask(size):
    m = Image.new('L', (size * 4, size * 4), 0)
    ImageDraw.Draw(m).ellipse([0, 0, size * 4 - 1, size * 4 - 1], fill=255)
    return m.resize((size, size), Image.LANCZOS)


def legacy(full, size, round_):
    # Legacy icons show the 72dp centre of the 108dp layers.
    inset = S * 18 / 108
    img = full.crop((inset, inset, S - inset, S - inset)).resize((size, size), Image.LANCZOS)
    if round_:
        out = Image.new('RGBA', (size, size), (0, 0, 0, 0))
        out.paste(img, (0, 0), circle_mask(size))
        return out
    # Square with rounded corners, like the old template icons.
    m = Image.new('L', (size * 4, size * 4), 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, size * 4 - 1, size * 4 - 1], radius=size * 4 * 0.18, fill=255)
    out = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    out.paste(img, (0, 0), m.resize((size, size), Image.LANCZOS))
    return out


DENSITIES = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}


def main():
    bg = background()
    fg = with_glow(art())
    mono = art(mono=True)
    full = Image.alpha_composite(bg, fg)

    for name, k in DENSITIES.items():
        folder = os.path.join(RES, f'mipmap-{name}')
        os.makedirs(folder, exist_ok=True)
        for old in os.listdir(folder):
            if old.startswith('ic_launcher') and old.endswith('.webp'):
                os.remove(os.path.join(folder, old))
        layer = int(108 * k)
        for img, fname in ((fg, 'ic_launcher_foreground'),
                           (bg, 'ic_launcher_background'),
                           (mono, 'ic_launcher_monochrome')):
            img.resize((layer, layer), Image.LANCZOS).save(os.path.join(folder, f'{fname}.png'))
        icon = int(48 * k)
        legacy(full, icon, False).save(os.path.join(folder, 'ic_launcher.png'))
        legacy(full, icon, True).save(os.path.join(folder, 'ic_launcher_round.png'))

    # Play Store icon: 512 x 512, 32-bit PNG with alpha, full bleed
    # (Google Play applies its own corner mask).
    store = full.crop((S * 18 / 108,) * 2 + (S - S * 18 / 108,) * 2).resize((512, 512), Image.LANCZOS)
    store.convert('RGBA').save(os.path.join(ROOT, 'docs', 'play_store_icon_512.png'))

    if '--preview' in sys.argv:
        preview(bg, fg, mono)


def preview(bg, fg, mono):
    """Circle-masked adaptive icon, themed monochrome (Android 13 style)
    and small launcher sizes side by side."""
    tile = 300
    canvas = Image.new('RGBA', (tile * 4 + 50, tile + 60), hexc('202124'))
    d = ImageDraw.Draw(canvas)
    full = Image.alpha_composite(bg, fg).resize((tile, tile), Image.LANCZOS)
    canvas.paste(full, (10, 10), circle_mask(tile))
    themed_bg = Image.new('RGBA', (tile, tile), hexc('2E2150'))
    tint = Image.new('RGBA', (tile, tile), hexc('DCCBFF'))
    tint.putalpha(mono.resize((tile, tile), Image.LANCZOS).split()[3])
    themed = Image.alpha_composite(themed_bg, tint)
    canvas.paste(themed, (20 + tile, 10), circle_mask(tile))
    squircle = Image.alpha_composite(bg, fg).resize((tile, tile), Image.LANCZOS)
    m = Image.new('L', (tile, tile), 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, tile - 1, tile - 1], radius=tile * 0.3, fill=255)
    canvas.paste(squircle, (30 + tile * 2, 10), m)
    x = 40 + tile * 3
    small = Image.alpha_composite(bg, fg)
    for size in (96, 64, 48, 32):
        canvas.paste(small.resize((size, size), Image.LANCZOS), (x, 10), circle_mask(size))
        x += size + 8
    for i, label in enumerate(['circle', 'themed (Android 13+)', 'squircle', '96/64/48/32 px']):
        d.text((10 + i * (tile + 10), tile + 25), label, fill=(220, 220, 220, 255))
    canvas.save(os.path.join(ROOT, 'docs', 'app_icon_preview.png'))


if __name__ == '__main__':
    main()
