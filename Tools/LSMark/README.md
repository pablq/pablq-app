# LS mark

`gen_mark.py` draws the slanted seven-segment "LS" mark used for the app icons
and for pablq.website's favicon and header logo. It's not part of the Xcode
build; run it by hand when the mark changes.

```sh
python3 Tools/LSMark/gen_mark.py /tmp/ls-mark
```

It writes, into the folder you pass:

| File | Used for |
|---|---|
| `icon-light.svg` | iOS app icon, default appearance (ink on cream) |
| `icon-dark.svg` | iOS dark app icon and the watch icon (cream on ink) |
| `icon-tinted.svg` | iOS tinted app icon |
| `favicon.svg` | pablq.website `public/favicon.svg` (switches with light/dark) |
| `mark.json` | lit and unlit path data, pasted into the website header in `public/index.html` |

Shape and colors are constants at the top of the script: `W`, `H`, `T` (bar
thickness), `GAP`, `SLANT` (degrees), and the `PAPER`, `NIGHT` and `TINTED` palettes.

## Making the 1024px PNGs

App icons must be 1024 x 1024 PNGs with no transparency. Any browser screenshot
of the SVG at that size works, for example headless Chrome:

```sh
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless \
  --window-size=1024,1024 --screenshot=AppIcon.png /tmp/ls-mark/icon-light.svg
```

Then copy them into the asset catalogs:

- `LatestScores/Assets.xcassets/AppIcon.appiconset/` as `AppIcon.png`
  (light), `AppIcon-Dark.png` and `AppIcon-Tinted.png`
- `LatestScoresWatch/Assets.xcassets/AppIcon.appiconset/AppIcon.png` (dark)

Check with `sips -g hasAlpha AppIcon.png` that the PNG reports `hasAlpha: no`.
