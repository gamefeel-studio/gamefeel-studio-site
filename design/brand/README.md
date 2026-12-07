# Selected GameFeel Studio logo

Selected on 2026-12-07: the first composition in `design/logo-compositions.html` — the standalone
wordmark, Game in Outfit 650, feel in Allura, an orange square at the end, and STUDIO underneath.

- `../../assets/brand/gamefeel-logo.svg`: adaptive, outlined SVG used by the home page.
- `gamefeel-on-dark.svg` / `.png`: light lettering on a transparent background.
- `gamefeel-on-light.svg` / `.png`: dark lettering on a transparent background.
- `logo-geometry.json`: positions, baselines, font sizes and spacing from the selected browser preview.
- `build-logo.py`: regenerates the outlined SVGs from the original fonts and recorded geometry.

All letters are vector paths; the exported logo does not require the fonts to be installed.
The PNG exports are 1800 pixels wide. Colors: dark #1b222d, light #eceee9, orange #ed9448.

To regenerate SVGs, install `fonttools` and `uharfbuzz` in a tooling environment, then run
`python design/brand/build-logo.py` from the repository root. HarfBuzz preserves the handwritten
letter shaping; fontTools instantiates the chosen Outfit weight and converts glyphs to paths.
These tools are not runtime website dependencies.

Outfit and Allura are unmodified fonts under SIL OFL 1.1. Their complete copyright and license
files are retained in `../fonts/Outfit-OFL.txt` and `../fonts/Allura-OFL.txt`, alongside original fonts
and source URLs. The font license permits commercial logo artwork and does not apply its terms
to the resulting graphic. See <https://openfontlicense.org/how-to-use-ofl-fonts/>.
