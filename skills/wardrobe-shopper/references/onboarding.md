# Onboarding (first run, "set me up", "update my measurements")

Run this when the person's profile file does not exist (see references/wardrobe-format.md for paths), or when they
ask "set me up", "onboard me", "update my measurements" or "change my preferences". For an update, read the
existing profile first and ask only about the fields they want to change.

Keep it short: one message per step, each with a compact question list the person can answer in one reply.
Any answer can be "skip": write `unknown` for it and do not ask again until a specific item needs that measurement.
Never put any answer in a search query, URL or form.

## Step 1: Measurements
Ask in one message (use `AskUserQuestion` when available for the system choices, otherwise plain text):

1. Shoe size, plus system: US / EU / UK, and women's or men's
2. Bust / chest (in or cm)
3. Waist
4. Hips
5. Inseam **or** hollow-to-floor (either is fine; both is better)
6. Height, barefoot
7. Typical jean / pant size
8. Typical top size (XS, S, M, L, XL)
9. Optional extras: fit preference (relaxed, fitted, high-rise...), shoulder width, sleeve length, anything else

How-to-measure tips (include them, briefly):
- Use a soft tape, held **level** all the way round, **snug but not tight**; measure over light clothing or none.
- Bust / chest: around the fullest part. Waist: the narrowest part, usually just above the belly button.
  Hips: around the fullest part of the hips and seat, feet together.
- Inseam: crotch to ankle bone along the inside leg (or measure the inseam of pants that fit well).
- Hollow to floor: **barefoot**, standing straight, from the hollow at the **base of the neck** (between the
  collarbones) straight down to the floor. Used for long and formal dresses.
- Height: barefoot, back against a wall.

Store numbers with their unit as given (convert cm to in only when comparing to a chart in inches, and say so).

## Step 2: Style and shopping preferences
Show the defaults from `profiles/_template.md` and ask the person to reply "keep" or change any:
- Price priority (affordable first) and dupes over name brand
- Per-item budget (default: no cap)
- Minimum rating and review count (default: 4.0+ stars, 25+ reviews)
- Shipping / returns (default: prefer free shipping and free returns)
- Preferred stores and stores to avoid (default: none)
- Styles and colours they like, and ones they avoid
- Country they ship to

## Step 3: Write and confirm the profile
1. Copy `profiles/_template.md`, fill in the answers (`unknown` for skips, defaults for "keep"), and set the
   heading to `# Profile: <name>` (use "me" for the person's own profile).
2. Write it to the person's own OneDrive (paths and write steps: references/wardrobe-format.md). Never write it
   inside the skill folder.
3. Read the file back and confirm the values match what you wrote. If the write or read-back fails, say so, show
   the profile in chat, and do not claim it was saved.
4. Show a short summary: the measurements stored, what was skipped, and any preference that differs from the
   defaults.

## Step 4: Build the wardrobe (optional)
Invite them: "Want to add clothes you already own? Upload photos (one item or several laid out together) or type a
list. You can add more any time, or skip this for now."
- For each photo, identify every visible item; for a list, parse each line. Fill the wardrobe columns
  (references/wardrobe-format.md), asking only for size when it matters and is unknown.
- Show the rows to be added, write them to the person's wardrobe file, then confirm what was added
  ("Added 4 items: 001-004").
- Keep accepting more photos or lists until they say they are done. Onboarding is complete without a wardrobe.

After onboarding, continue with the original request if there was one (e.g. the item they wanted to find).
