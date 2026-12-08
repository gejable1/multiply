# Spec 006 — Tagalog upload in Devotional Admin (any church's pastor)

**Files:** `devotional_admin.html`, `md_manual.html` (manual rule). **No SQL** (uses the `*_tl` columns and
`tl_status` from migration 129). **No `multiply_shared.js` change** (no `?v=` bump).

## Why
Today, Tagalog devotionals can only be loaded by a SQL script (Claude) or typed one day at a time in the
editor's "Tagalog version" section. The Pastor wants **every church's pastor** (Rosehill, Canlubang, and future
churches) to upload a whole month of Tagalog themselves, the same way they upload English.

## What to build
1. **A language switch on the Bulk Paste tab:** two pills at the top, **🇺🇸 English | 🇵🇭 Tagalog**. Default English.
   English behaves **exactly as today**. Choosing Tagalog changes the help text, the placeholder and the parse/save
   path below. The switch also applies to **📄 Upload Source File** (.docx/.txt).
2. **Tagalog parser** (new function, e.g. `parseDevoTextTL`; reuse `parseChunk` where it fits; new names unique):
   - **Date lines:** Tagalog months (Enero, Pebrero, Marso, Abril, Mayo, Hunyo, Hulyo, Agosto, Setyembre, Oktubre,
     Nobyembre, Disyembre) and optional Tagalog weekdays (Lunes, Martes, Miyerkoles/Miyerkules, Huwebes, Biyernes,
     Sabado, Linggo). English months and days are also accepted. Example: `☀️ Martes, Disyembre 1, 2026: Nabunot, Pero Hindi Nakalimutan`.
   - **Section labels** (emoji-tolerant; English labels accepted too):
     - story: Kuwentong Paglalarawan · Kuwento
     - passage: Talata · Kasulatan
     - explanation: Paliwanag
     - response: Tugon
     - prayer: Panalangin
     - weekly summary: Lingguhang Buod
   - **Skip lines:** week headers (`Unang/Ikalawang/Ikatlong/Ikaapat/Ikalimang Linggo`, `Linggo N`, `Week N`) and the
     `(English: …)` line under the title in our draft format.
   - **Title** = the text after the date line's colon (or a `Pamagat:` line).
   - **Passage:**
     - Keep the passage text as `scripture_text_tl` **only if** it differs from the English `scripture_text` of that day,
       after trimming whitespace.
     - Our drafts carry the English verses as a reference; those must NOT be saved as Tagalog.
     - The scripture reference line is never saved (`scripture_ref` is shared).
3. **Preview (same look as English) with a status per day:**
   - ✅ **will update**: an English entry exists for that date in this church.
   - ⚠️ **no English entry yet, skipped**: upload English first. These days are **never created** from Tagalog alone.
   - 🔒 **already Reviewed, kept**, unless the box in step 4 is ticked.
   - Plus the usual parse issues (missing sections) listed per day.
4. **Save controls (Tagalog only):**
   - A **Status for these days** selector: **Draft** (default) | **Reviewed (publish now)**.
   - A checkbox **"Replace days already Reviewed"** (unchecked by default), with a confirm dialog naming how many.
   - **Save** writes ONLY `title_tl, story_tl, explanation_tl, response_tl, prayer_tl, weekly_summary_tl, scripture_text_tl`
     (as above), `tl_status` and `updated_at`, as an `update` by `id` of the existing row.
   - **Never insert. Never touch an English column.**
   - A blank Tagalog section in the paste leaves that `_tl` field as it is (it doesn't blank it).
   - The toast reports the counts, e.g. "20 updated · 7 skipped (no English) · 0 kept".
5. **Church scoping:** reads and writes go through the existing church-scoped client and RLS (the `devotionals`
   policies from 025). A pastor only ever sees and updates their own church's days. Add no service-role key and no RPC.
6. **If 129 hasn't been run** (the `_tl` columns are missing): hide the Tagalog pill and show "Run migration 129 to add Tagalog."
7. **Manual:** in `md_manual.html` Chapter 3 §6 "The Tagalog version", replace the "Claude translates and loads" step
   with how to upload Tagalog: Bulk Paste → 🇵🇭 Tagalog → Upload Source File or paste → Parse & Preview → choose
   Draft/Reviewed → Save. Keep the Draft → Reviewed explanation, and the note that English must be uploaded first.
   Same plain, phone-first wording.

## Must NOT change
- English parsing, English preview, English save (both buttons), the single-entry editor, the calendar badges.
- MMT/MLT/public-page Tagalog display (Spec 004). `public_devotional*` functions. Other tabs.

## Test scenarios (practice data, test church or test dates only)
1. **Our draft format:** paste or upload the December Tagalog draft file (`RCC_Devotional_Guide_2026-12_Daniel_TAGALOG_DRAFT.docx`
   format; make a 3-day sample with invented text if you need one). Days parse with title, story, explanation, response
   and prayer, plus the weekly summary on Saturdays. The English verses are NOT saved to `scripture_text_tl`. The
   `(English: …)` line and the week headers don't leak into any field.
2. **Plain format:** `Disyembre 3, 2026` + `Pamagat:` + Tagalog labels → parses.
3. **Mixed:** Tagalog date lines with English section labels → parses.
4. **Draft save:** 5 days with English → `tl_status='draft'`. MMT still shows English for those days. The badges show "TL draft".
5. **Reviewed save:** the same days → MMT shows the EN|TL switch, and the badges show "TL ✓".
6. **No English yet:** a Tagalog day with no English row → listed as skipped. **No row is created.**
7. **Already Reviewed:** an untouched day stays as it is. With the box ticked and confirmed → replaced.
8. **Blank section:** a day missing its "Tugon" keeps its existing `response_tl`.
9. **Two churches:** a Canlubang L5 (test) uploads → only Canlubang rows change. Rosehill rows are untouched (query both before and after).
10. **English unchanged:** run an English bulk import afterwards and confirm it behaves exactly as before (both save buttons), with the Tagalog kept.
11. **Before 129:** with the columns missing (stub), the Tagalog pill is hidden and the note shows. English still works.
12. **Phone:** 360/390 px, no sideways scroll, pills and buttons ≥ 40 px. Screenshots of the Tagalog preview (EN/TL pill on), the
    skipped/kept states, and the save controls. `node --check` on the extracted scripts.

## Pastor's manual steps
None after merge: hard-refresh Devotional Admin.
