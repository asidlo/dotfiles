---
name: icm-discussion-posting
description: |
  Use when drafting, previewing, posting, replying to, editing, or reformatting an IcM incident discussion entry.
  Includes investigation updates, handoffs, mitigation notes, RCAs, engineering addenda, and follow-ups like
  "post that to the IcM" or "fix the spacing on my entry". Not for read-only triage or incident field changes.
metadata:
  category: writing
---

# IcM discussion posting

1. **Identify the request.** Confirm the incident and read the latest discussion.
   For an edit, match the author and the specific entry, not just the latest comment.
   Ask if the target is ambiguous. A discussion entry is not the incident summary.
2. **Write for the next reader.** Lead with the finding or the ask and owner.
   Separate reported impact, direct observations, and hypotheses. Include only
   relevant evidence, recovery, unknowns, and next steps. Label times in UTC.
   An update should add information rather than repeat earlier posts.
3. **Format the HTML.** Follow [HTML formatting](references/html-formatting.md).
   Use [the examples](references/posting-examples.md) for a short update or a
   longer timeline. Omit empty sections. Keep short notes short.
4. **Honor the requested action.** For a draft or "show me first", show a
   readable preview and stop. Only publish or change an entry when requested.
   A formatting-only edit preserves the words, links, mentions and table data.

## Publish or edit

- **New entry:** Use the IcM discussion tool with `contentType: Html`, the
  appropriate data classification, a short title, and a sanitized HTML fragment.
  Check for an existing copy before posting. Don't change incident fields or send
  a Teams message as a side effect.
- **Notify someone:** Resolve the intended person first. Use the portal's `@`
  picker and select the matching contact. Styled names, email links and typed
  `@alias` text alone do not notify people. Report any unconfirmed notification.
- **Existing entry:** Use the author's **More items > Edit > Update** in the
  portal. Never substitute a new post. For a formatting-only change to a
  structured entry, use [the formatting helper](scripts/edit-discussion.py).
  For a wording change, edit only the requested content in the existing editor.
  If the entry changed since review, re-read it before applying anything.

## Browser steps

Follow the personal browser instructions. When running standalone, ask once per
task for **Headless** or **Show browser** unless the user already chose. Use only
Playwright with an isolated temporary profile. If sign-in needs interaction,
pause and ask rather than taking over an existing window.

The helper uses Edge and Python Playwright. Prefer the interpreter in
`~/.venvs/icm-discussion-posting` (`Scripts\python.exe` on Windows, `bin/python`
on Linux). On a new machine, create that venv and install `playwright` in it,
or use `uv run` with the script's inline dependency. From the skill folder,
pass `--mode headless` or `--mode visible` for the user's choice. Supply the
exact visible first heading, not the incident title.

```text
python scripts/edit-discussion.py INCIDENT_ID --author ALIAS --title "Entry heading" --mode MODE
```

By default this previews the formatting in the editor without saving. Add
`--apply` only for a requested edit. The helper handles the block layout in the
examples, not arbitrary rich text. If it cannot identify the target or layout,
inspect it rather than relaxing the checks.

## Verify

Read back the entry and confirm the expected author, content, links and mentions.
For edits, verify the same entry changed and no duplicate appeared. After a
formatting change, reload the portal and check the rendered spacing, sizes and
contrast; the editor can transform HTML on save. If a write times out, check the
discussion before any retry. Report what actually changed and link to the incident.
