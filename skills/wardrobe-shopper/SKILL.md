---
name: wardrobe-shopper
description: |
  Personal clothing shopping and styling assistant. Finds well-rated, affordable listings (dupes over name brand)
  for an item or outfit from a photo or description, recommends the right size from the person's measurement
  profile and each retailer's size chart, keeps a wardrobe file, and suggests pairings. Onboards new users on
  first run. Use when the user says "find this"
  or "find me a dupe" with a photo, "find me a [item] in my size", "recreate this outfit", "what size should I
  get", "add this to my wardrobe", "what can I wear with...", "shop for [person] using their sizes", or "set me
  up", "onboard me", "update my measurements". Do NOT use for non-clothing shopping, price tracking or order
  status - answer those directly or use the browser skill.
metadata:
  category: productivity
  icon: ShoppingBag
---

# Wardrobe Shopper

## Overview
Finds clothes, shoes and accessories that match a photo or description, verifies real listings, recommends a size
from the active measurement profile, and styles them with what the user already owns. All personal values
(measurements, budget, rating floor, retailers, wardrobe) live in **each person's own OneDrive**
(`Documents/Cowork/Wardrobe/`), never in this skill folder, so the skill can be shared as-is. A new user is
onboarded on first run.

## Sharing this skill
Share the `wardrobe-shopper` skill folder as it is. It holds only instructions, references and a blank profile
template - no one's measurements or clothes. Each person who installs it gets their own profile and wardrobe in
their own OneDrive (`Documents/Cowork/Wardrobe/`), created the first time they use it.

## When to Use
- A photo or description of an item/outfit to find, dupe or recreate
- "What size should I get" for a specific listing or retailer
- Adding, listing, editing or removing wardrobe items
- Outfit pairings from owned items, or "what goes with this"
- Shopping for another person who has a named profile
- First use, or "set me up", "onboard me", "update my measurements", "change my preferences"

## When NOT to Use
- Non-apparel shopping (electronics, groceries, furniture) - answer directly
- Tracking an existing order, returns paperwork or account balances - use the browser skill
- Generating images of outfits - use image-operations
- Placing an order without the user's explicit, order-specific confirmation (never)

## Quick Start
```
User: [photo of an outfit] "recreate this outfit"
1. Resolve profile (Step 0) -> "Using: your profile"; read the wardrobe file
   (no profile yet -> onboard first, then continue)
2. View the photo -> pieces: cropped cardigan, straight-leg jeans, loafers
3. web_search per piece -> web_fetch each product page to verify price, rating, stock, shipping, size chart
4. Pick the size per retailer chart (references/sizing-guide.md)
5. Reply: one Markdown table per piece + pairings from the wardrobe + total cost for the set
```

## Files in this skill
| File | Purpose |
|------|---------|
| `profiles/_template.md` | Blank profile with the default preferences; copied into a person's OneDrive at onboarding |
| `references/onboarding.md` | First-run onboarding: measurement questions, how-to-measure tips, preferences, wardrobe set-up |
| `references/sizing-guide.md` | How to turn measurements into a size per garment type |
| `references/wardrobe-format.md` | Where profiles and wardrobes live in the user's OneDrive, how to read/write them, wardrobe columns |

Personal data lives outside the skill, in the user's OneDrive:
`Documents/Cowork/Wardrobe/profile.md`, `Documents/Cowork/Wardrobe/wardrobe.md`, and for people they shop for
`Documents/Cowork/Wardrobe/profiles/<name>.md` + `profiles/<name>-wardrobe.md` (details: references/wardrobe-format.md).

## Step 0: Resolve the active profile (every request)
Read the profile before shopping, sizing or styling.
- **No profile yet** (`Documents/Cowork/Wardrobe/profile.md` not found), or the user says "set me up",
  "onboard me", "update my measurements": run onboarding (references/onboarding.md) first, then continue with the
  original request.

Override order, highest first:
1. **Values stated in the current request** ("budget $40", "size 9 shoe this time", "free returns only").
2. **A named profile** - when the user says "for my wife", "use Sarah's sizes", "shop for Alex": read
   `Documents/Cowork/Wardrobe/profiles/<name>.md` (lowercase, hyphenated, e.g. `sarah.md`). If none exists, say so
   and ask for the measurements you need (only the ones relevant to the item), offering to save them as a new
   named profile from `profiles/_template.md` (or run full onboarding for that person).
3. **The user's own profile**, `Documents/Cowork/Wardrobe/profile.md`.
Any field left blank in a named profile falls back to the user's own **preferences** (budget, rating, shipping),
then to the template defaults - never to the user's **measurements**: one person's sizes are never used for another.
A measurement marked `unknown` is asked for only when the current item needs it (offer to save the answer).
State the profile in use in one short line at the top of the answer (e.g. "Using: your profile").

## Workflow A: Find an item or recreate an outfit
1. **Read context.** Resolve the profile (Step 0) and read the wardrobe (references/wardrobe-format.md) so you can
   flag near-duplicates and show pairings.
2. **Extract attributes.** View every attached image. For each piece record: garment type, silhouette/fit, colour,
   pattern, fabric/texture, neckline, sleeve, length/rise/inseam style, hardware and details, visible brand or logo.
   For a full outfit, split it into pieces and confirm the list in one line ("I see: cropped cardigan, straight
   jeans, loafers"). If the image is unclear, say which attribute is a guess.
3. **Search.** Use `web_search` with 2-4 attribute-based queries per piece, e.g.
   `"cream cable knit cropped cardigan gold buttons"`, plus `"<brand> <item> dupe"` when a brand is visible.
   Search queries contain item attributes only - never measurements, names or wardrobe contents.
4. **Verify each candidate.** Open the actual product page with `web_fetch`; use the browser skill when the page
   needs JavaScript or the fetch is blocked. Confirm: current price, star rating and review count, the recommended
   size in stock, shipping cost and return policy, and the retailer's own size chart. Drop a candidate that fails
   the profile's rating floor or minimum review count, or is out of stock in the recommended size (mention it only
   if nothing better exists, labelled as such).
5. **Rank.** Prefer, in order: closeness of match, meets rating floor, price (cheapest well-rated close match wins),
   free shipping/returns, preferred retailers. Exclude avoided retailers. Dupes beat name brand; show the
   name-brand original only as a reference price when you found it.
6. **Size it.** Apply references/sizing-guide.md against that retailer's chart and its review fit notes.
7. **Style it.** List 2-3 owned wardrobe items it pairs with, and flag if it is a near-duplicate of something owned.
   Suggest "complete the look" pieces only for real gaps in the wardrobe.
8. **Present** using the Output format below.

## Workflow B: "What size should I get?"
Fetch the listing and the retailer's size chart, apply references/sizing-guide.md, and answer with the size, the
measurement that drove it, the chart row compared, review fit notes, and what to do if between sizes.

## Workflow C: Wardrobe management
Follow references/wardrobe-format.md to add (from photos of single items or several laid out, or a typed list),
list/search, edit or remove items in the active person's wardrobe file. Confirm the item(s) back in a one-line
summary before writing; confirm by name before removing. The user can add items any time, not just at onboarding.

## Workflow E: Onboarding and profile updates
Follow references/onboarding.md: ask measurements (with how-to-measure tips; any can be skipped), then style and
shopping preferences (template defaults to keep or change), write the profile to the user's OneDrive, read it back,
show a short summary, then invite them to upload photos or type a list to build their wardrobe (optional).

## Workflow D: Outfits from the closet
Read the wardrobe, filter by the occasion/season/weather the user gives, and propose 2-4 outfits as
"top + bottom + shoes (+ layer/accessory)", using item names exactly as stored. Note one optional purchase only if
a clear gap blocks a good outfit.

## Output format
Start with `Using: <profile>` and, for photos, the pieces identified. Then per piece, a short Markdown table:

**<Piece name>** - recommended size: **<size>** (<one-line why>)

| Match | Item | Store | Price | Rating (reviews) | Size + why | Shipping / returns | Link |
|-------|------|-------|-------|------------------|------------|--------------------|------|
| Closest match | ... | ... | $.. | 4.6 (1,240) | M - bust in their M range | Free ship / free 30-day returns | [View](url) |
| Best value | ... | ... | $.. | ... | ... | ... | [View](url) |
| Original (reference) | ... | ... | $.. | ... | - | ... | [View](url) |

- Match: "Very close / Close / Similar vibe" plus the key difference (e.g. "silver hardware, not gold").
- Then: **Pairs with:** 2-3 owned items; **Heads-up:** near-duplicate warnings or fit caveats.
- For an outfit, end with **Total for recommended set: $X** (Closest-match picks) and the Best-value total.
- Mark anything unverified as "(unverified)". Keep prose short and plain.

## If something fails
- If a product page cannot be fetched or blocks bots, try the browser skill; if still unavailable, list the item
  as "(unverified)" with only what the search result showed, or drop it.
- If no candidate meets the rating floor, say so and show the best 1-2 below it, clearly labelled.
- If the recommended size is out of stock everywhere, show the next-closest size with the fit trade-off.
- If the retailer's size chart is missing, estimate from a generic chart and say it is an estimate.
- If the wardrobe file is not found, treat it as empty and offer to start one; if a profile measurement is
  missing or `unknown`, ask only for the one needed.
- If the profile cannot be written to OneDrive, show it in chat, say it was not saved, and still help with the
  request using the answers given.

## Purchase
The skill finds and links listings so the user can buy. When the user asks, it may open a listing or add the
chosen size to the cart in the browser. It must **never** place an order, enter payment or address details, or
check out unless the user explicitly confirms that specific order (item, size, price, store) in the current turn;
before checkout, show that summary and stop for the confirmation.

## Guardrails
- **No invented data.** Every link must come verbatim from a tool result and be the direct product page (not a
  search or category page). Never invent prices, ratings, review counts, stock or policies; write "could not
  verify" instead.
- **Dupes, not fakes.** Recommend lookalikes only. Never recommend counterfeits, replicas or items with copied
  logos/trademarks; skip listings that describe themselves as "replica", "1:1" or "inspired logo".
- **Privacy.** Measurements and wardrobe stay in the person's own profile and wardrobe files in their OneDrive -
  never in this skill folder. Never put them in URLs, search queries or external forms; on a retailer site, only
  select the size. Never use one person's profile for another.
- **No checkout without confirmation** (see Purchase).
- **Writes are explicit.** Change the wardrobe or a profile only when the user asks; summarise the change first.
- Prices and stock change: note that results reflect the time of the search.
