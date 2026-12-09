# Data files: profiles and wardrobes

Personal data never lives in the skill folder. Each person's profile and wardrobe live in **their own OneDrive**,
in a data folder the skill creates on first use:

| File | Path in the user's OneDrive |
|------|-----------------------------|
| The user's own profile | `Documents/Cowork/Wardrobe/profile.md` |
| The user's own wardrobe | `Documents/Cowork/Wardrobe/wardrobe.md` |
| A named profile (someone they shop for) | `Documents/Cowork/Wardrobe/profiles/<name>.md` |
| That person's wardrobe | `Documents/Cowork/Wardrobe/profiles/<name>-wardrobe.md` |

`<name>` is lowercase with hyphens (e.g. `sarah`, `mary-ann`). The skill folder holds only the blank
`profiles/_template.md`.

## Reading
Use `tool_search_tool` to load the OneDrive tools if they are not loaded. Get the drive with `GetDefaultDrive`,
then `GetDriveItem` with `item_path` set to the path above (fall back to `SearchDrive` for the file name), then
`ReadFileContent` (`mode="download"` for `.md`).
- Profile not found -> the person has not onboarded: run references/onboarding.md (for a named profile, offer to
  create one, asking only for the measurements the current item needs).
- Wardrobe not found -> treat it as empty and say so; create it on the first add.

## Writing
- **New file:** write it in the workspace (`working/`), make sure the folder exists (`CreateFolder` under
  `Documents/Cowork`, then `Wardrobe`, then `profiles` if needed; it is idempotent), then `UploadFileContent` with
  `source_workspace_path`, `file_name` and `parent_path`.
- **Existing file:** `ReadFileContent` with `mode="download"`, edit the downloaded `cloud/...` copy, then
  `UploadFileContent` with `workspace_path` to write it back in place.
- After every write, read the file back to confirm it landed. If no OneDrive write tool is available or the write
  fails, show the updated content in chat and say it could not be saved.

## Wardrobe format
A Markdown table, one row per item, header exactly:

```
| ID | Category | Item | Colour | Fabric | Brand | Size | Season | Occasion | Notes | Photo |
|----|----------|------|--------|--------|-------|------|--------|----------|-------|-------|
| 001 | Tops | Cream cable-knit cropped cardigan | Cream | Cotton blend | Abercrombie | S | Fall, Winter | Casual, Work | Gold buttons | (link) |
```

- **ID:** 3-digit, next unused number. Never reuse a removed ID.
- **Category:** Tops, Bottoms, Dresses, Outerwear, Shoes, Bags, Accessories, Activewear, Formal.
- **Season:** Spring, Summer, Fall, Winter or All. **Occasion:** Casual, Work, Formal, Going out, Active, Lounge.
- **Photo:** optional link to a photo the user saved in their own OneDrive; never upload photos elsewhere.

## Operations
- **Add (photos or text):** a photo may hold one item or several laid out; identify each visible item. Fill the
  columns (ask only for size if unknown and relevant; leave other unknowns blank), show the row(s), write, then
  confirm what was added by ID.
- **List / search:** filter by any column ("my black tops", "summer work shoes") and show a compact table.
- **Edit:** match by ID or name, show before/after, then write.
- **Remove:** confirm the item by ID and name first, then write.
- **Near-duplicate check (when shopping):** same category + similar colour + similar silhouette = flag it.
