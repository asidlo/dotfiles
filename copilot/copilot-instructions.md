# Browser automation

Use Playwright for browser UI actions, including when the browser is visible.
Computer Use is still available for native desktop apps, not for driving browsers.

Before the first browser action in each task, use `ask_user` to offer:

- **Headless** (recommended): run without a visible window.
- **Show browser**: open a separate visible Playwright window.

Honor a mode already specified for this task. Reuse it across steps and retries.
If you cannot ask or no choice is made, pause before launching. Do not prompt for
API, CLI, or file operations that don't drive a browser.

Use a fresh, isolated profile, not an existing browser window or personal profile.
Close the browser when done. If Playwright is unavailable or sign-in requires
interaction, explain the blocker and wait rather than switching modes or tools.

# IcM discussion

Use the `icm-discussion-posting` skill before drafting, previewing, posting,
editing, or reformatting an IcM discussion entry, including follow-ups.
