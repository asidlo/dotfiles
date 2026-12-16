# /// script
# dependencies = ["playwright"]
# ///
"""Reformat one existing, titled IcM discussion entry in Playwright."""

import argparse
import sys

from playwright.sync_api import sync_playwright


def find_entry(page, title, author):
    heading = page.get_by_text(title, exact=True)
    heading.first.wait_for(state="visible", timeout=30000)
    row = page.get_by_role("listitem").filter(has=heading)
    if row.count() != 1 or row.inner_text().strip().split("\n")[0].casefold() != author.casefold():
        raise ValueError("Expected one entry with this heading and author")
    row.scroll_into_view_if_needed()
    return row, row.locator("icm-rich-text").filter(has=heading)


def content(entry):
    return entry.evaluate("""el => {
        const root = el.shadowRoot || el;
        return {
            text: root.textContent.replace(/\\s+/g, ' ').trim(),
            links: [...root.querySelectorAll('a')].map(a => a.href),
            mentions: [...root.querySelectorAll('[data-alias]')].map(n =>
                [n.dataset.alias, n.dataset.email]),
            cells: [...root.querySelectorAll('th,td')].map(n => n.textContent)
        };
    }""")


def format_blocks(editor, title, native):
    # Preserve the editor's native color expression, not the current theme's computed RGB.
    editor.evaluate("""(el, {title, native}) => {
        let body = el;
        while (body.children.length === 1 && body.firstElementChild.tagName === 'DIV')
            body = body.firstElementChild;
        const blocks = [...body.children].filter(n => n.textContent.trim());
        if (blocks.length < 2 || blocks[0].textContent.trim() !== title ||
            !blocks.every(n => n.matches('div,p,table')) ||
            blocks.some(n => !n.matches('table') && n.querySelector('div,p,table')) ||
            el.querySelector('img,iframe,ul,ol,pre,video,div[contenteditable=false]') ||
            [...body.childNodes].some(n => n.nodeType === 3 && n.textContent.trim()))
            throw Error('Expected a titled block entry, not arbitrary rich text');

        const heading = n => n.matches('div,p') && n.children.length === 1 &&
            n.firstElementChild.matches('strong:not([data-alias]),b') &&
            n.firstElementChild.textContent === n.textContent;
        for (const n of el.querySelectorAll('div,p,span,strong,b,table,th,td,tr')) {
            if (n.closest('a,[data-alias]')) continue;
            n.style.removeProperty('background-color');
            n.style.removeProperty('font-size');
            n.style.removeProperty('font-family');
            n.style.removeProperty('line-height');
            if (n.matches('div,p')) n.style.removeProperty('padding');
            n.style.color = native.color;
        }
        for (const n of [body, ...body.querySelectorAll('table')]) {
            n.style.fontFamily = native.family;
            n.style.fontSize = native.size;
            n.style.lineHeight = native.lineHeight;
        }
        for (const n of body.querySelectorAll('th')) n.style.fontSize = '16px';
        for (const n of [...body.children])
            if (n.matches('div,p,br') && !n.textContent.trim()) n.remove();
        blocks.forEach((n, i) => {
            n.style.margin = '0';
            if (!i) n.style.fontSize = '18px';
            else if (heading(n)) n.style.fontSize = '16px';
            const followsHeading = i > 1 && heading(blocks[i-1]) && !n.matches('table');
            if (i && !followsHeading) {
                const gap = document.createElement('div');
                gap.append(document.createElement('br'));
                n.before(gap);
            }
        });
        el.dispatchEvent(new InputEvent('input', {bubbles: true}));
    }""", {"title": title, "native": native})


def edit(page, title, author, apply):
    row, entry = find_entry(page, title, author)
    original = content(entry)
    discussion = page.locator('[contenteditable=true][aria-label^="Discussion"]')
    native = discussion.evaluate("""e => {
        const n = e.firstElementChild, s = getComputedStyle(n);
        return {color: n.style.color, family: s.fontFamily, size: n.style.fontSize,
                renderedSize: s.fontSize, lineHeight: s.lineHeight, renderedColor: s.color};
    }""")
    if not all(native.values()):
        raise ValueError("Could not determine the default discussion style")
    row.get_by_role("button", name="More items", exact=True).click()
    page.get_by_role("menuitem", name="Edit", exact=True).press("Enter")
    editor = discussion.filter(has_text=title)
    editor.wait_for(state="visible")
    if content(editor) != original:
        raise ValueError("Editor contents differ from the original entry")
    editor.focus()
    format_blocks(editor, title, native)
    if content(editor) != original:
        raise ValueError("Content changed during formatting; not saving")
    if not apply:
        print(editor.inner_html())
        return

    # The inline editor shares the page with a separate new-discussion composer.
    panel = editor.locator("../../..")
    if panel.locator("[contenteditable=true]").count() != 1:
        raise ValueError("Could not isolate the edit controls")
    panel.get_by_role("button", name="Update", exact=True).click()
    editor.wait_for(state="detached")
    page.reload(wait_until="domcontentloaded")
    _, saved = find_entry(page, title, author)
    if content(saved) != original:
        raise RuntimeError("Content differs after save; inspect the entry before retrying")
    print(saved.evaluate("""(el, native) => {
        const root = el.shadowRoot;
        const gaps = [...root.querySelectorAll('div > br:only-child')].map(n => n.parentElement.offsetHeight);
        const body = [...root.querySelectorAll('div,p,td')].filter(n =>
            [...n.childNodes].some(c => c.nodeType === 3 && c.textContent.trim()));
        const matches = n => {
            const s = getComputedStyle(n);
            return s.fontSize === native.renderedSize && s.fontFamily === native.family &&
                s.lineHeight === native.lineHeight && s.color === native.renderedColor;
        };
        if (!gaps.length || gaps.includes(0) || !body.length || !body.every(matches))
            throw Error('Check the saved spacing and text style before retrying');
        return {font: native.family, size: native.size, lineHeight: native.lineHeight, gaps};
    }""", native))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("incident_id", type=int)
    parser.add_argument("--author", required=True)
    parser.add_argument("--title", required=True)
    modes = ("headless", "visible")
    parser.add_argument("--mode", choices=modes)
    parser.add_argument("--apply", action="store_true", help="Save this formatting-only edit")
    args = parser.parse_args()
    if args.incident_id <= 0 or not args.title.strip() or not args.author.strip():
        parser.error("Supply a positive incident ID, author alias and exact heading")
    if not args.mode and sys.stdin.isatty():
        print("Playwright: headless or visible (show browser)? ", end="", flush=True)
        args.mode = sys.stdin.readline().strip().lower()
    if args.mode not in modes:
        parser.error("Choose --mode headless or --mode visible before launching Playwright")
    url = f"https://portal.microsofticm.com/imp/v5/incidents/details/{args.incident_id}/summary"
    with sync_playwright() as pw:
        with pw.chromium.launch_persistent_context(
            "", channel="msedge", headless=args.mode == "headless"
        ) as context:
            page = context.pages[0]
            page.goto(url, wait_until="domcontentloaded")
            sign_in = page.get_by_role("link", name="Sign in", exact=True)
            sign_in.or_(page.get_by_text(args.title, exact=True)).first.wait_for(state="visible")
            if page.url.startswith("https://portal.microsofticm.com/sso2/IdentityProviderSelection"):
                provider = page.locator('input[name="identityProvider"]:checked')
                if provider.get_attribute("value") not in ("AzureActiveDirectory", "EntraID-OIDC"):
                    raise RuntimeError("Select the intended identity provider before continuing")
                sign_in.click()
            page.wait_for_url(url, timeout=60000)
            edit(page, args.title, args.author, args.apply)


if __name__ == "__main__":
    main()
