---
name: branded-ppt
description: >
  Andrew's house style for every PowerPoint deck Cowork makes, rebuilds or restyles for him:
  the look of his Burndown Overview and JWT User Auth CSS/DRI decks — dark cover with a
  stat row, eyebrow + one-line titles, left-accent cards, numbered badges, pipeline chips,
  dark code panels, modern shape-built charts — in Segoe UI / Consolas with a Material-style
  colour theme (Slate by default, or a topic-matched theme such as Ember). Use for "make me a
  deck about…", "build slides for…", "turn this doc into a PowerPoint", "rebrand/restyle this
  presentation", "walking deck / readout / training for…". Do NOT use for Word, Excel, PDF
  or a picture wanted as an image.
---

# branded-ppt — Andrew's house deck style (v2.4)

Read `references/house-style.md` (rules HS-01…HS-12, theme role tables, audit checklist)
before building. The pptx skill still owns build mechanics, QA and delivery.

## When to use
Any slide deck for Andrew, new or regenerated. Typical asks: "make me a deck about…",
"build slides for…", "turn this doc into a PowerPoint", "restyle this presentation",
"walking deck / readout / training for…".

## When NOT to use
Word documents (docx), spreadsheets (xlsx), PDFs (pdf), a picture or poster wanted as an image
(image-operations). If the user supplies a template or names another brand, that wins
(HS-12) and this skill only contributes what does not conflict.

## Procedure
1. Load the pptx skill. Build a fresh deck on the live surface (no corporate template).
2. Pick the theme (HS-03): Slate unless the subject clearly suits another; note the choice
   and reason for slide 1's notes.
3. Plan the slides with the HS-05 components and HS-06 chart patterns; vary components
   from slide to slide; every interior slide gets eyebrow, title, subtitle and footer (HS-04).
4. Generate the patch list from the theme's role table — never hard-code a hex outside it.
   Put `set_slide_size 16:9` and every `add_slide` first, then the grounds, then content.
5. Render, fix overflow / alignment / contrast in one pass, re-render the touched slides.
6. Deliver, naming the theme and any exceptions (HS-12).

## Guardrails
- Never edit or overwrite the user's source deck; a restyle is a new file.
- Never invent numbers, quotes or names; mark estimates "(estimate)" and say so in notes.
- Keep to three faces and one theme per deck; status colours only for real status.
- No Microsoft/Azure logos or confidentiality markings unless the user asks.
- List every rule not met in the delivery message and slide 1's notes.

## Build notes (learned in the test runs)
- On the live surface, put `set_slide_size` and all `add_slide`s in the first batch but add
  slide content in a later batch: shapes created in the same batch as the resize were
  shifted right by the 4:3→16:9 width difference.
- Text is vertically centred in its box and boxes cannot be top-anchored: size each box to
  its lines and place badges/discs on the first line's centre.
- Glyph discs need ≥ 0.7 in for a 20 pt glyph; small white text on Ember `primary` fails
  contrast — use `primaryText` for pill fills.
- The left accent bar on cards is a deliberate house motif (from both reference decks);
  the generic design checker flags it — that warning is expected.
