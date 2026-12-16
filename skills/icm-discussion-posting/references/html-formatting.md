# IcM HTML formatting

Use an HTML fragment with inline styles. Escape text and attribute values,
use descriptive HTTPS links, and keep scripts, external styles, and embedded
resources out of the post.

| Element | Format |
| --- | --- |
| Body, links, mentions, timeline cells | Match the composer: **Calibri 11pt**, normal line height, no outer padding |
| Title, if needed | **18px**, bold |
| Section headings and table headers | **16px**, bold |
| Paragraphs and sections | One explicit `<div><br></div>` between blocks |
| Tables | One blank line before and after, collapsed borders, padded left-aligned cells |

Match the typeface as well as the size: Segoe UI at 11pt with 1.5 line spacing
looks larger than a normal discussion entry. Keep headings next to the text
they introduce. A short update doesn't need a title or table. Use a two-column
timeline for several related observations.
HTML source newlines and paragraph margins alone don't reliably create spacing.

**Contrast:** Use the editor's normal foreground and leave the background unset.
For submitted HTML, use `color: rgb(0, 0, 0)` on text blocks and cells so IcM
can adapt it for dark mode. Don't force a white background or use muted gray
for body text. Let the portal style links and real mentions. When editing in
Playwright, copy the default discussion editor's native text color rather than
hardcoding the currently rendered dark-mode color.

**After saving:** Check ordinary sentences and cells against the default
discussion composer (11pt is about 14.67 CSS pixels). Verify that blank lines
have height and that headings, text, links and table cells remain legible on
the actual background. Make any correction in place.
