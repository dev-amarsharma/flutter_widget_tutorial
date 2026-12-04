import math
from PIL import Image, ImageDraw, ImageFilter, ImageChops

S = 2048  # one adaptive layer = 108dp
C = S / 2
def hexc(h, a=255):
    h = h.lstrip('#'); return tuple(int(h[i:i+2], 16) for i in (0, 2, 4)) + (a,)

GLOW, CYAN, GOLD, MIST = hexc('5CE1FF'), hexc('5FD9C8'), hexc('F2CF5E'), hexc('E6F8FF')

def background():
    bg = Image.new('RGBA', (S, S))
    px = bg.load()
    top, mid, edge = (0x14, 0x4A, 0x6E), (0x08, 0x22, 0x36), (0x02, 0x0B, 0x14)
    cx, cy = C, S * 0.38
    for y in range(0, S, 2):
        for x in range(0, S, 2):
            d = min(1.0, math.hypot(x - cx, y - cy) / (S * 0.72))
            if d < 0.5:
                t = d / 0.5; c = tuple(int(top[i] + (mid[i] - top[i]) * t) for i in range(3))
            else:
                t = (d - 0.5) / 0.5; c = tuple(int(mid[i] + (edge[i] - mid[i]) * t) for i in range(3))
            for dx in (0, 1):
                for dy in (0, 1):
                    px[x + dx, y + dy] = c + (255,)
    # faint grid, like a game board
    g = Image.new('RGBA', (S, S), (0, 0, 0, 0)); d = ImageDraw.Draw(g)
    step = S // 12
    for i in range(1, 12):
        d.line([(i * step, 0), (i * step, S)], fill=hexc('5CE1FF', 14), width=3)
        d.line([(0, i * step), (S, i * step)], fill=hexc('5CE1FF', 14), width=3)
    return Image.alpha_composite(bg, g)

def stroke_line(d, pts, color, w):
    d.line(pts, fill=color, width=int(w), joint='curve')
    r = w / 2
    for x, y in pts:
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
    layer = Image.new('RGBA', (S, S), (0, 0, 0, 0)); d = ImageDraw.Draw(layer)
    col = lambda c: (255, 255, 255, 255) if mono else c
    # progress ring: faint track + 3/4 bright arc (a "level" meter)
    R, W = S * 0.272, S * 0.034
    box = [C - R, C - R, C + R, C + R]
    if not mono:
        d.arc(box, 0, 360, fill=hexc('5CE1FF', 55), width=int(W))
    d.arc(box, -90, 180, fill=col(GLOW), width=int(W))
    end = math.radians(180)
    ex, ey = C + R * math.cos(end) - 0, C + R * math.sin(end)
    r = W / 2
    for a in (-90, 180):  # round caps
        x, y = C + (R - W / 2 + 1) * math.cos(math.radians(a)), C + (R - W / 2 + 1) * math.sin(math.radians(a))
        d.ellipse([x - r, y - r, x + r, y + r], fill=col(GLOW))
    # </> chevrons
    w = S * 0.044; h = S * 0.1; o = S * 0.098
    stroke_line(d, [(C - o, C - h), (C - o - S * 0.078, C), (C - o, C + h)], col(MIST), w)
    stroke_line(d, [(C + o, C - h), (C + o + S * 0.078, C), (C + o, C + h)], col(MIST), w)
    stroke_line(d, [(C + S * 0.03, C - h * 1.05), (C - S * 0.03, C + h * 1.05)], col(GOLD), w)
    # gold star where the ring's open quarter is (top-left)
    sx, sy = C - R * 0.68, C - R * 0.68
    star(d, sx, sy, S * 0.054, col(GOLD))
    return layer

def with_glow(layer):
    blur = layer.filter(ImageFilter.GaussianBlur(S * 0.018))
    blur2 = layer.filter(ImageFilter.GaussianBlur(S * 0.045))
    out = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    for b, k in ((blur2, 0.7), (blur, 0.9)):
        a = b.split()[3].point(lambda v: int(v * k))
        b.putalpha(a); out = Image.alpha_composite(out, b)
    return Image.alpha_composite(out, layer)

bg = background()
fg = with_glow(art())
mono = art(mono=True)
bg.save('bg.png'); fg.save('fg.png'); mono.save('mono.png')
full = Image.alpha_composite(bg, fg)
full.save('full.png')
