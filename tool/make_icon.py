"""Generates the Android launcher icons. Run from the repo root: python tool/make_icon.py

Red heart with clock hands ("time together") in the app's outlined style.
Writes legacy ic_launcher.png plus adaptive foreground/monochrome layers per density.
"""
import os

from PIL import Image, ImageDraw

CANVAS = (0xFF, 0xF0, 0xF3, 255)
WASH = (0xFA, 0xD3, 0xDB, 255)
INK = (0x2B, 0x0A, 0x12, 255)
ACCENT = (0xC8, 0x10, 0x2E, 255)
WHITE = (255, 255, 255, 255)
SS = 4  # supersample, then downscale for smooth edges
RES = "android/app/src/main/res"
DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}


# Heart outline on a 24-unit grid (same shape as Material's "favorite" icon): line + cubic segments.
HEART = [
    ((12, 21.35), (10.55, 20.03)),
    ((10.55, 20.03), (5.4, 15.36), (2, 12.28), (2, 8.5)),
    ((2, 8.5), (2, 5.42), (4.42, 3), (7.5, 3)),
    ((7.5, 3), (9.24, 3), (10.91, 3.81), (12, 5.09)),
    ((12, 5.09), (13.09, 3.81), (14.76, 3), (16.5, 3)),
    ((16.5, 3), (19.58, 3), (22, 5.42), (22, 8.5)),
    ((22, 8.5), (22, 12.28), (18.6, 15.36), (13.45, 20.04)),
    ((13.45, 20.04), (12, 21.35)),
]


def heart(cx, cy, size):
    """Densely sampled outline, centred on (cx, cy), `size` wide."""
    k = size / 20
    pts = []
    for seg in HEART:
        for i in range(160):
            t = i / 160
            if len(seg) == 2:
                (x0, y0), (x1, y1) = seg
                x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
            else:
                p = seg
                a, b, c, e = (1 - t) ** 3, 3 * (1 - t) ** 2 * t, 3 * (1 - t) * t * t, t ** 3
                x = a * p[0][0] + b * p[1][0] + c * p[2][0] + e * p[3][0]
                y = a * p[0][1] + b * p[1][1] + c * p[2][1] + e * p[3][1]
            pts.append((cx + (x - 12) * k, cy + (y - 12.2) * k))
    return pts


def line(d, a, b, w, color):
    d.line([a, b], fill=color, width=round(w))
    for p in (a, b):  # round caps
        d.ellipse([p[0] - w / 2, p[1] - w / 2, p[0] + w / 2, p[1] + w / 2], fill=color)


def mark(d, cx, cy, size, mono=False):
    """Heart + clock hands at 10:10. mono: white strokes only (themed icons use alpha)."""
    w = size * 0.075
    ink = WHITE if mono else INK
    pts = heart(cx, cy, size)
    if not mono:
        d.polygon(pts, fill=ACCENT)
    # PIL strokes thick curves raggedly; stamping circles along the path gives an even outline.
    for x, y in pts:
        d.ellipse([x - w / 2, y - w / 2, x + w / 2, y + w / 2], fill=ink)
    c = (cx, cy - size * 0.02)
    hour = (c[0] - size * 0.17, c[1] - size * 0.10)
    minute = (c[0] + size * 0.21, c[1] - size * 0.15)
    hand = WHITE  # white reads on red; dark ink is only 3:1 against it
    line(d, c, hour, w * 0.95, hand)
    line(d, c, minute, w * 0.95, hand)
    r = w * 0.85
    d.ellipse([c[0] - r, c[1] - r, c[0] + r, c[1] + r], fill=hand)


def render(px, kind):
    n = round(px * SS)
    img = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if kind == "legacy":
        b = n * 0.045
        d.rounded_rectangle([b / 2, b / 2, n - b / 2, n - b / 2], radius=n * 0.22, fill=CANVAS, outline=INK, width=round(b))
        g = n * 0.36
        d.ellipse([n / 2 - g, n / 2 - g, n / 2 + g, n / 2 + g], fill=WASH)
        mark(d, n / 2, n / 2, n * 0.62)
    else:  # adaptive layer, 108dp canvas; launcher masks to ~72dp safe zone
        if kind == "foreground":
            g = n * 0.30
            d.ellipse([n / 2 - g, n / 2 - g, n / 2 + g, n / 2 + g], fill=WASH)
        mark(d, n / 2, n / 2, n * 0.48, mono=kind == "monochrome")
    return img.resize((round(px), round(px)), Image.LANCZOS)


def main():
    for name, scale in DENSITIES.items():
        out = f"{RES}/mipmap-{name}"
        os.makedirs(out, exist_ok=True)
        render(48 * scale, "legacy").save(f"{out}/ic_launcher.png")
        render(108 * scale, "foreground").save(f"{out}/ic_launcher_foreground.png")
        render(108 * scale, "monochrome").save(f"{out}/ic_launcher_monochrome.png")
    os.makedirs("assets/icon", exist_ok=True)
    render(512, "legacy").save("assets/icon/icon_512.png")  # store listing / preview
    print("icons written")


if __name__ == "__main__":
    main()
