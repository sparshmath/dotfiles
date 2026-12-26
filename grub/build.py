#!/usr/bin/env python3
"""Builds ./theme (fonts, images, theme.txt) and preview.png."""
import os, struct
from PIL import Image, ImageDraw, ImageFont

HOME = os.path.expanduser("~")
INTER = HOME + "/.local/share/fonts/Inter/Inter-Medium.ttf"
HEAD = HOME + "/.local/share/fonts/Inter/Inter-Regular.ttf"
W, H = 1920, 1080
FG, DIM, PINK = (248, 248, 242), (163, 160, 184), (255, 121, 198)
X, TOP, ITEM, GAP, PAD = 660, 470, 60, 10, 28   # text column, first row, rows
os.makedirs("theme", exist_ok=True)

def pf2(path, size, name):
    """GRUB's PF2 bitmap font format (1 bit per pixel)."""
    font = ImageFont.truetype(INTER, size)
    asc, desc = font.getmetrics()
    glyphs, maxw, maxh = [], 0, 0
    for cp in [*range(32, 127), 0x2013, 0x2014, 0x2026]:
        ch = chr(cp)
        x0, y0, x1, y1 = font.getbbox(ch, mode="1", anchor="ls")
        w, h = max(x1 - x0, 0), max(y1 - y0, 0)
        bits = b""
        if w and h:
            im = Image.new("1", (w, h), 0)
            ImageDraw.Draw(im).text((-x0, -y0), ch, 1, font=font, anchor="ls")
            n = 0
            for p in im.convert("L").tobytes():
                n = n << 1 | bool(p)
            nbytes = (w * h + 7) // 8
            bits = (n << (nbytes * 8 - w * h)).to_bytes(nbytes, "big")
        adv = round(font.getlength(ch, mode="1"))
        glyphs.append((cp, struct.pack(">HHhhh", w, h, x0, -y1, adv) + bits))
        maxw, maxh = max(maxw, w), max(maxh, h)
    sec = lambda tag, data: tag + struct.pack(">I", len(data)) + data
    u16 = lambda v: struct.pack(">H", v)
    head = sec(b"FILE", b"PFF2") + sec(b"NAME", name.encode() + b"\0")
    head += sec(b"FAMI", b"Inter\0") + sec(b"WEIG", b"normal\0") + sec(b"SLAN", b"normal\0")
    for tag, v in [(b"PTSZ", size), (b"MAXW", maxw), (b"MAXH", maxh), (b"ASCE", asc), (b"DESC", desc)]:
        head += sec(tag, u16(v))
    offset = len(head) + 8 + 9 * len(glyphs) + 8
    index = data = b""
    for cp, g in glyphs:
        index += struct.pack(">IBI", cp, 0, offset + len(data))
        data += g
    with open(path, "wb") as f:
        f.write(head + sec(b"CHIX", index) + b"DATA\xff\xff\xff\xff" + data)

pf2("theme/inter-24.pf2", 24, "Inter Menu 24")

def word(text, size):
    font = ImageFont.truetype(HEAD, size)
    l, t, r, b = font.getbbox(text, anchor="ls")
    im = Image.new("RGBA", (r - l, b - t))
    ImageDraw.Draw(im).text((-l, -t), text, FG, font=font, anchor="ls")
    return im, t
logo, rise = word("fedora", 92)
logo.save("theme/logo.png")

# Selected row: a rounded translucent pill with a pink marker, cut into three slices
S, MID = 4, 8
pill = Image.new("RGBA", ((2 * PAD + MID) * S, ITEM * S))
p = ImageDraw.Draw(pill)
p.rounded_rectangle([0, 0, pill.width - 1, pill.height - 1], 14 * S, fill=(248, 248, 242, 26))
p.rounded_rectangle([10 * S, 18 * S, 14 * S, 42 * S], 2 * S, fill=PINK + (255,))
pill = pill.resize((2 * PAD + MID, ITEM), Image.LANCZOS)
for part, a, b in [("w", 0, PAD), ("c", PAD, PAD + MID), ("e", PAD + MID, 2 * PAD + MID)]:
    pill.crop((a, 0, b, ITEM)).save(f"theme/select_{part}.png")

MW = 660
open("theme/theme.txt", "w").write(f'''title-text: ""
desktop-color: "#000000"
terminal-left: "0"
terminal-top: "0"
terminal-width: "100%"
terminal-height: "100%"
terminal-border: "0"
terminal-font: "Inter Menu 24"

+ image {{
  left = {X}
  top = {400 + rise}
  width = {logo.width}
  height = {logo.height}
  file = "logo.png"
}}

+ boot_menu {{
  left = {X - PAD}
  top = {TOP}
  width = {MW}
  height = 300
  item_font = "Inter Menu 24"
  item_color = "#a3a0b8"
  selected_item_color = "#f8f8f2"
  item_height = {ITEM}
  item_spacing = {GAP}
  item_padding = 0
  icon_width = 0
  icon_height = 0
  item_icon_space = 0
  selected_item_pixmap_style = "select_*.png"
  scrollbar = false
}}

+ progress_bar {{
  id = "__timeout__"
  left = {X}
  top = 780
  width = 200
  height = 4
  fg_color = "#ff79c6"
  bg_color = "#44475a"
  border_color = "#44475a"
  text = ""
}}
''')

# Approximate preview (text drawn 1-bit, as GRUB draws it)
pv = Image.new("RGBA", (W, H), "black")
pv.alpha_composite(logo, (X, 400 + rise))
pv.alpha_composite(pill.crop((0, 0, PAD, ITEM)), (X - PAD, TOP))
pv.alpha_composite(pill.crop((PAD, 0, PAD + MID, ITEM)).resize((MW - 2 * PAD, ITEM)), (X, TOP))
pv.alpha_composite(pill.crop((PAD + MID, 0, 2 * PAD + MID, ITEM)), (X - PAD + MW - PAD, TOP))
d = ImageDraw.Draw(pv)
d.fontmode = "1"
f = ImageFont.truetype(INTER, 24)
for i, t in enumerate(["Fedora Linux 45.20261222.0 (Silverblue) (ostree:0)",
                       "Fedora Linux 45.1.4 (Silverblue) (ostree:1)", "UEFI Firmware Settings"]):
    d.text((X, TOP + i * (ITEM + GAP) + ITEM // 2), t, FG if i == 0 else DIM, font=f, anchor="lm")
d.rectangle([X, 780, X + 199, 783], fill=(68, 71, 90))
d.rectangle([X, 780, X + 120, 783], fill=PINK)
pv.convert("RGB").save("preview.png")

# Password screen (Plymouth)
import glob, shutil
P = "plymouth"
shutil.rmtree(P, ignore_errors=True)
shutil.copytree("/usr/share/plymouth/themes/spinner", P, ignore=shutil.ignore_patterns("*.plymouth"))
def rounded(w, h, r, **kw):
    im = Image.new("RGBA", (w * S, h * S))
    ImageDraw.Draw(im).rounded_rectangle([0, 0, w * S - 1, h * S - 1], r * S, **kw)
    return im.resize((w, h), Image.LANCZOS)
rounded(360, 52, 14, fill=(24, 24, 28, 255), outline=(70, 70, 82, 255), width=S).save(P + "/entry.png")
rounded(10, 10, 5, fill=FG + (255,)).save(P + "/bullet.png")
Image.new("RGBA", (1, 1)).save(P + "/lock.png")
logo.save(P + "/watermark.png")
modes = "".join(f"\n[{m}]\nUseEndAnimation=false\nUseFirmwareBackground=false\n" for m in ("boot-up", "shutdown", "reboot"))
open(P + "/minimal.plymouth", "w").write('''[Plymouth Theme]
Name=minimal
Description=Black, minimal
ModuleName=two-step

[two-step]
Font=Cantarell 12
TitleFont=Cantarell Light 30
ImageDir=/etc/plymouth/themes/minimal
DialogHorizontalAlignment=.5
DialogVerticalAlignment=.55
HorizontalAlignment=.5
VerticalAlignment=.7
WatermarkHorizontalAlignment=.5
WatermarkVerticalAlignment=.38
Transition=none
BackgroundStartColor=0x000000
BackgroundEndColor=0x000000
DialogClearsFirmwareBackground=false
MessageBelowAnimation=true
''' + modes)

pw = Image.new("RGBA", (W, H), "black")
pw.alpha_composite(logo, ((W - logo.width) // 2, int((H - logo.height) * .38)))
entry = Image.open(P + "/entry.png")
ex, ey = (W - entry.width) // 2, int((H - entry.height) * .55)
pw.alpha_composite(entry, (ex, ey))
dot = Image.open(P + "/bullet.png")
for i in range(8):
    pw.alpha_composite(dot, (ex + 18 + i * 18, ey + 21))
pw.convert("RGB").save("preview-password.png")
