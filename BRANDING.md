# Branding

The course ships in the **Industrial Cyber School** brand, the same
identity as the [OT Security Notes](https://industrialcyberschool.com/notes/):

| Element      | Industrial Cyber School default                                                 |
| ------------ | ------------------------------------------------------------------------------- |
| Fonts        | Barlow (text) and IBM Plex Mono (code, tags, labels), vendored in `template/fonts/` |
| Colours      | The HMI palette: graphite, slate, steel, paper; amber = attention, red = attack, teal = detect / defend, blue = standards |
| Title cards  | Graphite with the 64 px grid, the logo lockup, and an ISA-5.1 tag bubble (`SEC / NN`) |
| Slides       | Light layout, graphite title, tag bubble top right, en-dash lists, mono footer |
| Sheets       | Graphite header bar, title panel, footer band with licence and series line     |
| Disclosure   | "Produced with AI (Claude). Release approved by the maintainer." on title pages |

The brand layer is [`template/ics-brand.tex`](template/ics-brand.tex)
(fonts, colour tokens, identity macros). The PDFs are compiled with
**LuaLaTeX** (fontspec); `make` does this for you.

> **The Industrial Cyber School name, logo and mark are not covered by
> the CC BY-SA 4.0 licence** of the content. If you redistribute a
> modified version of the course, rebrand it as below and do not imply
> endorsement.

## Rebrand in one file

Everything institution-specific lives in [`branding.tex`](branding.tex)
at the repo root. It is loaded automatically by the slides, exercise,
and lab preambles; you never edit a preamble.

| Macro / colour        | What it controls                                                          |
| --------------------- | ------------------------------------------------------------------------- |
| `\companyLogo`        | Logo on the dark title and closing frames (path without extension; PDF, PNG or JPG). Use a light-on-dark variant. Fitted into 3.4 cm × 0.85 cm, aspect kept. |
| `\companyMark`        | Small mark in the footer of every light slide (1.9 ex high). Point it at a missing file to drop it. |
| `\companyMarkDark`    | Small mark on the dark surfaces: title page, section dividers, sheet header bar and title panel. Point it at a missing file to drop it. |
| `\courseSeries`       | Series line on the title page, closing frame and sheet footers.          |
| `\courseAuthor`, `\courseInstitute` | Optional lines on the title page (empty = not shown).      |
| `slideAccent`         | Dark surfaces: title page, section dividers, closing frame, sheet header bar and title panel. Keep it dark: light text sits on it. |
| `slideSecondary`      | The one attention element on those dark surfaces (section number, closing tick). |

Example:

```latex
\renewcommand{\companyLogo}{../../../branding/my-logo-on-dark}
\renewcommand{\companyMark}{../../../branding/my-mark}
\renewcommand{\companyMarkDark}{../../../branding/my-mark-on-dark}
\renewcommand{\courseSeries}{ACME Industrial Security Training}
\renewcommand{\courseAuthor}{Jane Doe}
\renewcommand{\courseInstitute}{ACME Industrial Cyber Security Group}
\definecolor{slideAccent}{HTML}{00205B}      % dark surfaces
\definecolor{slideSecondary}{HTML}{00A0DC}   % accent
```

Paths are resolved from each leaf build directory
(`<course>/<kind>/NN-topic/`), hence the `../../../` prefix.

Then rebuild: `make` at the repo root.

Ready-made themes live in [`branding/examples/`](branding/examples/):
copy one over `branding.tex`.

## What stays the same

- **Fonts.** Barlow and IBM Plex Mono are part of the template, not of
  `branding.tex`. They are free fonts (SIL OFL 1.1) and you may keep them.
- **The AI disclosure and the licence line** on title pages stay: they
  describe how the material was made and under which licence, whoever
  rebrands it.
- **The TikZ diagram palette** (`isOT`, `isPLC`, `isAttack`, ...) in
  `template/tikz-styles.tex`. Those colours are pedagogical, not
  decorative: they map diagram roles onto the HMI palette (grey for
  normal OT, red for attack, teal for detect / defend, blue for IT and
  standards, amber for the DMZ / attention). Don't change them to match
  a corporate identity, or the colour-coding across the decks stops
  being consistent.

## Fallback

If `branding.tex` is missing or you delete one of its lines, the
Industrial Cyber School default in the preambles applies. Nothing breaks.

## Quick test

```sh
make distclean && make verify
```

Open any section's `*-slides.pdf`: the first page is the title card,
and that's where the logo, series line and colours land most visibly.
