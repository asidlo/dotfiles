# Andrew's house style for Word documents: auditable rules

**Rule set:** branded-docx v1.0  ·  **Owner:** Andrew Sidlo  ·  **Effective:** 2026-12-01  ·  **Status:** draft until approved
**Companion:** branded-ppt v2.4 (decks). Both share the same four themes, fonts and voice, so a deck and its write-up look like a pair.

Extracted from Andrew's two reference documents: **D1** *Fixing-the-PR-Bottleneck-Burndown-Proposal.docx* (Oct 2026) and **D2** *AppGW-Fast-Safe-Rollouts-Overview.docx* / *-Design.docx* (Nov 2026). MUST rules are pass/fail; SHOULD rules may be waived with a note in the delivery message (HD-12).

## HD-01 Page (MUST)
US Letter, portrait, 1 in margins on all sides (D2). Running header on every page: `<short document name> · Draft for discussion` (or the real status), 9 pt. No cover page for documents under 8 pages; a design document of 8+ pages may add a cover block and a table of contents (D2 Design).

## HD-02 Fonts (MUST)
| Role | Face | Size | Colour role |
|---|---|---|---|
| Kicker (line above the title) | Consolas, bold, CAPS | 9 pt | accent |
| Title (Title style) | Segoe UI Semibold | 24 pt | ink |
| Subtitle (one line, the promise) | Segoe UI | 13 pt | accent |
| Byline (author · month year · status) | Segoe UI italic | 9 pt | muted |
| Heading 1 (numbered "1. …") | Segoe UI Semibold | 15 pt | theme accent (shade) |
| Heading 2 ("3a. …") | Segoe UI Semibold | 12 pt | theme accent |
| Body, list items | Segoe UI | 10 pt | body |
| Table text | Segoe UI | 9.5 pt | ink (header row white on accent) |
| Figure caption ("**Figure N.** *text*") | Segoe UI | 9 pt | muted |
| Inline code, file names, commands | Consolas | 9.5 pt | accent |

Only Segoe UI, Segoe UI Semibold and Consolas. Never Calibri, Aptos or a serif.

## HD-03 Themes (MUST)
The theme is chosen exactly as in branded-ppt (Slate is the default; Ember for Burndown and cost; Grove for health, reliability and growth; Iris for AI and agents). In a document colour is sparing: it marks the kicker, subtitle, title rule, headings, table headers and callout rules only. Body text is never coloured.

| Role in a document | Slate | Ember | Grove | Iris |
|---|---|---|---|---|
| accent (theme accent; headings, rules, table header) | 1D4ED8 | B8461A | 276C3C | 6D28D9 |
| ink (title, table text) | 0B1F33 | 232129 | 1C2A1E | 1E1633 |
| body (paragraphs) | 1E293B | 2F2C33 | 33403A | 2E2840 |
| muted (byline, captions, header) | 64748B | 716C63 | 5E6B60 | 645E78 |

Set the palette once with the document theme (accent, ink, muted), never by colouring headings one by one. Slate's accent 1D4ED8 is exactly D2's heading blue.

## HD-04 Title block (MUST)
Four paragraphs, in order: kicker (`SUBJECT · DOCUMENT TYPE`), title (Title style, which draws the accent rule beneath it), subtitle, byline. Then, for proposals and design docs, a one-paragraph **TL;DR** callout (HD-07).

## HD-05 Structure and voice (MUST)
Numbered Heading 1 sections ("1. The problem"), lettered Heading 2 subsections ("3a. …"); never skip a level. Flowing paragraphs of 3–6 sentences; bullets only for real enumerations. Bullets may open with a short **bold lead phrase ending in a full stop** ("**Fix, don't flag.** Burndown resolves…"), which is the pattern in both reference docs; no colon lead-ins, no more than one such list per section. Section references in parentheses (§6.1) when a longer companion doc exists.

## HD-06 Tables (MUST)
Data tables use the built-in **Medium Shading 1 – Accent 1** style: solid accent header row (white bold text), banded rows, first column bold (D1's look). Header row marked to repeat on every page. Column widths set so labels do not wrap mid-word (first column 1.8–2.3 in). Text 9.5 pt. One table style per document. No empty cells.

## HD-07 Callouts (MUST)
TL;DR, Ask, Decision and Exit-criteria callouts are a one-cell table in **Light Shading – Accent 1** (accent rules above and below), text 10 pt ink, not bold. At most one at the top (TL;DR) and one at the end (Ask) of a proposal.

## HD-08 Figures (MUST)
Figures sit full text width (6.5 in), carry real alt text, and take a caption paragraph directly below: **Figure N.** in bold, then the caption in italics, 9 pt muted. Diagrams follow branded-ppt's palette when they are drawn fresh.

## HD-09 Code and identifiers (SHOULD)
File names, commands, pipeline IDs, config keys in Consolas 9.5 pt accent (D2 used Cascadia Mono; Consolas is the Office-safe equivalent). Multi-line code goes in a code block.

## HD-10 Long documents (SHOULD)
8+ pages: Word's table of contents after the title block; an Appendix A glossary; page numbers (see HD-13).

## HD-11 Not required
No corporate template, no Microsoft or Azure logo, no confidentiality marking unless asked.

## HD-12 Exceptions
A user instruction or a supplied template wins. Any rule not met is named in the delivery message.

## HD-13 Known platform limits (document them, do not fake them)
When Cowork edits a document in place in OneDrive today: page-number footers are not applied (tell the user to add *Insert > Page number* if needed); links are written as plain text; per-cell shading is not available, so tables and callouts rely on the two built-in styles above; a table row can split across a page break. A preview rendered outside Word shows heading and table colours in stock blue because it ignores the theme; Word itself shows the theme colours.

## Build recipe (how Cowork applies the rules)
1. Create the document from Markdown with the theme palette (accent, ink, muted) in the same call.
2. One formatting batch: section (Letter, 1 in margins), header text, Title style on the title, fonts and sizes per HD-02 on every paragraph and table cell, Consolas on inline code, table styles per HD-06/HD-07, column widths, header-row repeat.
3. If the theme did not land at create, apply it with the document theme op in the same batch as a text change.
4. Read the document back once, render the pages, fix in one pass.

## Admin audit checklist
| Check | Rule | How |
|---|---|---|
| Letter, 1 in margins, running header | HD-01 | `w:pgSz`, `w:pgMar`, `header1.xml` |
| Only Segoe UI / Segoe UI Semibold / Consolas | HD-02 | every `w:rFonts` in document.xml |
| Theme accent equals the chosen theme's accent | HD-03 | `accent1` in theme1.xml |
| Title block: kicker, Title style, subtitle, byline | HD-04 | first four paragraphs |
| Numbered H1, lettered H2, no skipped levels | HD-05 | paragraph styles |
| Data tables Medium Shading 1 Accent 1; callouts Light Shading Accent 1 | HD-06, HD-07 | `w:tblStyle` |
| Every figure has alt text and a "Figure N." caption | HD-08 | `wp:docPr descr`, next paragraph |

## Change log
| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-12-01 | First version, from the PR Bottleneck proposal and the Fast and Safe Rollouts docs. Shares themes with branded-ppt v2.4. Test-built on the PR Bottleneck proposal in Ember |
