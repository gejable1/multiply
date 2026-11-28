# Spec 005 — test results (practice data only)

Run: `node browser005.js <repo> - <out>`. The REAL `member_tool.html` in Chromium against a local fake Supabase
with four test members (Pastor L5, officiant L3, LC leader L2, requester L1) and practice `service_requests`.
The fake returns **every** row to every viewer (no RLS), so the client "who sees it" filter is what is tested.
Clock: Sat 2026-11-28 09:00 Manila (scenario 8 also 2026-11-27 23:30).

| # | Scenario | Result |
|---|----------|--------|
| 1a | L5, scheduled today, no officiant | PASS — Today card, expanded: time, place, requester (live name, not the stale mirror), `tel:` link (40 px), detail field, notes, "Your note" |
| 1b | L5, service in 5 days | PASS — collapsed chip "⛪ Thu, Dec 3 · Child dedication · 10:00 AM"; tap expands (child, birthdate, sponsors); reload keeps it open |
| 2 | Officiant (non-L5) | PASS — tomorrow → one Tomorrow card (expanded); the +9-day wedding and a cancelled one do not show |
| 3 | LC leader of the requester (not officiant) | PASS — no banner; container empty and hidden |
| 4 | Requester | PASS — no banner |
| 5 | requested / done / declined / cancelled / yesterday | PASS — never cards; query is `status=eq.scheduled`, `scheduled_date` gte today, lte today+7 |
| 6 | L5 with 2 `requested` | PASS — "📥 2 new service requests waiting to be scheduled →" (48 px) opens `multiply_dashboard.html`; with 0: no line |
| 7 | Tagalog | PASS — all 11 checked labels in Tagalog (Ngayon, Kailan, Saan, Humiling, field labels, Tala, Iyong tala, funeral option label, pending line); no English labels visible |
| 8 | Edge cases | PASS — missing time → "time to be confirmed"; unknown type `baptism_party` shown as is with its detail; 6,700-char notes wrap, no sideways scroll at 360; at 11:30 PM Nov 27 the Nov 28 service is "Tomorrow" |
| 9 | Preaching + service | PASS — both show; preaching banner first, service banner directly under it |
| 10 | 360 / 390 / desktop | PASS — no sideways scroll; smallest tap target 40 px; `node --check` on all 3 inline script blocks |
| 11 | Page errors | PASS — none |

Screenshots: `today_card_en_{360,390,desktop}.png`, `today_card_tl_390.png`, `collapsed_chip_390.png`,
`edge_long_notes_360.png`, `preaching_and_service_390.png`.
