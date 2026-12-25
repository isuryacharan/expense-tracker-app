"""Draws the app icon with the same light as shaders/bubble.frag, and writes it into android/.

Needs numpy, Pillow and fontTools. Run from the project folder: python tool/icon/draw.py
Pass a file name to only draw a preview of the options.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

FONT = 'assets/fonts/InterTight-700.ttf'
RES = Path('android/app/src/main/res')
DP = 108  # An adaptive icon. Phones crop it to a shape of 72, and only the middle 66 is always seen.

BLUE, ORANGE, PINK, TEAL = (74, 108, 240), (240, 134, 40), (224, 74, 124), (18, 160, 147)
# x, y, radius, colour, from the back to the front.
CLUSTER = [(71.5, 36, 8.5, PINK), (36.5, 69.5, 10.5, ORANGE), (73, 70, 6.5, TEAL), (54.5, 52, 22.5, BLUE)]
SINGLE = [(54, 54, 29, BLUE)]
LIGHT = ((255, 214, 196), (190, 208, 255))
DARK = ((58, 30, 52), (14, 30, 66))
OPTIONS = {'A': (CLUSTER, LIGHT), 'B': (CLUSTER, DARK), 'C': (SINGLE, DARK)}
CHOSEN = 'A'


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def bubble(size, cx, cy, radius, colour, near):
    """RGBA of one bubble, in 0 to 1. See the shader for what each part is."""
    y, x = np.mgrid[0:size, 0:size] + 0.5
    qx, qy = x - cx, y - cy
    d = np.hypot(qx, qy) - radius
    cover = smooth(0.75, -0.75, d)
    vx, vy = qx / radius, qy / radius
    length = np.minimum(np.hypot(vx, vy), 1)
    z = np.sqrt(np.maximum(0, 1 - length**2))
    dx, dy = vx / np.maximum(length, 0.001), vy / np.maximum(length, 0.001)
    light = np.array([-0.52, -0.85]) / np.hypot(0.52, 0.85)
    l3 = np.array([*(light * 0.86), 0.52])
    l3 /= np.linalg.norm(l3)
    facing = np.maximum(dx * light[0] + dy * light[1], 0)
    leaving = np.maximum(-(dx * light[0] + dy * light[1]), 0)
    dot = vx * l3[0] + vy * l3[1] + z * l3[2]
    c = np.array(colour) / 255
    shade = smooth(0.08, 0.95, dot * 0.5 + 0.5)[..., None]
    rgb = (c * c * 0.62 + c * 0.10) * (1 - shade) + (c * 0.9 + 0.1) * shade
    rgb = rgb + (c * 0.82 + 0.18) * (leaving**2.2 * smooth(0.45, 1, length) * 0.5)[..., None]
    for ox, oy, _, tint in near:
        gap = np.hypot(ox - cx, oy - cy)
        toward = np.maximum((dx * (ox - cx) + dy * (oy - cy)) / gap, 0)
        rgb = rgb + np.array(tint) / 255 * (toward**5 * length**4 * 0.34)[..., None]
    rim = radius * 0.035
    white = (1 - z) ** 4 * 0.18 + np.maximum(dot, 0) ** 5 * 0.10
    white += smooth(0.70, 0.83, length) * (1 - smooth(0.88, 0.965, length)) * facing**5 * 0.34
    white += smooth(-rim * 1.6, -rim * 0.4, d) * (0.05 + 0.40 * facing**1.5 + 0.14 * leaving**3)
    return np.dstack([np.clip(rgb + white[..., None], 0, 1), cover])


def to_image(array):
    return Image.fromarray((np.clip(array, 0, 1) * 255 + 0.5).astype(np.uint8), 'RGBA')


def ground(size, colours):
    y, x = np.mgrid[0:size, 0:size] / size
    t = smooth(0.1, 0.95, x * 0.35 + y * 0.65)[..., None]
    rgb = (np.array(colours[0]) * (1 - t) + np.array(colours[1]) * t) / 255
    return to_image(np.dstack([rgb, np.ones((size, size))]))


def foreground(size, bubbles, dark):
    s = size * 3 / DP
    size *= 3
    scaled = [(x * s, y * s, r * s, c) for x, y, r, c in bubbles]
    image = Image.new('RGBA', (size, size))
    for i, (x, y, r, colour) in enumerate(scaled):
        shadow = Image.new('L', (size, size))
        ImageDraw.Draw(shadow).ellipse((x - r * 0.9, y - r * 0.62, x + r * 0.9, y + r * 1.14), fill=95 if dark else 80)
        shadow = shadow.filter(ImageFilter.GaussianBlur(r * 0.13))
        tint = Image.new('RGBA', (size, size), (12, 16, 60, 0) if not dark else (0, 0, 0, 0))
        tint.putalpha(shadow)
        image = Image.alpha_composite(image, tint)
        near = [other for j, other in enumerate(scaled) if j != i]
        image = Image.alpha_composite(image, to_image(bubble(size, x, y, r, colour, near)))
    x, y, r, _ = scaled[-1]
    font = ImageFont.truetype(FONT, int(r * 1.24))
    mark = Image.new('RGBA', (size, size))
    draw = ImageDraw.Draw(mark)
    box = draw.textbbox((0, 0), '₹', font=font)
    at = (x - (box[0] + box[2]) / 2, y - (box[1] + box[3]) / 2)
    draw.text((at[0], at[1] + r * 0.03), '₹', font=font, fill=(10, 16, 80, 90))
    mark = mark.filter(ImageFilter.GaussianBlur(r * 0.035))
    ImageDraw.Draw(mark).text(at, '₹', font=font, fill='white')
    return Image.alpha_composite(image, mark).resize((size // 3, size // 3), Image.LANCZOS)


def icon(size, option):
    """What a phone shows, before it crops the corners."""
    bubbles, colours = OPTIONS[option]
    full = round(size * DP / 72)
    image = Image.alpha_composite(ground(full, colours), foreground(full, bubbles, colours is DARK))
    edge = (full - size) // 2
    return image.crop((edge, edge, edge + size, edge + size))


def cropped(size, option, radius):
    mask = Image.new('L', (size * 4, size * 4))
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, size * 4 - 1, size * 4 - 1), radius * size * 4, fill=255)
    image = icon(size, option)
    image.putalpha(mask.resize((size, size), Image.LANCZOS))
    return image


def preview(path):
    sheet = Image.new('RGB', (1200, 640), (236, 238, 243))
    ImageDraw.Draw(sheet).rectangle((0, 470, 1200, 640), fill=(24, 26, 34))
    font = ImageFont.truetype(FONT, 34)
    for i, option in enumerate(OPTIONS):
        x = 60 + i * 380
        big = cropped(320, option, 0.27)
        sheet.paste(big, (x, 40), big)
        ImageDraw.Draw(sheet).text((x + 160, 410), option, font=font, fill=(20, 21, 26), anchor='mm')
        for j, (size, radius) in enumerate([(120, 0.5), (84, 0.27), (48, 0.5)]):
            small = cropped(size, option, radius)
            sheet.paste(small, (x + [0, 140, 244][j], 555 - size // 2), small)
    sheet.save(path)


def rupee_path(width, height, glyph_height, cx, cy):
    """The rupee sign as an SVG path, for drawings of a single colour."""
    from fontTools.pens.svgPathPen import SVGPathPen
    from fontTools.pens.boundsPen import BoundsPen
    from fontTools.pens.transformPen import TransformPen
    from fontTools.ttLib import TTFont

    glyphs = TTFont(FONT).getGlyphSet()
    glyph = glyphs[TTFont(FONT).getBestCmap()[ord('₹')]]
    bounds = BoundsPen(glyphs)
    glyph.draw(bounds)
    x0, y0, x1, y1 = bounds.bounds
    k = glyph_height / (y1 - y0)
    pen = SVGPathPen(glyphs, ntos=lambda v: f'{v:.2f}'.rstrip('0').rstrip('.'))
    glyph.draw(TransformPen(pen, (k, 0, 0, -k, cx - k * (x0 + x1) / 2, cy + k * (y0 + y1) / 2)))
    return pen.getCommands()


def circle(x, y, r):
    return f'M{x - r:g},{y:g}a{r:g},{r:g} 0 1,0 {2 * r:g},0a{r:g},{r:g} 0 1,0 {-2 * r:g},0z'


def vector(size, viewport, path):
    return f'''<!-- Made by tool/icon/draw.py. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="{size}dp"
    android:height="{size}dp"
    android:viewportWidth="{viewport}"
    android:viewportHeight="{viewport}">
    <path
        android:fillColor="#FFFFFFFF"
        android:fillType="evenOdd"
        android:pathData="{path}" />
</vector>
'''


def write():
    bubbles, colours = OPTIONS[CHOSEN]
    for name, scale in {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}.items():
        folder = RES / f'mipmap-{name}'
        cropped(int(48 * scale), CHOSEN, 0.27).save(folder / 'ic_launcher.png')
        size = int(DP * scale)
        foreground(size, bubbles, colours is DARK).save(folder / 'ic_launcher_foreground.png')
        ground(size, colours).convert('RGB').save(folder / 'ic_launcher_background.png')
    (RES / 'mipmap-anydpi-v26').mkdir(exist_ok=True)
    (RES / 'mipmap-anydpi-v26/ic_launcher.xml').write_text('''<!-- Made by tool/icon/draw.py. -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@drawable/ic_launcher_monochrome" />
</adaptive-icon>
''', newline='\n')
    x, y, r, _ = bubbles[-1]
    others = ''.join(circle(*other[:3]) for other in GAPPED)
    mono = others + circle(x, y, r) + rupee_path(DP, DP, r * 0.92, x, y)
    (RES / 'drawable/ic_launcher_monochrome.xml').write_text(vector(DP, DP, mono), newline='\n')
    small = circle(12, 12, 10) + rupee_path(24, 24, 10.5, 12, 12)
    (RES / 'drawable/ic_notification.xml').write_text(vector(24, 24, small), newline='\n')


# The small bubbles again, moved away from the big one, because a single colour can't overlap.
GAPPED = [(75.5, 31.5, 5), (32.5, 74.5, 6.5), (75, 72.5, 4)]

if __name__ == '__main__':
    preview(sys.argv[1]) if len(sys.argv) > 1 else write()
