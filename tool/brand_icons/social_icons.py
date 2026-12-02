#!/usr/bin/env python3
"""Extra icons in the ministry's icon-set style, for "Follow the ministry".

Uses the gold glyph finish and the themed tile from the icon set's own
build_icons.py, so they match the rest of the set. The glyphs are generic
(play screen, thumbs-up, camera, music note), not the platforms' logos,
which their brand rules don't allow redrawing or recolouring; the app labels
each with the platform's name.

Usage: python social_icons.py <Icon_Set dir> <out dir>
Writes <out>/tiles/<name>.svg and <out>/icons/<name>.svg; render them with
render.mjs (resvg).
"""
import os
import sys


def g_play_screen(p, mask):
    tri = '<path d="M226,206 L318,260 L226,314 Z" stroke-width="14" stroke-linejoin="round"/>'
    return mask(f"{p}m", tri), f'<rect mask="url(#{p}m)" x="92" y="146" width="328" height="228" rx="66"/>'


def g_thumbs_up(p, mask):
    body = """
    <rect x="104" y="246" width="66" height="162" rx="16"/>
    <path d="M194,250 L194,406 L344,406 C372,406 390,390 396,366 L418,282 C426,250 404,226 374,226
             L306,226 L318,170 C326,134 306,106 278,106 C262,106 252,116 248,132 L234,186
             C226,216 212,238 194,250 Z"/>"""
    return "", body


def g_camera(p, mask):
    cut = '<circle cx="256" cy="286" r="80"/><circle cx="364" cy="226" r="14"/>'
    body = f"""
    <path d="M196,170 L214,138 C220,128 228,124 240,124 L272,124 C284,124 292,128 298,138 L316,170 Z"/>
    <rect mask="url(#{p}m)" x="92" y="166" width="328" height="236" rx="40"/>
    <circle cx="256" cy="286" r="52"/>"""
    return mask(f"{p}m", cut), body


def g_music_note(p, mask):
    body = """
    <rect x="290" y="112" width="26" height="236" rx="10"/>
    <path d="M304,112 C326,170 370,186 404,192 L404,246 C368,242 334,226 304,204 Z"/>
    <ellipse cx="248" cy="352" rx="70" ry="52" transform="rotate(-22 248 352)"/>"""
    return "", body


SOCIAL = [
    ("youtube", g_play_screen, "royal"),
    ("facebook", g_thumbs_up, "emerald"),
    ("instagram", g_camera, "amethyst"),
    ("tiktok", g_music_note, "aurora"),
]


def main(icon_set: str, out: str) -> None:
    sys.path.insert(0, icon_set)
    import build_icons as b  # the icon set's own generator: gold finish and tiles

    for name, fn, theme in SOCIAL:
        p = f"{name}_"
        glyph = lambda q: fn(q, b.mask)  # noqa: E731
        gd, gg = b.glyph_group(p, glyph, 1.0)
        b.write(f"{out}/icons/{name}.svg", b.svg_doc(gd, gg))
        cd, cl = b.card_layers(p, theme)
        gd2, gg2 = b.glyph_group(p, glyph, 0.84)
        b.write(f"{out}/tiles/{name}.svg", b.svg_doc(cd + gd2, cl + gg2))
        print("wrote", name)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
