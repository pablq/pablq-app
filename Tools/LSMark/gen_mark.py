"""Generates the slanted seven-segment "LS" mark in a 1024 x 1024 box.

Usage: python3 Tools/LSMark/gen_mark.py <output folder>

Writes:
  mark.json       lit / unlit path data (for embedding elsewhere)
  favicon.svg     website favicon: ink on cream in light mode, cream on ink in dark mode
  icon-*.svg      full-bleed app icon sources (light, dark, tinted, watch)
"""
import json, math, os, sys

out = sys.argv[1]
os.makedirs(out, exist_ok=True)

W, H, T, GAP, SLANT = 270, 500, 74, 96, 8
G = 14            # gap between neighbouring segments
L, S = "fed", "afgcd"
skew = math.tan(math.radians(SLANT))


def pt(x, y):
    # skewX around the canvas centre, like the mockup's transform
    return (x - (y - 512) * skew, y)


def fmt(points):
    return "M" + " L".join(f"{x:.1f},{y:.1f}" for x, y in (pt(*p) for p in points)) + " Z"


def digit(cx, on):
    x, y, half, m = cx - W / 2, 512 - H / 2, H / 2, T / 2

    def h(sx, sy):
        l, r = sx + G, sx + W - G
        return [(l, sy), (l + m, sy - m), (r - m, sy - m), (r, sy), (r - m, sy + m), (l + m, sy + m)]

    def v(sx, sy):
        tp, bt = sy + G, sy + half - G
        return [(sx, tp), (sx + m, tp + m), (sx + m, bt - m), (sx, bt), (sx - m, bt - m), (sx - m, tp + m)]

    segs = {"a": h(x, y), "g": h(x, y + half), "d": h(x, y + H),
            "f": v(x, y), "b": v(x + W, y), "e": v(x, y + half), "c": v(x + W, y + half)}
    lit = [fmt(p) for k, p in segs.items() if k in on]
    unlit = [fmt(p) for k, p in segs.items() if k not in on]
    return lit, unlit


off = (W + GAP) / 2
l1, u1 = digit(512 - off, L)
l2, u2 = digit(512 + off, S)
lit, unlit = " ".join(l1 + l2), " ".join(u1 + u2)
json.dump({"lit": lit, "unlit": unlit}, open(f"{out}/mark.json", "w"))

PAPER = dict(bg="#faf8f2", lit="#0b0b0b", dim="#e6e3da")
NIGHT = dict(bg="#0b0b0b", lit="#faf8f2", dim="#242424")
TINTED = dict(bg="#000000", lit="#ffffff", dim="#2a2a2a")


def icon(p, radius=0):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">'
            f'<rect width="1024" height="1024" rx="{radius}" fill="{p["bg"]}"/>'
            f'<path d="{unlit}" fill="{p["dim"]}"/><path d="{lit}" fill="{p["lit"]}"/></svg>\n')


for name, p in (("light", PAPER), ("dark", NIGHT), ("tinted", TINTED)):
    open(f"{out}/icon-{name}.svg", "w").write(icon(p))

# Favicon follows the browser's color scheme.
open(f"{out}/favicon.svg", "w").write(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">\n'
    "  <style>\n"
    f"    .bg {{ fill: {PAPER['bg']}; }} .off {{ fill: {PAPER['dim']}; }} .on {{ fill: {PAPER['lit']}; }}\n"
    "    @media (prefers-color-scheme: dark) {\n"
    f"      .bg {{ fill: {NIGHT['bg']}; }} .off {{ fill: {NIGHT['dim']}; }} .on {{ fill: {NIGHT['lit']}; }}\n"
    "    }\n"
    "  </style>\n"
    '  <rect class="bg" width="1024" height="1024" rx="224"/>\n'
    f'  <path class="off" d="{unlit}"/>\n'
    f'  <path class="on" d="{lit}"/>\n'
    "</svg>\n")
print("ok", len(lit), len(unlit))
