#!/usr/bin/env python3
"""Generate all original dotos artwork from code (deterministic).

Output (into OUTDIR):
  svg/      logo, wordmarks, icons, wallpapers, login, boot screens, plymouth
  xfwm4/    window-manager themes "dotos" and "dotos-dark" (XPM + themerc)
  sounds/   startup.wav (synthesised bell chime)

Everything here is created by this script and is licensed CC BY-SA 4.0
(artwork) / CC0 (startup sound) as stated in CREDITS.md. No third-party
images, fonts are referenced by family name only (Inter, Noto Sans).

Usage: generate-assets.py OUTDIR   (reads DOTOS_NAME from the environment)
"""
import math
import os
import random
import struct
import sys
import wave

NAME = os.environ.get("DOTOS_NAME", "dotos")
OUT = sys.argv[1] if len(sys.argv) > 1 else "build/assets"

ACCENT = "#1E66F5"
ACCENT_LIGHT = "#4C8DFF"
VIOLET = "#7A5CFF"
TEAL = "#12B5A6"
CORAL = "#FF6B5B"
FONT = "Inter, 'Noto Sans', sans-serif"

W, H = 3840, 2160


def write(rel, text):
    path = os.path.join(OUT, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as fh:
        fh.write(text)


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def lerp(a, b, t):
    return a + (b - a) * t


def hex2rgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def mix(c1, c2, t):
    a, b = hex2rgb(c1), hex2rgb(c2)
    return "#%02X%02X%02X" % tuple(int(round(lerp(a[i], b[i], t))) for i in range(3))


def ramp(t, stops):
    """Colour along a list of hex stops, t in [0,1]."""
    t = max(0.0, min(1.0, t))
    seg = t * (len(stops) - 1)
    i = min(int(seg), len(stops) - 2)
    return mix(stops[i], stops[i + 1], seg - i)


# --------------------------------------------------------------- logo
def mark_defs(pid="m"):
    return f"""<defs>
  <linearGradient id="{pid}g" x1="0" y1="0" x2="1" y2="1">
    <stop offset="0" stop-color="{ACCENT_LIGHT}"/>
    <stop offset="0.55" stop-color="{ACCENT}"/>
    <stop offset="1" stop-color="{VIOLET}"/>
  </linearGradient>
</defs>"""


def mark_shapes(pid="m", tx=0, ty=0, s=1.0):
    return f"""<g transform="translate({tx} {ty}) scale({s})">
  <circle cx="112" cy="120" r="84" fill="url(#{pid}g)"/>
  <circle cx="88" cy="92" r="30" fill="#FFFFFF" opacity="0.16"/>
  <circle cx="206" cy="200" r="26" fill="{TEAL}"/>
</g>"""


def svg(w, h, body, extra_defs=""):
    return (f'<?xml version="1.0" encoding="UTF-8"?>\n'
            f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">\n'
            f'{extra_defs}\n{body}\n</svg>\n')


def logo_files():
    write("svg/dotos-mark.svg", svg(256, 256, mark_defs() + mark_shapes()))
    write("svg/icons/dotos.svg", svg(256, 256, mark_defs() + mark_shapes()))
    write("svg/icons/dotos-start.svg", svg(256, 256, mark_defs() + mark_shapes(tx=8, ty=4, s=0.94)))
    # installer: mark with a white download arrow
    arrow = ('<path d="M112 70 v70 M84 116 l28 28 28 -28 M78 166 h68" stroke="#FFFFFF" stroke-width="14" '
             'stroke-linecap="round" stroke-linejoin="round" fill="none"/>')
    write("svg/icons/dotos-installer.svg", svg(256, 256, mark_defs() + mark_shapes() + arrow))
    # widgets board icon: one tall card + two small cards, rounded
    widgets = f"""<rect x="24" y="28" width="100" height="200" rx="26" fill="{ACCENT}"/>
<rect x="136" y="28" width="96" height="94" rx="26" fill="{TEAL}"/>
<rect x="136" y="134" width="96" height="94" rx="26" fill="{VIOLET}"/>
<circle cx="74" cy="84" r="22" fill="#FFFFFF" opacity="0.9"/>"""
    write("svg/icons/dotos-widgets.svg", svg(256, 256, widgets))
    for variant, color in (("light", "#1A1D23"), ("dark", "#FFFFFF")):
        body = mark_defs() + mark_shapes(s=0.5, ty=8) + (
            f'<text x="150" y="96" font-family="{FONT}" font-size="92" font-weight="700" '
            f'letter-spacing="-2" fill="{color}">{esc(NAME)}</text>')
        width = 170 + int(len(NAME) * 56)
        write(f"svg/dotos-wordmark-{variant}.svg", svg(width, 140, body))


# --------------------------------------------------------------- wallpapers
def background(mode, cx=0.62, cy=0.55):
    if mode == "light":
        a, b = "#F4F7FD", "#D6E2F8"
    else:
        a, b = "#121A33", "#070A14"
    return f"""<defs><radialGradient id="bg" cx="{cx}" cy="{cy}" r="0.9">
  <stop offset="0" stop-color="{a}"/><stop offset="1" stop-color="{b}"/></radialGradient>
  <filter id="soft" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="30"/></filter>
</defs>
<rect width="{W}" height="{H}" fill="url(#bg)"/>"""


def wp_bloom(mode):
    stops = [ACCENT_LIGHT, ACCENT, VIOLET, TEAL] if mode == "light" else [ACCENT_LIGHT, VIOLET, TEAL, ACCENT]
    cx, cy = W * 0.64, H * 0.54
    out = [background(mode)]
    out.append(f'<circle cx="{cx}" cy="{cy}" r="620" fill="{ACCENT}" opacity="{0.10 if mode == "light" else 0.22}" filter="url(#soft)"/>')
    n = 1100
    for i in range(1, n):
        ang = i * 137.50776 * math.pi / 180
        r = 34 * math.sqrt(i)
        x, y = cx + r * math.cos(ang), cy + r * math.sin(ang)
        if not (-40 < x < W + 40 and -40 < y < H + 40):
            continue
        t = i / n
        rad = 3 + 21 * (1 - abs(0.55 - t) / 0.55) ** 1.4
        col = ramp((ang % (2 * math.pi)) / (2 * math.pi), stops)
        op = (0.30 + 0.6 * (1 - t)) if mode == "light" else (0.35 + 0.6 * (1 - t))
        out.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{rad:.1f}" fill="{col}" opacity="{op:.2f}"/>')
    return "\n".join(out)


def wp_orbit(mode):
    cx, cy = W * 0.30, H * 0.62
    out = [background(mode, 0.3, 0.6)]
    stops = [TEAL, ACCENT, VIOLET, CORAL]
    for k in range(1, 19):
        R = 110 * k
        count = int(2 * math.pi * R / 46)
        for j in range(count):
            a = 2 * math.pi * j / count + k * 0.21
            x, y = cx + R * math.cos(a), cy + R * math.sin(a) * 0.82
            if not (-30 < x < W + 30 and -30 < y < H + 30):
                continue
            wave_ = 0.5 + 0.5 * math.sin(a * 3 + k * 0.6)
            rad = 2.5 + 8 * wave_
            col = ramp(k / 18, stops)
            op = (0.25 + 0.6 * wave_) * (1.0 if mode == "dark" else 0.85)
            out.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{rad:.1f}" fill="{col}" opacity="{op:.2f}"/>')
    return "\n".join(out)


def wp_ripple(mode):
    out = [background(mode, 0.5, 0.5)]
    cx, cy = W * 0.5, H * 0.58
    step = 52
    for gy in range(0, H + step, step):
        for gx in range(0, W + step, step):
            d = math.hypot(gx - cx, gy - cy)
            v = 0.5 + 0.5 * math.sin(d / 120.0)
            fall = max(0.0, 1 - d / 2400)
            rad = 1.5 + 11 * v * fall
            if rad < 2.2:
                continue
            col = ramp(min(1, d / 2200), [ACCENT_LIGHT, ACCENT, VIOLET])
            op = 0.25 + 0.55 * fall
            out.append(f'<circle cx="{gx}" cy="{gy}" r="{rad:.1f}" fill="{col}" opacity="{op:.2f}"/>')
    return "\n".join(out)


def wp_constellation(mode):
    rng = random.Random(42)
    out = [background(mode, 0.7, 0.3)]
    for _ in range(520):
        x, y = rng.uniform(0, W), rng.uniform(0, H)
        rad = rng.choice([2, 3, 3, 4, 5, 7, 10, 14, 22])
        col = rng.choice([ACCENT, ACCENT_LIGHT, VIOLET, TEAL, ACCENT])
        op = rng.uniform(0.25, 0.85)
        if rad >= 14:
            out.append(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{rad * 3}" fill="{col}" opacity="0.18" filter="url(#soft)"/>')
        out.append(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{rad}" fill="{col}" opacity="{op:.2f}"/>')
    return "\n".join(out)


WALLPAPERS = {"bloom": ("Bloom", wp_bloom), "orbit": ("Orbit", wp_orbit),
              "ripple": ("Ripple", wp_ripple), "constellation": ("Constellation", wp_constellation)}


def wallpapers():
    for key, (_title, fn) in WALLPAPERS.items():
        for mode in ("light", "dark"):
            write(f"svg/wallpapers/dotos-{key}-{mode}.svg", svg(W, H, fn(mode)))
    # login screen: dark bloom + logo and name (top centre)
    body = wp_bloom("dark") + mark_defs("l") + mark_shapes("l", tx=170, ty=150, s=0.9) + (
        f'<text x="430" y="300" font-family="{FONT}" font-size="120" '
        f'font-weight="700" fill="#FFFFFF" letter-spacing="-3">{esc(NAME)}</text>')
    write("svg/dotos-login.svg", svg(W, H, body))


# --------------------------------------------------------------- boot screens
def boot_screens():
    gw, gh = 1920, 1080
    dots = []
    rng = random.Random(7)
    for i in range(1, 420):
        ang = i * 137.50776 * math.pi / 180
        r = 22 * math.sqrt(i)
        x, y = gw * 0.82 + r * math.cos(ang), gh * 0.78 + r * math.sin(ang)
        if 0 < x < gw and 0 < y < gh:
            dots.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{2 + 9 * (1 - i / 420):.1f}" '
                        f'fill="{ramp(rng.random(), [ACCENT_LIGHT, VIOLET, TEAL])}" opacity="0.45"/>')
    body = (f'<rect width="{gw}" height="{gh}" fill="#0B1020"/>' + "\n".join(dots)
            + mark_defs("b") + mark_shapes("b", tx=70, ty=60, s=0.42)
            + f'<text x="200" y="128" font-family="{FONT}" font-size="58" font-weight="700" fill="#FFFFFF">{esc(NAME)}</text>')
    write("svg/boot/grub-background.svg", svg(gw, gh, body))
    iw, ih = 640, 480
    body = (f'<rect width="{iw}" height="{ih}" fill="#0B1020"/>'
            + mark_defs("i") + mark_shapes("i", tx=270, ty=34, s=0.38)
            + f'<text x="320" y="170" text-anchor="middle" font-family="{FONT}" font-size="34" '
              f'font-weight="700" fill="#FFFFFF">{esc(NAME)}</text>')
    write("svg/boot/isolinux-splash.svg", svg(iw, ih, body))
    # plymouth
    write("svg/plymouth/logo.svg", svg(256, 256, mark_defs("p") + mark_shapes("p")))
    write("svg/plymouth/dot.svg", svg(14, 14, '<circle cx="7" cy="7" r="6" fill="#FFFFFF"/>'))
    row = "".join(f'<circle cx="{7 + i * 22}" cy="7" r="6" fill="#FFFFFF" opacity="{0.35 + 0.15 * i:.2f}"/>'
                  for i in range(5))
    write("svg/plymouth/dots.svg", svg(102, 14, row))
    # calamares welcome banner
    body = mark_defs("c") + mark_shapes("c", tx=10, ty=10, s=0.8) + (
        f'<text x="250" y="150" font-family="{FONT}" font-size="110" font-weight="700" '
        f'letter-spacing="-3" fill="{ACCENT}">{esc(NAME)}</text>')
    write("svg/calamares/welcome.svg", svg(250 + 70 * max(len(NAME), 5), 230, body))


# --------------------------------------------------------------- xfwm4 themes
XFWM_STATES = ("active", "inactive", "prelight", "pressed")


def xpm(name, rows, palette):
    h, w = len(rows), len(rows[0])
    lines = ["/* XPM */", "static char * %s_xpm[] = {" % name.replace("-", "_"),
             '"%d %d %d 1",' % (w, h, len(palette))]
    for ch, col in palette.items():
        lines.append('"%s c %s",' % (ch, col))
    for i, r in enumerate(rows):
        lines.append('"%s"%s' % (r, "," if i < h - 1 else "};"))
    return "\n".join(lines) + "\n"


def xfwm_theme(theme, dark):
    title = "#20242C" if dark else "#F3F5F9"
    border_a = "#3A404B" if dark else "#C9CFD9"
    border_i = "#30353F" if dark else "#DCE0E7"
    fg_a = "#E8EAEE" if dark else "#1A1D23"
    fg_i = "#7D8490" if dark else "#8A8F98"
    hover = "#2E333D" if dark else "#E2E6ED"
    press = "#383E4A" if dark else "#D3D9E3"
    close_h, close_p = "#D93A2B", "#B83224"
    TH, BW, CR = 32, 4, 8
    base = f"{OUT}/xfwm4/{theme}/xfwm4"
    os.makedirs(base, exist_ok=True)

    def put(name, rows, pal):
        with open(os.path.join(base, name + ".xpm"), "w") as fh:
            fh.write(xpm(name, rows, pal))

    for state, bcol in (("active", border_a), ("inactive", border_i)):
        pal = {" ": "None", ".": title, "#": bcol}
        put(f"title-1-{state}", ["#"] + ["."] * (TH - 1), pal)
        for n in range(2, 6):
            put(f"title-{n}-{state}", ["#"] + ["."] * (TH - 1), pal)
        rows = []
        for y in range(TH):
            r = ""
            for x in range(CR):
                if y < CR:
                    d = math.hypot(CR - x - 0.5, CR - y - 0.5)
                    r += " " if d > CR else ("#" if d > CR - 1.2 else ".")
                else:
                    r += "#" if x == 0 else "."
            rows.append(r)
        put(f"top-left-{state}", rows, pal)
        put(f"top-right-{state}", [r[::-1] for r in rows], pal)
        put(f"left-{state}", ["#" + "." * (BW - 1)], pal)
        put(f"right-{state}", ["." * (BW - 1) + "#"], pal)
        put(f"bottom-{state}", ["."] * (BW - 1) + ["#"], pal)
        bl = ["#" + "." * (BW - 1)] * (BW - 1) + ["#" * BW]
        put(f"bottom-left-{state}", bl, pal)
        put(f"bottom-right-{state}", [r[::-1] for r in bl], pal)

    def glyph(kind, bw, bh):
        g = [[False] * bw for _ in range(bh)]
        cx, cy, s = bw // 2 - 5, bh // 2 - 5, 10
        if kind == "hide":
            for x in range(cx, cx + s):
                g[cy + 5][x] = True
        elif kind == "maximize":
            for i in range(s):
                g[cy][cx + i] = g[cy + s - 1][cx + i] = g[cy + i][cx] = g[cy + i][cx + s - 1] = True
        elif kind == "maximize-toggled":
            for i in range(8):
                g[cy + 2][cx + i] = g[cy + 9][cx + i] = g[cy + 2 + i][cx] = g[cy + 2 + i][cx + 7] = True
            for i in range(2, 10):
                g[cy][cx + i] = True
                g[cy + i - 2][cx + 9] = True
            g[cy][cx + 2] = g[cy + 1][cx + 2] = True
        elif kind == "close":
            for i in range(s):
                g[cy + i][cx + i] = g[cy + i][cx + s - 1 - i] = True
        elif kind in ("shade", "shade-toggled"):
            for x in range(cx + 2, cx + 8):
                g[cy + 3][x] = True
        elif kind in ("stick", "stick-toggled"):
            for dy in range(-1, 2):
                for dx in range(-1, 2):
                    g[bh // 2 + dy][bw // 2 + dx] = True
        return g

    buttons = {"hide": 46, "maximize": 46, "maximize-toggled": 46, "close": 46,
               "menu": 32, "shade": 32, "shade-toggled": 32, "stick": 32, "stick-toggled": 32}
    for kind, bw in buttons.items():
        g = glyph(kind if kind != "menu" else "none", bw, TH)
        for state in XFWM_STATES:
            bg = {"active": title, "inactive": title, "prelight": hover, "pressed": press}[state]
            fg = fg_i if state == "inactive" else fg_a
            if kind == "close" and state in ("prelight", "pressed"):
                bg = close_h if state == "prelight" else close_p
                fg = "#FFFFFF"
            pal = {".": bg, "g": fg, "#": border_a if state != "inactive" else border_i}
            rows = []
            for y in range(TH):
                rows.append("".join("#" if y == 0 else ("g" if g[y][x] else ".") for x in range(bw)))
            put(f"{kind}-{state}", rows, pal)

    themerc = f"""# {theme}: original xfwm4 theme for {NAME} Lite (generated, CC BY-SA 4.0)
active_text_color={fg_a}
inactive_text_color={fg_i}
title_alignment=left
title_horizontal_offset=10
title_vertical_offset_active=0
title_vertical_offset_inactive=0
full_width_title=true
title_shadow_active=false
title_shadow_inactive=false
button_offset=0
button_spacing=0
show_app_icon=true
maximized_offset=0
"""
    with open(os.path.join(base, "themerc"), "w") as fh:
        fh.write(themerc)


# --------------------------------------------------------------- sound
def startup_sound():
    rate = 44100
    notes = [(0.00, 783.99), (0.16, 1046.50), (0.32, 1318.51), (0.48, 1567.98)]   # G5 C6 E6 G6
    length = 2.2
    n = int(rate * length)
    buf = [0.0] * n
    for start, f in notes:
        s0 = int(start * rate)
        for i in range(s0, n):
            t = (i - s0) / rate
            env = math.exp(-3.2 * t) * min(1.0, t / 0.008)
            buf[i] += env * (0.6 * math.sin(2 * math.pi * f * t) + 0.25 * math.sin(4 * math.pi * f * t)
                             + 0.08 * math.sin(6 * math.pi * f * t))
    peak = max(abs(x) for x in buf) or 1.0
    path = os.path.join(OUT, "sounds", "startup.wav")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(rate)
        w.writeframes(b"".join(struct.pack("<h", int(0.55 * 32767 * x / peak)) for x in buf))


def main():
    logo_files()
    wallpapers()
    boot_screens()
    xfwm_theme("dotos", dark=False)
    xfwm_theme("dotos-dark", dark=True)
    startup_sound()
    print("generated assets in", OUT)


if __name__ == "__main__":
    main()
