"""Makes the App Store header and search-result images from the LS mark.

Usage:
  python3 Tools/LSMark/gen_mark.py /tmp/ls-mark
  python3 Tools/LSMark/gen_promo.py /tmp/ls-mark <iphone screenshot> <output folder>

Needs ImageMagick (`magick`) and SF Pro Display (/Library/Fonts).

Writes:
  universal-16x9.png      5244 x 2950  mark over "Just the scores."
  header-21x9.png         3840 x 1646  mark beside "Just the / scores."
  search-results-3x2.png  3840 x 2560  mark, "Today's scores. / Your teams first." and the iPhone
"""
import json, os, subprocess, sys, tempfile

mark_dir, screenshot, out = sys.argv[1:4]
os.makedirs(out, exist_ok=True)
mark = json.load(open(f"{mark_dir}/mark.json"))
tmp = tempfile.mkdtemp()

# Two tones, as on the app and website: cream on near-black.
INK, CREAM, MUTED = "#0b0b0b", "#faf8f2", "#8f8c85"
UNLIT, PATTERN = "#242424", "#121212"
FONT = "/Library/Fonts/SF-Pro-Display-Bold.otf"

# The mark's drawn extent inside its 1024 box (from gen_mark.py's geometry).
MX0, MY0, MX1, MY1 = 129, 225, 895, 799


def run(*args):
    subprocess.run(["magick", *args], check=True)


def mark_svg(x, y, height, lit=CREAM, unlit=UNLIT):
    """The LS mark with its drawn top-left at (x, y), `height` pixels tall."""
    s = height / (MY1 - MY0)
    t = f'transform="translate({x - MX0 * s:.1f},{y - MY0 * s:.1f}) scale({s:.5f})"'
    return (f'<path {t} fill="{unlit}" d="{mark["unlit"]}"/>'
            f'<path {t} fill="{lit}" d="{mark["lit"]}"/>')


def pattern_svg(w, h, digit_height):
    """Rows of unlit "88" digits, barely lighter than the background."""
    s = digit_height / (MY1 - MY0)
    both = mark["lit"] + " " + mark["unlit"]
    step_x, step_y = 1024 * s * 0.92, digit_height * 1.55
    tiles, row, y = [], 0, -digit_height * 0.4
    while y < h:
        x = -(row % 2) * step_x / 2 - MX0 * s
        while x < w:
            tiles.append(f'<path transform="translate({x:.1f},{y - MY0 * s:.1f}) scale({s:.5f})" d="{both}"/>')
            x += step_x
        y += step_y
        row += 1
    return f'<g fill="{PATTERN}">{"".join(tiles)}</g>'


def canvas(name, w, h, body):
    """Renders background, pattern and shapes to a PNG; text is added after."""
    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">'
           f'<rect width="{w}" height="{h}" fill="{INK}"/>{pattern_svg(w, h, h * 0.075)}{body}</svg>')
    path = f"{tmp}/{name}.svg"
    open(path, "w").write(svg)
    png = f"{tmp}/{name}.png"
    run("-density", "96", path, "-alpha", "off", png)
    return png


def text_line(parts, size):
    """One line of text in two tones, e.g. [("Just the ", MUTED), ("scores.", CREAM)]."""
    # Untrimmed labels in one font and size share a height and baseline, so they
    # line up when appended; a trailing space becomes a transparent spacer.
    args = []
    for words, color in parts:
        args += ["(", "-background", "none", "-fill", color, "-font", FONT,
                 "-pointsize", str(size), f"label:{words.rstrip()}", ")"]
        if words.endswith(" "):
            # +size so the next label isn't squeezed into the spacer's size.
            args += ["(", "-size", f"{int(size * 0.27)}x1", "xc:none", "+size", ")"]
    line = f"{tmp}/line{abs(hash(tuple(parts)))}_{size}.png"
    run(*args, "-background", "none", "-gravity", "north", "+append", line)
    return line


def place(base, overlay, x, y, out_path, center_x=False):
    if center_x:
        w = int(subprocess.run(["magick", "identify", "-format", "%w", overlay],
                               capture_output=True, text=True, check=True).stdout)
        x = x - w // 2
    run(base, overlay, "-geometry", f"+{int(x)}+{int(y)}", "-composite", out_path)


def mark_width(height):
    return height * (MX1 - MX0) / (MY1 - MY0)


# Universal 16:9 - mark centred over one line of text, in the upper half.
W, H = 5244, 2950
mh = H * 0.20
png = canvas("universal", W, H, mark_svg((W - mark_width(mh)) / 2, H * 0.22, mh))
size = int(H * 0.058)
place(png, text_line([("Just the ", MUTED), ("scores.", CREAM)], size), W / 2, H * 0.45,
      f"{out}/universal-16x9.png", center_x=True)

# Header 21:9 - mark on the left, two lines of text beside it.
W, H = 3840, 1646
mh = H * 0.31
mx = W * 0.285
png = canvas("header", W, H, mark_svg(mx, H * 0.34, mh))
size = int(H * 0.083)
tx = mx + mark_width(mh) + W * 0.02
place(png, text_line([("Just the", MUTED)], size), tx, H * 0.415, f"{tmp}/header-a.png")
place(f"{tmp}/header-a.png", text_line([("scores.", CREAM)], size), tx, H * 0.415 + size * 1.2,
      f"{out}/header-21x9.png")

# Search results 3:2 - mark and two lines on the left, the iPhone on the right.
W, H = 3840, 2560
mh = H * 0.15
tx = W * 0.228
size = int(H * 0.062)
phone_w = int(W * 0.13)
screen_w = phone_w - 28
screen_h = int(screen_w * 2622 / 1206)
phone_h = screen_h + 28
px, py = int(W * 0.64), int((H - phone_h) / 2)
frame = (f'<rect x="{px}" y="{py}" width="{phone_w}" height="{phone_h}" rx="{phone_w * 0.17:.0f}" '
         f'fill="#1c1c1c" stroke="#2e2e2e" stroke-width="4"/>')
png = canvas("search", W, H, mark_svg(tx + W * 0.008, H * 0.315, mh) + frame)
shot = f"{tmp}/screen.png"
radius = int(screen_w * 0.155)
run(screenshot, "-resize", f"{screen_w}x{screen_h}!",
    "(", "-size", f"{screen_w}x{screen_h}", "xc:none", "-fill", "white",
    "-draw", f"roundrectangle 0,0,{screen_w - 1},{screen_h - 1},{radius},{radius}", ")",
    "-compose", "DstIn", "-composite", shot)
place(png, shot, px + 14, py + 14, f"{tmp}/search-a.png")
place(f"{tmp}/search-a.png", text_line([("Today's scores.", MUTED)], size), tx, H * 0.505, f"{tmp}/search-b.png")
place(f"{tmp}/search-b.png", text_line([("Your teams first.", CREAM)], size), tx, H * 0.505 + size * 1.2,
      f"{out}/search-results-3x2.png")

for name in ("universal-16x9", "header-21x9", "search-results-3x2"):
    run(f"{out}/{name}.png", "-alpha", "off", f"PNG24:{out}/{name}.png")
print("ok")
