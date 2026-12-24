"""Paints the plant pictures of the game (our own, made from nothing but numbers): 4 x 2 cells.
0 broad leaves, 1 loose broad leaves, 2 pine branch, 3 bare twigs, 4 grass tuft, 5 tall seeded grass, 6 weeds, 7 palm frond
Grey = light and shade (the game adds the colour), alpha = shape.   python paint.py out.png"""
import sys, math, numpy as np
from PIL import Image, ImageDraw
N = 512; Z = 3; W = N * Z; rng = np.random.default_rng(5)
def cell(): im = Image.new("LA", (W, W), (120, 0)); return im, ImageDraw.Draw(im)
def g(v): return int(max(0, min(255, v * 255)))
def leaf(d, x, y, a, ln, w, v):
    c, s = math.cos(a), math.sin(a); pts = []
    for t, k in [(0, 0), (.15, .55), (.35, 1), (.6, .85), (.85, .38), (1, 0), (.85, -.38), (.6, -.85), (.35, -1), (.15, -.55)]:
        px = t * ln; py = k * w; pts.append((x + c * px - s * py, y + s * px + c * py))
    d.polygon(pts, fill=(g(v), 255)); half = pts[:6]; d.polygon(half, fill=(g(v * 1.14), 255)); d.line([pts[0], pts[5]], fill=(g(v * .72), 255), width=max(1, int(w * .10)))
def twig(d, x, y, a, ln, w, depth, ends, v=.30):
    n = 9
    for i in range(n):
        x2 = x + math.cos(a) * ln / n; y2 = y + math.sin(a) * ln / n; d.line([(x, y), (x2, y2)], fill=(g(v), 255), width=max(2, int(w * (1 - .6 * i / n)))); x, y = x2, y2; a += rng.normal(0, .09)
        if depth and i > 1 and rng.random() < .62: twig(d, x, y, a + rng.choice([-1, 1]) * rng.uniform(.5, 1.0), ln * rng.uniform(.35, .6), w * .55, depth - 1, ends, v)
        ends.append((x, y, a))
def broad(count, size, spread):
    im, d = cell(); ends = []; c = W / 2
    for k in range(6): twig(d, c, c, k * math.pi / 3 + rng.uniform(-.3, .3), W * .30, 12, 2, ends)
    pts = [ends[i] for i in rng.integers(0, len(ends), count)]
    for i, (x, y, a) in enumerate(pts):
        f = i / count; x += rng.normal(0, spread); y += rng.normal(0, spread); r = math.hypot(x - c, y - c) / (W / 2)
        if r > .93: continue
        ln = size * rng.uniform(.7, 1.25); leaf(d, x, y, rng.uniform(0, 6.28) * .5 + a * .5 + rng.normal(0, .8), ln, ln * .30, (.34 + .52 * f) * rng.uniform(.82, 1.15))
    return im
def pine(tip=False):
    im, d = cell(); base = (W * .5, W * .985); L = W * .93
    def bough(x, y, a, ln, w, side):
        n = max(8, int(ln / 13)); seg = ln / n
        for i in range(n):
            t = i / n; x2 = x + math.cos(a) * seg; y2 = y + math.sin(a) * seg
            for s in (-1, 1):
                for q in range(3):
                    b = a + s * rng.uniform(.45, 1.0); l = (34 if side else 30) * rng.uniform(.9, 1.5) * (1 - .45 * t); xx = x + math.cos(a) * seg * q / 3; yy = y + math.sin(a) * seg * q / 3; v = rng.uniform(.38, .95) * (.75 + .3 * t); d.line([(xx, yy), (xx + math.cos(b) * l, yy + math.sin(b) * l)], fill=(g(v), 255), width=5)
            d.line([(x, y), (x2, y2)], fill=(g(.26), 255), width=max(2, int(w * (1 - t)))); x, y = x2, y2; a += rng.normal(0, .02 if side else 0)
    k = 21
    for i in range(k):
        t = .06 + .86 * i / k; x, y = base[0], base[1] - L * t
        for s in (-1, 1): bough(x, y, -math.pi / 2 + s * (1.08 - .35 * t), L * (.46 if not tip else .30) * (1 - t) ** .75 * (.55 + .9 * min(1, t * 3)) * rng.uniform(.8, 1.1) + 20, 8, True)
    bough(base[0], base[1], -math.pi / 2, L, 13, False); return im
def bare():
    im, d = cell(); e = []
    for k in range(4): twig(d, W * .5 + rng.normal(0, 8), W * .985, -math.pi / 2 + (k - 1.5) * .34, W * .62, 15, 3, e, .62)
    return im
def grass(n, h, lean, w, seeds=False):
    im, d = cell()
    for i in range(n):
        f = i / n; x = W * (.5 + .27 * rng.uniform(-1, 1) * rng.uniform(.6, 1.2)); y = W * 1.0; a = -math.pi / 2 + (x / W - .5) * lean * .8 + rng.normal(0, .12); ln = W * h * rng.uniform(.5, 1.0); v = (.42 + .5 * f) * rng.uniform(.8, 1.15); L = []; R = []; m = 12; bend = rng.normal(0, .055) + (x / W - .5) * .12
        for k in range(m + 1):
            t = k / m; ww = w * (1 - t ** 1.6) + 1.2; L.append((x - math.sin(a) * -ww, y - math.cos(a) * ww)); R.append((x + math.sin(a) * -ww, y + math.cos(a) * ww)); x += math.cos(a) * ln / m; y += math.sin(a) * ln / m; a += bend
        for k in range(m): t = k / m; d.polygon([L[k], L[k + 1], R[k + 1], R[k]], fill=(g(v * (.45 + .65 * t)), 255))
        if seeds and rng.random() < .55:
            for k in range(16): q = k / 16; sx = x - math.cos(a) * 95 * q; sy = y - math.sin(a) * 95 * q; b = a + (-1) ** k * .5; d.line([(sx, sy), (sx + math.cos(b) * 24, sy + math.sin(b) * 24)], fill=(g(v * 1.15), 255), width=7)
    return im
def weeds():
    im, d = cell(); e = []
    for k in range(9): twig(d, W * (.5 + rng.uniform(-.12, .12)), W * .985, -math.pi / 2 + (k - 4) * .20, W * rng.uniform(.45, .72), 10, 2, e, .5)
    for i, (x, y, a) in enumerate([e[j] for j in rng.integers(0, len(e), 700)]): leaf(d, x, y, a + rng.normal(0, .9), rng.uniform(45, 85), rng.uniform(9, 15), rng.uniform(.45, 1.0))
    return im
def frond():
    im, d = cell(); n = 58
    for i in range(n):
        t = i / n; y = W * (.985 - .90 * t); ln = W * .50 * math.sin(math.pi * min(1, .16 + .84 * t)) ** .55 * rng.uniform(.88, 1.03)
        for s in (-1, 1): a = -math.pi / 2 + s * (1.12 - .55 * t + rng.normal(0, .05)); leaf(d, W / 2, y, a, ln, 13, rng.uniform(.5, .95))
    d.line([(W / 2, W), (W / 2, W * .06)], fill=(g(.85), 255), width=13); return im
cells = [broad(2100, 66, 58), broad(900, 70, 44), pine(), bare(), grass(120, .80, 1.0, 9), grass(95, .97, .55, 6.5, True), weeds(), frond()]
out = Image.new("LA", (N * 4, N * 2))
for i, c in enumerate(cells):
    a = np.asarray(c, np.float32) / 255; al = a[..., 1].reshape(N, Z, N, Z).mean((1, 3)); lum = (a[..., 0] * a[..., 1]).reshape(N, Z, N, Z).mean((1, 3)); hard = np.where(al > .02, lum / np.maximum(al, .02), 0)
    mean = lum.sum() / al.sum(); col = np.where(al > .02, hard, mean); al[:3] = al[:, :3] = al[:, -3:] = 0
    if i not in (2, 3, 4, 5, 6, 7): al[-3:] = 0
    out.paste(Image.fromarray((np.stack([col, al], -1) * 255).clip(0, 255).astype(np.uint8), "LA"), (i % 4 * N, i // 4 * N))
out.convert("RGBA").save(sys.argv[1])
if len(sys.argv) > 2: bg = Image.new("RGBA", out.size, (60, 90, 130, 255)); bg.alpha_composite(out.convert("RGBA")); bg.convert("RGB").save(sys.argv[2])
