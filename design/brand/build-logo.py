"""Outline the selected Outfit 650 / Allura logo (fontTools + uharfbuzz).

Run from the repository root: python design/brand/build-logo.py
The recorded browser geometry preserves the selected composition.
"""
from io import BytesIO
import json
from pathlib import Path

import uharfbuzz as hb
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.boundsPen import BoundsPen

ROOT = Path(__file__).resolve().parents[2]
BRAND = ROOT / 'design' / 'brand'
ASSETS = ROOT / 'assets' / 'brand'
ASSETS.mkdir(parents=True, exist_ok=True)
geometry = json.loads((BRAND / 'logo-geometry.json').read_text(encoding='utf-8'))
groups = []
bounds = []

for part in geometry['parts']:
    filename = 'Allura.ttf' if part['key'] == 'feel' else 'Outfit-variable.ttf'
    font = TTFont(ROOT / 'design' / 'fonts' / filename)
    if 'fvar' in font:
        font = instantiateVariableFont(font, {'wght': part['weight']}, inplace=False)
    data = BytesIO()
    font.save(data)
    face = hb.Face(data.getvalue())
    shaper = hb.Font(face)
    shaper.scale = (face.upem, face.upem)
    hb.ot_font_set_funcs(shaper)
    buffer = hb.Buffer()
    buffer.add_str(part['text'])
    buffer.guess_segment_properties()
    hb.shape(shaper, buffer)
    glyphs = font.getGlyphSet()
    order = font.getGlyphOrder()
    scale = part['size'] / face.upem
    advance = 0
    paths = []
    feel_ids = ('feel-f', 'feel-e-first', 'feel-e-second', 'feel-l') if part['key'] == 'feel' else ()
    for info, position in zip(buffer.glyph_infos, buffer.glyph_positions):
        glyph = glyphs[order[info.codepoint]]
        x = part['x'] + advance + position.x_offset * scale
        y = part['baseline'] - position.y_offset * scale
        pen = SVGPathPen(glyphs)
        glyph.draw(pen)
        d = pen.getCommands()
        if d:
            path_id = f' id="{feel_ids[len(paths)]}"' if feel_ids else ''
            paths.append(f'<path{path_id} transform="matrix({scale:.7f} 0 0 {-scale:.7f} {x:.4f} {y:.4f})" d="{d}"/>')
            box = BoundsPen(glyphs)
            glyph.draw(box)
            if box.bounds:
                left, bottom, right, top = box.bounds
                bounds.append((x + left * scale, y - top * scale, x + right * scale, y - bottom * scale))
        advance += position.x_advance * scale + part['spacing']
    opacity = ' opacity="0.92"' if part['key'] == 'feel' else ''
    groups.append(f'<g id="{part["key"]}" data-part="{part["key"]}" fill="currentColor"{opacity}>{"".join(paths)}</g>')

p = geometry['pixel']
bounds.append((p['x'], p['y'], p['x'] + p['width'], p['y'] + p['height']))
groups.append(f'<rect id="logo-period" x="{p["x"]:.4f}" y="{p["y"]:.4f}" width="{p["width"]}" height="{p["height"]}" rx="{p["radius"]}" fill="#ed9448"/>')
left = min(b[0] for b in bounds) - 1
top = min(b[1] for b in bounds) - 1
width = max(b[2] for b in bounds) - left + 1
height = max(b[3] for b in bounds) - top + 1
viewbox = f'{left:.4f} {top:.4f} {width:.4f} {height:.4f}'
body = '<g id="logo" fill="currentColor">' + ''.join(groups) + '</g>'

def svg(color=None):
    style = f' style="color:{color}"' if color else ''
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{viewbox}"{style}><title>GameFeel Studio</title>{body}</svg>\n'

(ASSETS / 'gamefeel-logo.svg').write_text(svg(), encoding='utf-8')
(BRAND / 'gamefeel-on-dark.svg').write_text(svg('#eceee9'), encoding='utf-8')
(BRAND / 'gamefeel-on-light.svg').write_text(svg('#1b222d'), encoding='utf-8')
(BRAND / 'logo-metadata.json').write_text(json.dumps({'viewBox': viewbox, 'width': width, 'height': height}, indent=2) + '\n', encoding='utf-8')
print(f'Outlined logo generated: {width:.2f} × {height:.2f}; fonts are not needed to display the SVG.')
