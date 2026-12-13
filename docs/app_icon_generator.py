"""Generates the DSA in Java app icon and store graphics.

Art: a glowing binary tree inside a "level" ring with a gold star, on the
dark ocean-glow background. The highlighted gold path (root -> right ->
left) is a search walking down the tree. The same geometry is mirrored by
AppLogoPainter in lib/screens/splash_screen.dart: keep them in sync.

Usage (from the repository root):
    python3 docs/app_icon_generator.py

Writes:
    android/app/src/main/res/mipmap-*/ic_launcher{,_round,_background,_foreground,_monochrome}.webp
    docs/play_store_icon_512.png
    assets/branding/app_icon_{foreground,full}.{png,svg}
    assets/branding/play_store_banner.{png,svg}   (1024 x 500 feature graphic)
"""
import math
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
S = 2048  # one adaptive layer = 108dp
C = S / 2


def hexc(h, a=255):
    h = h.lstrip('#')
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (a,)


GLOW, CYAN, GOLD, MIST = hexc('5CE1FF'), hexc('5FD9C8'), hexc('F2CF5E'), hexc('E6F8FF')

# ---- shared geometry (fractions of the layer size) -------------------------
RING_R, RING_W = 0.272, 0.034
NODES = [(0.0, -0.125), (-0.105, -0.005), (0.105, -0.005),
         (-0.16, 0.115), (-0.05, 0.115), (0.05, 0.115), (0.16, 0.115)]
EDGES = [(0, 1), (0, 2), (1, 3), (1, 4), (2, 5), (2, 6)]
PATH = {(0, 2), (2, 5)}            # gold search path
SEARCH_HIT = 5                      # the node the search finds
ROOT_R, NODE_R, EDGE_W = 0.042, 0.032, 0.02
STAR_R = 0.054                      # star sits at ring_r * 0.68 up-left


def background(size=S):
    bg = Image.new('RGBA', (size, size))
    px = bg.load()
    top, mid, edge = (0x14, 0x4A, 0x6E), (0x08, 0x22, 0x36), (0x02, 0x0B, 0x14)
    cx, cy = size / 2, size * 0.38
    for y in range(0, size, 2):
        for x in range(0, size, 2):
            d = min(1.0, math.hypot(x - cx, y - cy) / (size * 0.72))
            if d < 0.5:
                t = d / 0.5
                c = tuple(int(top[i] + (mid[i] - top[i]) * t) for i in range(3))
            else:
                t = (d - 0.5) / 0.5
                c = tuple(int(mid[i] + (edge[i] - mid[i]) * t) for i in range(3))
            for dx in (0, 1):
                for dy in (0, 1):
                    if x + dx < size and y + dy < size:
                        px[x + dx, y + dy] = c + (255,)
    g = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(g)
    step = size // 12
    for i in range(1, 12):  # faint grid, like a game board
        d.line([(i * step, 0), (i * step, size)], fill=hexc('5CE1FF', 14), width=max(1, size // 680))
        d.line([(0, i * step), (size, i * step)], fill=hexc('5CE1FF', 14), width=max(1, size // 680))
    return Image.alpha_composite(bg, g)


def star_points(cx, cy, r):
    pts = []
    for i in range(10):
        a = -math.pi / 2 + i * math.pi / 5
        rr = r if i % 2 == 0 else r * 0.45
        pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    return pts


def art(mono=False):
    """Foreground art; everything stays inside the 66dp safe circle."""
    layer = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    col = (lambda c: (255, 255, 255, 255)) if mono else (lambda c: c)
    R, W = S * RING_R, S * RING_W
    box = [C - R, C - R, C + R, C + R]
    if not mono:
        d.arc(box, 0, 360, fill=hexc('5CE1FF', 55), width=int(W))
    d.arc(box, -90, 180, fill=col(GLOW), width=int(W))
    r = W / 2
    for a in (-90, 180):  # round caps
        x = C + (R - W / 2 + 1) * math.cos(math.radians(a))
        y = C + (R - W / 2 + 1) * math.sin(math.radians(a))
        d.ellipse([x - r, y - r, x + r, y + r], fill=col(GLOW))
    # tree edges, then nodes on top
    pts = [(C + x * S, C + y * S) for x, y in NODES]
    for a, b in EDGES:
        color = GOLD if (a, b) in PATH else CYAN
        d.line([pts[a], pts[b]], fill=col(color), width=int(S * EDGE_W))
    for i, (x, y) in enumerate(pts):
        rr = S * (ROOT_R if i == 0 else NODE_R)
        color = GLOW if i == 0 else GOLD if i == SEARCH_HIT else MIST
        d.ellipse([x - rr, y - rr, x + rr, y + rr], fill=col(color))
        if not mono and i == 0:  # bright core on the root
            k = rr * 0.45
            d.ellipse([x - k, y - k, x + k, y + k], fill=MIST)
    # gold star in the ring's open quarter (top-left)
    d.polygon(star_points(C - R * 0.68, C - R * 0.68, S * STAR_R), fill=col(GOLD))
    return layer


def with_glow(layer):
    out = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    for radius, k in ((S * 0.045, 0.7), (S * 0.018, 0.9)):
        b = layer.filter(ImageFilter.GaussianBlur(radius))
        b.putalpha(b.split()[3].point(lambda v: int(v * k)))
        out = Image.alpha_composite(out, b)
    return Image.alpha_composite(out, layer)


def legacy(full, px, round_mask):
    """Pre-Android 8 icon: the inner 76dp of the layer, masked."""
    inset = S * (1 - 76 / 108) / 2
    img = full.crop((int(inset), int(inset), int(S - inset), int(S - inset)))
    big = px * 4
    img = img.resize((big, big), Image.LANCZOS)
    mask = Image.new('L', (big, big), 0)
    md = ImageDraw.Draw(mask)
    pad = big * 0.04
    if round_mask:
        md.ellipse([pad, pad, big - pad, big - pad], fill=255)
    else:
        md.rounded_rectangle([pad, pad, big - pad, big - pad], radius=big * 0.2, fill=255)
    out = Image.new('RGBA', (big, big), (0, 0, 0, 0))
    out.paste(img, (0, 0), mask)
    return out.resize((px, px), Image.LANCZOS)


def svg_icon(with_background):
    """Vector version of the art (1024 x 1024)."""
    c = 512
    R, W = RING_R * 1024, RING_W * 1024
    r_mid = R - W / 2
    parts = ['<svg width="1024" height="1024" viewBox="0 0 1024 1024" fill="none" '
             'xmlns="http://www.w3.org/2000/svg">',
             '  <defs>',
             '    <radialGradient id="bg" cx="512" cy="389" r="737" gradientUnits="userSpaceOnUse">',
             '      <stop stop-color="#144A6E"/><stop offset="0.5" stop-color="#082236"/>'
             '<stop offset="1" stop-color="#020B14"/>',
             '    </radialGradient>',
             '    <filter id="glow" x="-30%" y="-30%" width="160%" height="160%">',
             '      <feGaussianBlur stdDeviation="22" result="b"/>',
             '      <feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge>',
             '    </filter>',
             '  </defs>']
    if with_background:
        parts.append('  <rect width="1024" height="1024" fill="url(#bg)"/>')
    parts.append('  <g filter="url(#glow)">')
    parts.append(f'    <circle cx="{c}" cy="{c}" r="{r_mid:.1f}" stroke="#5CE1FF" stroke-opacity="0.22" '
                 f'stroke-width="{W:.1f}"/>')
    # 3/4 arc from top, clockwise to the left side
    parts.append(f'    <path d="M {c} {c - r_mid:.1f} A {r_mid:.1f} {r_mid:.1f} 0 1 1 {c - r_mid:.1f} {c}" '
                 f'stroke="#5CE1FF" stroke-width="{W:.1f}" stroke-linecap="round"/>')
    pts = [(c + x * 1024, c + y * 1024) for x, y in NODES]
    for a, b in EDGES:
        color = '#F2CF5E' if (a, b) in PATH else '#5FD9C8'
        parts.append(f'    <line x1="{pts[a][0]:.1f}" y1="{pts[a][1]:.1f}" x2="{pts[b][0]:.1f}" '
                     f'y2="{pts[b][1]:.1f}" stroke="{color}" stroke-width="{EDGE_W * 1024:.1f}"/>')
    for i, (x, y) in enumerate(pts):
        rr = (ROOT_R if i == 0 else NODE_R) * 1024
        color = '#5CE1FF' if i == 0 else '#F2CF5E' if i == SEARCH_HIT else '#E6F8FF'
        parts.append(f'    <circle cx="{x:.1f}" cy="{y:.1f}" r="{rr:.1f}" fill="{color}"/>')
    parts.append(f'    <circle cx="{pts[0][0]:.1f}" cy="{pts[0][1]:.1f}" r="{ROOT_R * 1024 * 0.45:.1f}" '
                 f'fill="#E6F8FF"/>')
    sp = star_points(c - R * 0.68, c - R * 0.68, STAR_R * 1024)
    parts.append('    <path d="M ' + ' L '.join(f'{x:.1f} {y:.1f}' for x, y in sp) + ' Z" fill="#F2CF5E"/>')
    parts.append('  </g>')
    parts.append('</svg>')
    return '\n'.join(parts) + '\n'


FONT_DIR = '/usr/share/fonts/opentype/inter'


def font(name, size):
    for path in (os.path.join(FONT_DIR, name), '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'):
        if os.path.exists(path):
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()


TITLE, SUBTITLE = 'DSA in Java', 'Data Structures & Algorithms'
CHIPS = ['94 lessons', '13 tracks', 'Mind maps', '750+ quiz questions']
TAGLINE = 'LEARN  ·  PRACTICE  ·  LEVEL UP'


def banner(full):
    W, H = 1024, 500
    bg = background(1024).crop((0, 262, 1024, 762))
    img = bg.copy()
    icon = legacy(full, 300, round_mask=False)
    img.alpha_composite(icon, (70, 100))
    d = ImageDraw.Draw(img)
    x = 420
    d.text((x, 108), TITLE, font=font('Inter-Bold.otf', 78), fill=MIST)
    d.text((x, 206), SUBTITLE, font=font('Inter-SemiBold.otf', 34), fill=GLOW)
    f = font('Inter-SemiBold.otf', 22)
    cx, cy = x, 280
    for i, chip in enumerate(CHIPS):
        w = d.textlength(chip, font=f) + 36
        if cx + w > W - 30:
            cx, cy = x, cy + 56
        d.rounded_rectangle([cx, cy, cx + w, cy + 44], radius=22, outline=CYAN, width=2,
                            fill=(8, 34, 54, 220))
        d.text((cx + 18, cy + 9), chip, font=f, fill=MIST)
        cx += w + 14
    d.text((x, 410), TAGLINE, font=font('Inter-SemiBold.otf', 20), fill=GOLD)
    return img.convert('RGB')


def svg_banner():
    chips, cx, cy, out = [], 420, 280, []
    for chip in CHIPS:
        w = len(chip) * 12.2 + 36
        if cx + w > 994:
            cx, cy = 420, cy + 56
        out.append(f'  <rect x="{cx:.0f}" y="{cy}" width="{w:.0f}" height="44" rx="22" fill="#082236" '
                   f'fill-opacity="0.86" stroke="#5FD9C8" stroke-width="2"/>')
        out.append(f'  <text x="{cx + 18:.0f}" y="{cy + 30}" fill="#E6F8FF" font-family="Inter, sans-serif" '
                   f'font-size="22" font-weight="600">{chip}</text>')
        cx += w + 14
    icon = svg_icon(True).split('\n', 1)[1].rsplit('</svg>', 1)[0]
    side = 1024 * 76 / 108            # same inner crop as the PNG legacy icon
    inset = (1024 - side) / 2
    return '\n'.join([
        '<svg width="1024" height="500" viewBox="0 0 1024 500" fill="none" xmlns="http://www.w3.org/2000/svg">',
        '  <defs>',
        '    <radialGradient id="bannerBg" cx="512" cy="128" r="737" gradientUnits="userSpaceOnUse">',
        '      <stop stop-color="#144A6E"/><stop offset="0.5" stop-color="#082236"/>'
        '<stop offset="1" stop-color="#020B14"/>',
        '    </radialGradient>',
        f'    <clipPath id="iconClip"><rect x="{inset:.1f}" y="{inset:.1f}" width="{side:.1f}" '
        f'height="{side:.1f}" rx="{side * 0.2:.1f}"/></clipPath>',
        '  </defs>',
        '  <rect width="1024" height="500" fill="url(#bannerBg)"/>',
        f'  <g transform="translate(70 100) scale({300 / side:.4f}) translate({-inset:.1f} {-inset:.1f})" '
        f'clip-path="url(#iconClip)">',
        icon,
        '  </g>',
        f'  <text x="420" y="178" fill="#E6F8FF" font-family="Inter, sans-serif" font-size="78" '
        f'font-weight="700">{TITLE}</text>',
        f'  <text x="420" y="246" fill="#5CE1FF" font-family="Inter, sans-serif" font-size="34" '
        f'font-weight="600">{SUBTITLE.replace("&", "&amp;")}</text>',
        *out,
        f'  <text x="420" y="430" fill="#F2CF5E" font-family="Inter, sans-serif" font-size="20" '
        f'font-weight="600">{TAGLINE}</text>',
        '</svg>', ''])


def main():
    bg = background()
    fg = with_glow(art())
    mono = art(mono=True)
    full = Image.alpha_composite(bg, fg)

    res = os.path.join(ROOT, 'android/app/src/main/res')
    for name, scale in (('mdpi', 1), ('hdpi', 1.5), ('xhdpi', 2), ('xxhdpi', 3), ('xxxhdpi', 4)):
        folder = os.path.join(res, f'mipmap-{name}')
        layer, icon = int(108 * scale), int(48 * scale)
        bg.convert('RGB').resize((layer, layer), Image.LANCZOS).save(
            os.path.join(folder, 'ic_launcher_background.webp'), quality=92)
        fg.resize((layer, layer), Image.LANCZOS).save(
            os.path.join(folder, 'ic_launcher_foreground.webp'), quality=92)
        mono.resize((layer, layer), Image.LANCZOS).save(
            os.path.join(folder, 'ic_launcher_monochrome.webp'), quality=92)
        legacy(full, icon, round_mask=False).save(os.path.join(folder, 'ic_launcher.webp'), quality=92)
        legacy(full, icon, round_mask=True).save(os.path.join(folder, 'ic_launcher_round.webp'), quality=92)

    inset = S * (1 - 76 / 108) / 2  # Play Store applies its own mask
    play = full.crop((int(inset), int(inset), int(S - inset), int(S - inset))).resize((512, 512), Image.LANCZOS)
    play.save(os.path.join(ROOT, 'docs/play_store_icon_512.png'))

    brand = os.path.join(ROOT, 'assets/branding')
    fg.resize((1024, 1024), Image.LANCZOS).save(os.path.join(brand, 'app_icon_foreground.png'))
    play.save(os.path.join(brand, 'app_icon_full.png'))
    banner(full).save(os.path.join(brand, 'play_store_banner.png'))
    with open(os.path.join(brand, 'app_icon_foreground.svg'), 'w') as f:
        f.write(svg_icon(False))
    with open(os.path.join(brand, 'app_icon_full.svg'), 'w') as f:
        f.write(svg_icon(True))
    with open(os.path.join(brand, 'play_store_banner.svg'), 'w') as f:
        f.write(svg_banner())


if __name__ == '__main__':
    main()
