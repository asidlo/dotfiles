---
name: branded-docx
description: >
  Andrew's house style for every Word document Cowork creates for him: proposals, design docs,
  overviews, reports, readouts, memos, plans. Segoe UI / Consolas, a kicker + title + accent
  subtitle + byline title block, numbered sections, solid-header tables, framed TL;DR and Ask
  callouts, captioned figures, and the same four colour themes as branded-ppt (Slate default,
  Ember for Burndown/cost, Grove for health/reliability, Iris for AI/agents). Use whenever a
  .docx or "Word doc", "write-up", "design doc", "proposal", "one-pager" or "report" is being
  created or restyled for Andrew. Do NOT use for decks (branded-ppt), spreadsheets or PDFs.
---

# branded-docx — Andrew's house style for Word (v1.0)

Read `references/house-style-docx.md` (rules HD-01…HD-13, theme table, build recipe, audit
checklist) before building. Load the `docx` skill first; it owns the build tools.

## When to use
Any new Word document for Andrew, or a request to restyle one of his documents "in my style".

## When NOT to use
- Slides or decks: use branded-ppt.
- Spreadsheets, PDFs, emails or Teams posts.
- A document built on someone else's template, or one the user asks to keep in its existing look.

## Workflow (tools named)
1. **Pick the theme** exactly as branded-ppt does (Slate default; Ember for Burndown/cost;
   Grove for health/reliability/growth; Iris for AI/agents). A deck and its document on the same
   subject use the same theme.
2. **Create** with `host-CreateArtifact` (surface live, `.docx`, `content` as Markdown, `theme`): the document from Markdown with the theme palette (accent, ink, muted) passed in the
   same call; write the title block as four short paragraphs, the TL;DR and Ask as one-cell tables,
   numbered `#` sections and lettered `##` subsections.
3. **Format in one batch** with `host-EditArtifact` (a `patches_file`) per the build recipe: Letter page, 1 in margins, running header, Title
   style, every paragraph and table cell set to the HD-02 face/size/colour, Consolas for inline
   code, Medium Shading 1 Accent 1 on data tables, Light Shading Accent 1 on callouts, column
   widths, repeating header rows. If the theme did not land at create, set it in that batch
   together with a text change.
4. **Check**: `host-GetArtifactModel` (render=true), then `core-RenderArtifact` on every page; fix in one pass. Remember a non-Word
   preview shows stock-blue headings; judge colour from the theme, not the preview.
5. **Tell the user** the theme and why, and name any HD-13 limit that applied (no page-number
   footer, plain-text links).

## Guardrails
- A user instruction or a supplied template always wins (HD-12); name any rule not met.
- Never invent content to fill the layout: every fact, figure and name comes from the user's material.
- Never colour body text, and never use a fourth font.
- Edit the user's document in place; never make a second copy to restyle it.
- Never claim a footer, page numbers or live links landed when HD-13 says they cannot.
