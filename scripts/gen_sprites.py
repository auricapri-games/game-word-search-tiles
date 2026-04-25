"""Generate sprites for Caca Palavras (game-word-search-tiles).

Theme: natureza_tropical (from lib/ds/app_colors.dart).
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

OUT = Path(__file__).resolve().parent.parent / "assets" / "sprites"
OUT.mkdir(parents=True, exist_ok=True)

PRIMARY = (45, 206, 137, 255)
SECONDARY = (255, 209, 102, 255)
BACKGROUND = (5, 61, 42, 255)
BACKGROUND_ALT = (10, 110, 71, 255)
TEXT = (241, 250, 238, 255)
ACCENT = (239, 71, 111, 255)

TILE_SIZE = 60


def _find_font(size):
    candidates = [
        "/usr/share/fonts/truetype/dejavu/DejaVu-Sans-Bold.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
        "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
        "/usr/share/fonts/TTF/DejaVuSans-Bold.ttf",
    ]
    for path in candidates:
        if Path(path).exists():
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def _draw_tile(fill_top, fill_bottom, border, letter, text_color, glow=None):
    canvas = Image.new("RGBA", (TILE_SIZE + 8, TILE_SIZE + 8), (0, 0, 0, 0))

    shadow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    shd = ImageDraw.Draw(shadow)
    shd.rounded_rectangle(
        [4, 8, TILE_SIZE + 4, TILE_SIZE + 6],
        radius=12,
        fill=(0, 0, 0, 110),
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(3))
    canvas.alpha_composite(shadow)

    if glow is not None:
        gl = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
        gld = ImageDraw.Draw(gl)
        gld.rounded_rectangle(
            [2, 2, TILE_SIZE + 6, TILE_SIZE + 6],
            radius=14,
            fill=glow,
        )
        gl = gl.filter(ImageFilter.GaussianBlur(5))
        canvas.alpha_composite(gl)

    body = Image.new("RGBA", (TILE_SIZE, TILE_SIZE), (0, 0, 0, 0))
    bd = ImageDraw.Draw(body)
    for y in range(TILE_SIZE):
        t = y / max(1, TILE_SIZE - 1)
        r = int(fill_top[0] * (1 - t) + fill_bottom[0] * t)
        g = int(fill_top[1] * (1 - t) + fill_bottom[1] * t)
        b = int(fill_top[2] * (1 - t) + fill_bottom[2] * t)
        bd.line([(0, y), (TILE_SIZE, y)], fill=(r, g, b, 255))
    mask = Image.new("L", (TILE_SIZE, TILE_SIZE), 0)
    md = ImageDraw.Draw(mask)
    md.rounded_rectangle([0, 0, TILE_SIZE - 1, TILE_SIZE - 1], radius=12, fill=255)
    body.putalpha(mask)
    canvas.alpha_composite(body, dest=(4, 2))

    front = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    fd = ImageDraw.Draw(front)
    fd.rounded_rectangle(
        [4, 2, 4 + TILE_SIZE - 1, 2 + TILE_SIZE - 1],
        radius=12,
        outline=border,
        width=2,
    )
    fd.rounded_rectangle(
        [8, 6, TILE_SIZE, 14],
        radius=8,
        fill=(255, 255, 255, 38),
    )
    canvas.alpha_composite(front)

    if letter:
        font = _find_font(34)
        ld = ImageDraw.Draw(canvas)
        bbox = ld.textbbox((0, 0), letter, font=font)
        tw = bbox[2] - bbox[0]
        th = bbox[3] - bbox[1]
        tx = 4 + (TILE_SIZE - tw) / 2 - bbox[0]
        ty = 2 + (TILE_SIZE - th) / 2 - bbox[1]
        ld.text((tx + 1, ty + 2), letter, font=font, fill=(0, 0, 0, 110))
        ld.text((tx, ty), letter, font=font, fill=text_color)

    return canvas


def gen_letter_tiles():
    for code in range(ord("A"), ord("Z") + 1):
        letter = chr(code)
        img = _draw_tile(
            fill_top=(255, 252, 230, 255),
            fill_bottom=SECONDARY,
            border=(122, 90, 30, 255),
            letter=letter,
            text_color=BACKGROUND,
        )
        img.save(OUT / "tile_{}.png".format(letter.lower()))
    print("[ok] 26 letter tiles -> {}".format(OUT))


def gen_state_tiles():
    selected = _draw_tile(
        fill_top=(140, 245, 190, 255),
        fill_bottom=PRIMARY,
        border=(255, 255, 255, 255),
        letter=None,
        text_color=TEXT,
        glow=(45, 206, 137, 200),
    )
    selected.save(OUT / "tile_selected.png")

    found = _draw_tile(
        fill_top=(60, 130, 100, 255),
        fill_bottom=(20, 70, 50, 255),
        border=(45, 206, 137, 255),
        letter=None,
        text_color=TEXT,
        glow=(45, 206, 137, 110),
    )
    found.save(OUT / "tile_found.png")

    blank = _draw_tile(
        fill_top=(20, 90, 60, 255),
        fill_bottom=(8, 48, 32, 255),
        border=(15, 110, 70, 255),
        letter=None,
        text_color=TEXT,
    )
    blank.save(OUT / "tile_blank.png")
    print("[ok] state tiles (selected, found, blank)")


def gen_target_card():
    w, h = 200, 44
    canvas = Image.new("RGBA", (w + 6, h + 8), (0, 0, 0, 0))
    shadow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle([3, 5, w + 3, h + 5], radius=h // 2, fill=(0, 0, 0, 130))
    shadow = shadow.filter(ImageFilter.GaussianBlur(3))
    canvas.alpha_composite(shadow)
    body = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    bd = ImageDraw.Draw(body)
    for y in range(h):
        t = y / max(1, h - 1)
        r = int(255 * (1 - t) + SECONDARY[0] * t)
        g = int(252 * (1 - t) + SECONDARY[1] * t)
        b = int(230 * (1 - t) + SECONDARY[2] * t)
        bd.line([(0, y), (w, y)], fill=(r, g, b, 255))
    mask = Image.new("L", (w, h), 0)
    md = ImageDraw.Draw(mask)
    md.rounded_rectangle([0, 0, w - 1, h - 1], radius=h // 2, fill=255)
    body.putalpha(mask)
    canvas.alpha_composite(body, dest=(3, 2))
    front = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    fd = ImageDraw.Draw(front)
    fd.rounded_rectangle(
        [3, 2, 3 + w - 1, 2 + h - 1],
        radius=h // 2,
        outline=(122, 90, 30, 255),
        width=2,
    )
    canvas.alpha_composite(front)
    canvas.save(OUT / "target_word_card.png")
    print("[ok] target_word_card.png")


def gen_mascot():
    size = 200
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))

    shadow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.ellipse([28, 168, 172, 196], fill=(0, 0, 0, 140))
    shadow = shadow.filter(ImageFilter.GaussianBlur(6))
    img.alpha_composite(shadow)

    body = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    bdraw = ImageDraw.Draw(body)
    for y in range(size):
        t = y / (size - 1)
        r = int(28 * (1 - t) + 10 * t)
        g = int(28 * (1 - t) + 10 * t)
        b = int(28 * (1 - t) + 10 * t)
        bdraw.line([(0, y), (size, y)], fill=(r, g, b, 255))
    bmask = Image.new("L", (size, size), 0)
    bd = ImageDraw.Draw(bmask)
    bd.ellipse([35, 50, 165, 175], fill=255)
    bd.ellipse([55, 25, 145, 110], fill=255)
    body.putalpha(bmask)
    img.alpha_composite(body)

    belly = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    bdraw = ImageDraw.Draw(belly)
    bdraw.ellipse([60, 95, 140, 168], fill=(255, 252, 230, 255))
    img.alpha_composite(belly)

    beak = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    bd = ImageDraw.Draw(beak)
    bd.polygon([(140, 55), (188, 70), (188, 95), (140, 90)], fill=SECONDARY)
    bd.polygon([(140, 75), (188, 92), (185, 100), (140, 92)], fill=ACCENT)
    img.alpha_composite(beak)
    d = ImageDraw.Draw(img)
    d.line([(140, 84), (185, 90)], fill=(80, 30, 30, 255), width=2)

    d.ellipse([95, 50, 125, 80], fill=TEXT)
    d.ellipse([105, 56, 121, 74], fill=(15, 15, 15, 255))
    d.ellipse([110, 60, 116, 66], fill=TEXT)

    wd = ImageDraw.Draw(img)
    wd.chord([45, 90, 105, 160], start=20, end=210, fill=(40, 40, 40, 255))
    wd.chord([55, 100, 100, 150], start=30, end=200, fill=PRIMARY)

    d.line([(85, 170), (75, 188)], fill=SECONDARY, width=5)
    d.line([(115, 170), (125, 188)], fill=SECONDARY, width=5)

    img.save(OUT / "mascot_toucan.png")
    print("[ok] mascot_toucan.png")


def gen_leaf():
    w, h = 160, 180
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.polygon(
        [
            (80, 5),
            (140, 50),
            (155, 130),
            (95, 175),
            (40, 150),
            (10, 80),
            (40, 30),
        ],
        fill=PRIMARY,
    )
    d.line([(80, 10), (90, 170)], fill=(15, 60, 35, 255), width=3)
    for y in range(25, 165, 22):
        offset = int(35 * (1 - abs(y - 90) / 90))
        d.line([(85, y), (85 + offset, y - 8)], fill=(15, 60, 35, 200), width=2)
        d.line([(85, y), (85 - offset, y - 8)], fill=(15, 60, 35, 200), width=2)
    img.save(OUT / "leaf.png")
    print("[ok] leaf.png")


def gen_logo():
    w, h = 360, 100
    canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    font = _find_font(42)
    d = ImageDraw.Draw(canvas)
    text = "CACA PALAVRAS"
    bbox = d.textbbox((0, 0), text, font=font)
    tw = bbox[2] - bbox[0]
    tx = (w - tw) / 2 - bbox[0]
    ty = 24
    d.text((tx + 2, ty + 4), text, font=font, fill=(0, 0, 0, 180))
    for dx in (-2, -1, 1, 2):
        for dy in (-2, -1, 1, 2):
            d.text((tx + dx, ty + dy), text, font=font, fill=BACKGROUND)
    d.text((tx, ty), text, font=font, fill=SECONDARY)
    canvas.save(OUT / "logo.png")
    print("[ok] logo.png")


if __name__ == "__main__":
    gen_letter_tiles()
    gen_state_tiles()
    gen_target_card()
    gen_mascot()
    gen_leaf()
    gen_logo()
    print("All sprites written to {}".format(OUT))
