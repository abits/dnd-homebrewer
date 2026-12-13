"""Erzeugt die Testbilder des Beispiel-Vaults (Karten, Illustrationen, Cover).

Aufruf: python3 examples/vault/assets/_generate.py  (braucht Pillow)
Die Bilder sind absichtlich schlicht: sie testen Einbindung, Größe und Platzierung, nicht Kunst.
"""
import math
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

OUT = Path(__file__).parent
PARCHMENT = (238, 224, 196)
INK = (58, 40, 28)
RED = (122, 32, 13)
random.seed(42)


def font(size, bold=False):
    name = "DejaVuSerif-Bold.ttf" if bold else "DejaVuSerif.ttf"
    try:
        return ImageFont.truetype(name, size)
    except OSError:
        return ImageFont.load_default()


def dungeon_map():
    """Turmkeller im Raster, 6 nummerierte Räume, für Spaltenbreite."""
    cell, cols, rows = 40, 20, 24
    img = Image.new("RGB", (cols * cell, rows * cell), PARCHMENT)
    d = ImageDraw.Draw(img)
    for x in range(0, cols * cell, cell):
        d.line([(x, 0), (x, rows * cell)], fill=(210, 195, 165))
    for y in range(0, rows * cell, cell):
        d.line([(0, y), (cols * cell, y)], fill=(210, 195, 165))
    rooms = {1: (2, 2, 6, 5), 2: (11, 2, 7, 6), 3: (2, 10, 5, 6), 4: (9, 11, 9, 5), 5: (3, 19, 6, 4), 6: (12, 18, 6, 5)}
    corridors = [(5, 7, 5, 10), (8, 4, 11, 4), (14, 8, 14, 11), (7, 13, 9, 13), (5, 16, 5, 19), (14, 16, 14, 18)]
    for x1, y1, x2, y2 in corridors:
        d.line([((x1 + .5) * cell, (y1 + .5) * cell), ((x2 + .5) * cell, (y2 + .5) * cell)], fill=INK, width=cell - 8)
    for n, (x, y, w, h) in rooms.items():
        box = [x * cell, y * cell, (x + w) * cell, (y + h) * cell]
        d.rectangle(box, fill=(250, 244, 230), outline=INK, width=4)
        d.text(((x + w / 2) * cell, (y + h / 2) * cell), str(n), fill=RED, font=font(48, True), anchor="mm")
    d.text((cols * cell - 20, rows * cell - 20), "1 Feld = 5 ft.", fill=INK, font=font(22), anchor="rd")
    img.save(OUT / "turm-keller.png")


def region_map():
    """Querformat-Regionalkarte mit Küste, Fluss und Orten, für volle Breite."""
    w, h = 1600, 900
    img = Image.new("RGB", (w, h), (120, 150, 170))
    d = ImageDraw.Draw(img)
    coast = [(0, h)]
    for x in range(0, w + 1, 20):
        coast.append((x, 320 + 90 * math.sin(x / 170) + random.randint(-25, 25)))
    coast.append((w, h))
    d.polygon(coast, fill=PARCHMENT)
    for _ in range(40):  # Wald
        x, y = random.randint(900, 1500), random.randint(500, 850)
        d.polygon([(x, y - 22), (x - 14, y + 10), (x + 14, y + 10)], fill=(70, 100, 60))
    river = [(250 + 60 * math.sin(t / 3), 400 + t * 25) for t in range(20)]
    d.line(river, fill=(120, 150, 170), width=10)
    places = {"Aschenfurt": (330, 560), "Turm der Asche": (1180, 420), "Rabenkreuz": (700, 760)}
    for name, (x, y) in places.items():
        d.ellipse([x - 12, y - 12, x + 12, y + 12], fill=RED, outline=INK, width=3)
        d.text((x + 20, y), name, fill=INK, font=font(34, True), anchor="lm")
    d.line([(330, 560), (700, 760), (1180, 420)], fill=INK, width=4, joint="curve")
    d.text((w - 30, 30), "N ↑", fill=INK, font=font(40, True), anchor="ra")
    img.filter(ImageFilter.SMOOTH).save(OUT / "region-karte.png")


def illustration(name, title, size, hue):
    """Platzhalter-Illustration: Farbverlauf, Silhouette, Titel."""
    w, h = size
    img = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(img)
    for y in range(h):
        t = y / h
        d.line([(0, y), (w, y)], fill=tuple(int(c * (1 - t) + 30 * t) for c in hue))
    d.ellipse([w * .3, h * .25, w * .7, h * .75], fill=(25, 20, 18))
    d.polygon([(w * .38, h * .3), (w * .3, h * .1), (w * .45, h * .27)], fill=(25, 20, 18))
    d.polygon([(w * .62, h * .3), (w * .7, h * .1), (w * .55, h * .27)], fill=(25, 20, 18))
    d.ellipse([w * .42, h * .42, w * .47, h * .47], fill=(230, 60, 20))
    d.ellipse([w * .53, h * .42, w * .58, h * .47], fill=(230, 60, 20))
    d.text((w / 2, h * .9), title, fill=(245, 235, 215), font=font(int(h / 14), True), anchor="mm")
    img.save(OUT / name, quality=90)


if __name__ == "__main__":
    dungeon_map()
    region_map()
    illustration("goblin-hexer.jpg", "Goblin-Hexer", (800, 1000), (90, 120, 70))
    illustration("aschendrache.jpg", "Aschendrache", (1600, 900), (140, 60, 30))
    illustration("cover.jpg", "Der Turm der Asche", (1700, 2200), (110, 40, 30))
    illustration("amulett.png", "Amulett", (400, 400), (160, 140, 60))
