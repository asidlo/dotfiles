# Andrew's house deck style — auditable rules

**Rule set:** branded-ppt v2.4 (house style)  ·  **Owner:** Andrew Sidlo  ·  **Effective:** 2026-12-01  ·  **Status:** draft until approved

Replaces v1.x (Azure corporate template). The style is extracted from Andrew's two favourite decks. Every rule has an ID; MUST rules are pass/fail, SHOULD rules may be waived with a note (HS-12).

## Sources

| ID | Deck | What it contributed |
|---|---|---|
| R1 | **Burndown-Overview.pptx** (OneDrive › Documents › Microsoft Scout, Aug 2026, 17 slides) | Dark cover with a big-number stat row; warm "Ember" palette; dot + tracked-mono eyebrow; KPI tiles; numbered escalation ladder; icon-in-circle cards with left accent; dark callout band; per-slide footer |
| R2 | **AppGW-JWT-UserAuth-CSS-DRI.pptx** (OneDrive › Microsoft Scout › userauth-deck, Nov 2026, 28 slides) | Navy cover with a shape-built architecture diagram; cool "Slate" palette; numbered agenda with section colour-coding; dark code panels; dark-header tables; numbered gotcha cards; footer with deck name + page |
| R3 | build-deck.js for R2 | Confirms the type system: Segoe UI Semibold / Segoe UI / Consolas, and the named colour roles |

Measured from R1 and R2: both use exactly three faces (Segoe UI Semibold, Segoe UI, Consolas); both use `rect`, `roundRect` (pills only), `ellipse` (badges/dots) and thin lines as their whole shape vocabulary; neither uses native charts.

## HS-01 One grammar, swappable themes (MUST)
Every deck uses the **same structure, type, grid and components** (HS-02–HS-09). Only the **theme** (HS-03) changes, and it is chosen to fit the subject. A deck uses one theme from cover to close.

## HS-02 Typography (MUST)
| Role | Face | Size |
|---|---|---|
| Eyebrow (above every title) | Consolas, ALL CAPS, 2 pt tracking, theme `primaryText` (on dark: `accentOnDark`) after a small `primary` dot | 12 pt |
| Cover title | Segoe UI Semibold | 48–56 pt |
| Slide title (one line, ≤ 7 words, states the point) | Segoe UI Semibold, `ink` | 28 pt |
| Subtitle | Segoe UI italic, `muted` | 16 pt |
| Card / section heading | Segoe UI Semibold, `ink` | 16–20 pt |
| Body | Segoe UI, `body` | 14 pt (12 pt floor) |
| Big number (KPI) | Segoe UI Semibold | 36–54 pt |
| Captions, legends, source lines, footer | Segoe UI, `muted` | 12 pt |
| Code / KQL / JSON / IDs, pill labels, tags | Consolas | 12–14 pt |
No other faces. Sentence case except eyebrows and pill tags.

## HS-03 Themes — Material-style tonal roles (MUST)
Colours are referenced by **role**, never by raw hex, so any theme drops in. Roles follow Material 3 semantics: primary, secondary, tertiary/highlight, success/warn/error, surface (ground), surface container (cards), on-surface (ink/body), outline.

| Role | **Slate** (default, R2) | **Ember** (R1) | **Grove** | **Iris** |
|---|---|---|---|---|
| ground (interior bg) | FFFFFF | F6F3EE | F7F8F4 | FAF7FF |
| container (cards) | F1F5F9 | FFFFFF + soft shadow | FFFFFF + soft shadow | FFFFFF + soft shadow |
| containerAlt (tint/track) | E0EAFF | FBEEE1 | E3EFE2 | E6E0F8 |
| ink (titles) | 0B1F33 | 232129 | 1C2A1E | 1E1633 |
| body | 1E293B | 4C4952 | 33403A | 2E2840 |
| muted (on ground) | 64748B | 716C63 | 5E6B60 | 645E78 |
| mutedC (on container) | 475569 | 716C63 | 4F5C52 | 544E68 |
| outline | D5DDE7 | E6DED2 | D6E0D3 | DDD7EE |
| primary (fills, large text) | 1D4ED8 | D9541E | 2E7D46 | 6D28D9 |
| primaryText (small text) | 1D4ED8 | B8461A | 276C3C | 6D28D9 |
| secondary (fills, arrows, chart marks) | 0891B2 | F2913D | 7A8B2E | DB2777 |
| secondaryText (small text) | 0E7490 | A84D12 | 5A6A1C | BE185D |
| highlightOnDark | FBBF24 | F5C451 | F5C451 | FBBF24 |
| success / warn / error | 15803D / B45309 / B91C1C | 2E7D46 / B45309 / B23A2E | same as Slate | same as Slate |
| dark (cover/closer) | 0B1F33 | 0E0E12 | 14201A | 21084E |
| dark2 (code panel; card on dark) | 0F172A | 1A1920 | 1B2A22 | 33206F |
| codeText / codeComment (on dark2) | E2E8F0 / 7C8BA1 | F5F0E8 / A49E92 | ECF1E8 / 97A595 | EDE9FE / 9F95C2 |
| onDark / onDarkMuted | FFFFFF / CBD5E1 | F5F0E8 / A49E92 | F3F5EF / B7C2B5 | FFFFFF / CFC8E6 |
| accentOnDark | 93C5FD | F2913D | 86EFAC | F9A8D4 |

**Choosing a theme:** four themes only. Slate is the default; pick another only when the subject has an obvious identity. The theme and the reason go in slide 1's notes. Adding a theme is a rule change (new version in the change log), never a per-deck decision.

| Theme | Use for | Identity colour |
|---|---|---|
| **Slate** (default) | Networking and data flow (App Gateway, traffic, protocols, rollouts), technical, training, CSS/DRI and reference decks. R2 is itself an App Gateway networking deck. | blue 1D4ED8 + cyan 0891B2, crisp white page |
| **Ember** | Burndown, cost, anything "burn / fire / energy" (R1) | orange D9541E, warm paper page |
| **Grove** | Health, reliability, growth | green 2E7D46, sage page |
| **Iris** | AI, agents, Copilot | violet 6D28D9 + pink DB2777, lavender page, deep violet cover |

**Theme separation (MUST):** no two themes share a primary, secondary or dark value, and each theme's identity can be told apart at thumbnail size: Slate is the only theme with a pure white page and tinted cards; Ember, Grove and Iris use a tinted page with white, shadowed cards.

**Dark grounds (MUST):** every theme's `dark` (cover, closer and dark callouts) is a deep tone tinted with the theme hue (CIELAB L* 12 or lower), never a mid-tone saturated colour: white on `dark` measures at least 16:1, stricter than Material Design's 15.8:1 minimum for white text on dark surfaces. Measured tone: Slate 11.2, Ember 4.1, Grove 11.0, Iris 9.4. Retired Iris values: 2E1065 (tone 14.9, white 15.24) read as low contrast; 130830 (tone 4.7, v2.3) read as black and lost the violet identity next to Ember's cover. `dark2` is the lifted card on a dark slide (and the code panel), one visible step lighter than `dark` where the theme allows.

**Material alignment and exception M-1:** tones follow Material 3's dark scheme (surface near tone 6, containers tones 4 to 22, text near tone 90), and Material keeps dark surfaces near-grey. **M-1 (named exception):** Iris keeps visible violet chroma on its `dark` and `dark2` (cover, closer and the dark ask panel only), as a Material "Expressive" brand moment; Iris interior slides stay on the lavender `ground`. No other theme takes M-1, and any deck that uses it names it in slide 1's notes (HS-10).

**Small-text glyphs:** avoid the middle dot (·) as a separator in 12 pt text on tints or dark grounds; it renders too thin to pass contrast checks. Use a colon, comma or parentheses.

**Colour usage:** one accent per slide does the work (primary); secondary marks data paths, flow arrows and a second chart series, never the slide's main point, and small text in the secondary hue uses `secondaryText` on `ground` or `container` (Slate's 0E7490 measures 4.43 on `containerAlt`, so Slate secondary text never sits on a tint); status colours (success/warn/error) only for real status; a set of like items shares one colour unless the colour encodes a category the deck defines (e.g. agenda sections, as in R2). Small white text is only allowed on fills that reach 4.5:1 (use `primaryText` as the pill fill in Ember).

**Measured contrast (small text):** Grove primaryText on containerAlt 5.37 (2E7D46 measured 4.28 there, so small Grove text uses 276C3C); Slate primary on white 6.70; muted on white 4.76; mutedC on container 7.6; Ember primaryText on ground 4.83; muted on ground 4.71; body on white 8.82; accentOnDark on dark 8.16 (Ember) / 9.26 (Slate) / 9.57 (Iris); Slate secondaryText on white 5.36; Iris on its FAF7FF ground: ink 16.27, primary 6.70, muted 5.80; Iris secondaryText on ground 5.70; white on dark 16.69 (Slate) / 19.26 (Ember) / 16.78 (Grove) / 17.36 (Iris); on Iris dark 21084E: accentOnDark 9.57, highlightOnDark 10.40, onDarkMuted 10.80, dark text on a pink F9A8D4 pill 9.57; Iris dark2 33206F: white 13.32, codeText 11.22, codeComment 4.79, step off dark 1.30. Slate secondary 0891B2 measures 3.68 on white, so it is a fill and arrow colour only.

## HS-04 Slide frame (MUST)
16:9 (13.33 × 7.5 in). Margins 0.5 in. Eyebrow at y 0.43 in; title at y 0.78 in; subtitle at y 1.38 in; content y 1.95–6.45 in; footer at y 6.72 in: deck short name left, two-digit page number right, 12 pt `muted`. Cover and closer on `dark`; every interior slide on `ground` (no flipping between dark and light).

## HS-05 Components (MUST use these, SHOULD vary them slide to slide)
1. **Stat row** — 3–5 big numbers with a 14 pt label under each, on the cover or a results slide (R1 cover).
2. **KPI tile** — card with left accent bar, big number + label.
3. **Card with left accent bar** (0.07 in) — the standard container; on light grounds Ember/Grove/Iris cards are white with a soft shadow, Slate cards are `container` with no shadow.
4. **Numbered badge list** — filled circle with a number, heading + one-line body (R1 ladder, R2 agenda/gotchas). Badge centred on the heading line.
5. **Pipeline chips** — row of cards joined by small `rightArrow`s, with a pill tag naming the row (R1 loops).
6. **Pill tag** — `roundRect`, Consolas caps 12 pt, for states and section tags only.
7. **Dark callout band** — `dark` bar with a `highlightOnDark` left edge for the one sentence that matters.
8. **Code panel** — `dark2` panel, three window dots, Consolas 14 pt `codeText`, file name in `codeComment` (R2).
9. **Icon disc** — glyph or small PNG in a `primary` circle ≥ 0.7 in, beside a card heading.
10. **Architecture diagram** — labelled boxes and arrows as editable shapes (R2 cover/slide 4); never a picture of a diagram unless it is a real screenshot.
11. **Table** — header row in `ink`/`dark` with white text, banded `container` rows, Segoe UI 12–14 pt (R2).
12. **Screenshot frame** — real screenshots sit in a thin `outline` frame with a 12 pt italic caption below (R1, R2).

## HS-06 Charts and data graphics (MUST)
Modern, flat, Material-style and built as editable shapes:
- **Bar / progress bar** — rounded-free rect bars on a `containerAlt` track, value printed beside or under every bar, zero baseline hairline.
- **Waffle (unit) chart** — for "x of y" (e.g. 28 of 37), one square per item, `primary` vs `outline`.
- **100 % stacked bar** — for outcome splits, segment value inside the segment, legend dots below.
- **Timeline bar** — share of wall-clock or phases along one bar.
- **Big-number + context** — the headline number at display size with the comparison in a label.
- Every chart: values printed, scale honest (lengths proportional), one hue for one measure with the key mark in `primary`, a source line or note. No 3-D, gradients, gridline clutter or legends where direct labels fit. A native chart object only when the user asks for one, styled with the theme roles.

## HS-07 Imagery (SHOULD)
Real screenshots and diagrams first (both reference decks are evidence-led). Generated illustrations are allowed on the cover or a section slide when they fit the theme palette (R1 cover art); disclose them in the notes. No stock-photo filler.

## HS-08 Writing (SHOULD)
Titles state the takeaway. Short sentences; numbers with units and a source; detail goes to speaker notes (R1 uses a timed script in the notes). Never invent figures; label estimates "(estimate)".

## HS-09 Accessibility (MUST)
Text ≥ 4.5:1 (≥ 3:1 for ≥ 18 pt); 12 pt floor; status never by colour alone (label or number on every coloured mark).

## HS-10 Footer and notes (MUST)
Footer per HS-04 on every slide except where the cover/closer design has its own. Slide 1 notes carry: `Style: branded-ppt v2.4 · theme <name> (<reason>) · Exceptions: <none | list>`.

## HS-11 What is NOT required
No corporate template, no Microsoft/Azure logo, no confidentiality marking unless the user asks or the content needs it.

## HS-12 Exceptions
A user instruction or a supplied template wins over these rules; any rule not met is named in the delivery message and in slide 1's notes.

## Admin audit checklist
| Check | Rule | How |
|---|---|---|
| Only Segoe UI / Segoe UI Semibold / Consolas | HS-02 | every `typeface=` in slide XML |
| One theme, colours only from its role table | HS-03 | every `srgbClr` in slide XML ∈ the theme column |
| Eyebrow + title + subtitle + footer on interior slides | HS-04 | render / structure read |
| Charts show printed values and proportional marks | HS-06 | render |
| 12 pt floor, contrast | HS-09 | render QA |
| Slide 1 notes carry style/theme/exceptions line | HS-10 | notes |
| White on every `dark` at least 16:1; only Iris carries exception M-1 | HS-03 | contrast of FFFFFF on the cover background; M-1 named in slide 1 notes |

## Change log
| Version | Date | Change |
|---|---|---|
| 1.0–1.0.1 | 2026-12-01 | Azure corporate template rules (superseded) |
| 2.4 | 2026-12-01 | Iris dark eased to the in-between deep violet 21084E (tone 9.4, white 17.36) and dark2 to 33206F: 130830 read as black and lost the violet identity next to Ember's cover. Dark-grounds rule now states a tone ceiling and Material's 15.8:1 bar; named exception M-1 records that the Iris cover keeps brand chroma (Material "Expressive" brand moment). Iris cover, ask panel and closer rebuilt on the Fast and Safe Rollouts overview |
| 2.3 | 2026-12-01 | Iris dark darkened for a sharper cover: 2E1065 → near-black violet 130830 (white 15.24 → 19.00), dark2 22104A → 2A1A5C so cards on the cover lift off the ground. New MUST rule: white on every theme's dark measures at least 16:1. Iris cover, ask panel and closer rebuilt on the Fast and Safe Rollouts overview |
| 2.2 | 2026-12-01 | Slate and Iris separated. Slate secondary 6D28D9 → cyan 0891B2 (text 0E7490), so no colour is shared with Iris. Iris dark 1E1633 → 2E1065, dark2 → 22104A, accentOnDark C4B5FD → pink F9A8D4, ground FFFFFF → lavender FAF7FF with white shadowed cards. New role secondaryText for every theme; theme-separation rule added. Slate and Iris re-test-built on the Fast and Safe Rollouts overview |
| 2.1 | 2026-12-01 | Lagoon retired: teal read as water or health, not networking, and sat too close to Grove. Networking and data-flow decks now use Slate. Four themes: Slate, Ember, Grove, Iris. Slate test-built on the Fast and Safe Rollouts overview; separators in 12 pt cover eyebrows changed to colons |
| 2.0.2 | 2026-12-01 | Grove primaryText darkened to 276C3C for small text on tinted cells; middle-dot guidance for 12 pt text. Lagoon, Grove and Iris test-built on the Fast and Safe Rollouts overview |
| 2.0.1 | 2026-12-01 | Added codeText / codeComment roles to every theme |
| 2.0 | 2026-12-01 | Rebuilt from Burndown-Overview and AppGW-JWT-UserAuth-CSS-DRI; themes with Material-style roles; chart patterns; Azure template, logo and confidentiality footer removed |
