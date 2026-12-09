# Spec 007 — test results

Practice data only (two practice churches, 🧪 test members). Nothing touched the live database.

## Edge Function (`auth-login`) — the REAL `index.ts` in Deno 2.9 against a fake PostgREST

Run: `node ef007.js <index.ts> <deno> <dir with deno.json>` (djwt 3.0.2 mapped to its identical JSR copy; deno.land is not reachable from the test machine).

| # | Check | Result | Actual |
|---|---|---|---|
| E1 | churches: active only, safe fields, branding sanitized | ✅ PASS | {"churches":[{"name":"Canlubang Grace Baptist Church","slug":"cgbc","branding":{}},{"name":"Rosehill Christian Church","slug":"rosehill","branding":{"logo_url":"https://example.org/rose.png","primary":"#123456"}}]} |
| E2 | search without a church: no names (church first) | ✅ PASS | {"results":[],"church":null,"error":"church_required"} |
| E3 | search inside one church only; slug-only call brands; unknown / inactive church → nothing | ✅ PASS | cgbc Juan Tester; rosehill Juan Practice; slug-only church Canlubang Grace Baptist Church; unknown 0; inactive 0; no hash leaked true |
| E4 | login: 24-hour JWT + app_sessions.expires_at 24 h | ✅ PASS | exp in 24.00 h; claims church c-rose, level 5; app_sessions expires in 24.00 h |
| E5 | refresh: fresh 24-hour JWT, fresh claims, same shape as login, app_sessions stamped | ✅ PASS | status 200; keys expires_at,profile,token; new exp in 24.00 h; level 4; church c-rose; app_sessions 2026-12-10T09:13:16.159Z → 2026-12-10T09:13:17.000Z |
| E6 | refresh security: every bad token → 401 {error:"expired"} | ✅ PASS | tampered (church_id edited, old signature): 401 expired; signed with a wrong secret: 401 expired; expired: 401 expired; deleted member: 401 expired; validly signed but church_id ≠ the member's church: 401 expired; no token: 401 expired; garbage token: 401 expired |
| E7 | PIN rules unchanged (wrong PIN 401, set_pin on a set PIN 409) | ✅ PASS | 401 invalid_login; 409 pin_already_set |

## Browser (Chromium) — the REAL shell, login, stub and tools against a fake auth-login + fake PostgREST

Run: `node browser007.js <repo> <out>`. Clock Wed 2026-12-09 09:00 Manila.

| # | Scenario | Result | Actual |
|---|---|---|---|
| 1 | The bounce is gone: expired → the MAIN login full screen → back in the same tool | ✅ PASS | first visit → member_login.html?next=index.html; home tools [Member Tool,Leader Tool,Dashboard]; expired + tap Dashboard → top member_login?next=index.html#md, login inside overlay false, Desktop/Mobile chooser false; after login → #md overlay true multiply_dashboard.html?embed=1; MLT re-gate inside overlay → top login next=#mlt true (top window true); back in #mlt lc_leader_tool.html?embed=1; MMT re-gate → top login next=#mmt true |
| 2 | Old links: leader_login.html → main login; attendance_admin → login → back to attendance_admin; L0 on a leader page → home (no loop) | ✅ PASS | leader_login direct → member_login.html?next=index.html; Leader-Login chooser text false; attendance_admin (no session) → member_login.html?next=attendance_admin.html; after login → attendance_admin.html; L0 member lands member_tool.html, then attendance_admin → member_tool.html |
| 3 | Sliding session: 24 h at login; refresh once at 23 h left; all three keys renewed; throttled; 401 harmless | ✅ PASS | fresh login expiresAt = login + 24 h; click on a fresh session → 0 calls; at 23 h left click → 1 call; new expiresAt jwt 2026-12-10T02:00:00.000Z / leader 2026-12-10T02:00:00.000Z / member 2026-12-10T02:00:00.000Z (want 2026-12-10T02:00:00.000Z); click again 5 min later → total 1; refresh answers 401 → total 2, member session kept true, shell still up true |
| 5 | Ctrl+Shift+R: the URL shows the tool, reload reopens it (no login); Back → home; Back again leaves | ✅ PASS | mlt: URL #mlt, reload reopened true, login shown false, Back → home true; md: URL #md, reload reopened true, login shown false, Back → home true; mmt: URL #mmt, reload reopened true, login shown false, Back → home true; second Back → favicon.svg |
| 6 | Hash safety: an L2 at index.html#md → home, no Dashboard; garbage hash → home; #mlt (allowed) opens | ✅ PASS | L2 via #md (login next) → open false, hash "", tools [Member Tool,Leader Tool]; garbage hash typed → open false, hash ""; #md typed → open false, hash ""; garbage on reload → open false, hash ""; #mlt (allowed) → open true lc_leader_tool.html?embed=1 |
| 10-360 | 360px: no sideways scroll, every tap target ≥ 48 px (picker, search, PIN, Continue as) | ✅ PASS | picker sw 360/360 min 60px; search sw 360/360 min 48px; pin sw 360/360 min 48px; continue sw 360/360 min 48px |
| 7 | Church first + branding: pick a church, search only its names, card re-brands; no branding → default palette; ?church=cgbc | ✅ PASS | neutral header "MULTIPLY" (mark M, eyebrow "", "MEMBER TOOL" shown false); churches [Rosehill Christian Church,Canlubang Grace Baptist Church]; Canlubang header "Canlubang Grace Baptist Church", --brand #0e3a2c; Canlubang "Juan" → [Juan Canlubang Practice 🧪 TEST]; Change church → "MULTIPLY"; Rosehill header "Rosehill Christian Church", --brand #5a2a82, --accent #d4a017; Rosehill "Juan" → [Juan Rosehill Practice 🧪 TEST]; ?church=cgbc header "Canlubang Grace Baptist Church", "Juan" → [Juan Canlubang Practice 🧪 TEST] |
| 8 | Continue as: remembered, church-branded → PIN → in; Not you? → neutral, forgotten; localStorage holds no token or PIN | ✅ PASS | localStorage keys [multiply_login_remember] = {"memberId":"T-GERRY","name":"Gerry Practice","church":{"name":"Rosehill Christian Church","slug":"rosehill","branding":{"primary":"#5a2a82","accent":"#d4a017"}}}; token in localStorage false; PIN in localStorage false; after sign-out: "Continue as Gerry" on "Rosehill Christian Church" (--brand #5a2a82); PIN → index.html; Not you? → remember null, header "MULTIPLY", --brand #0e3a2c; PIN numeric keypad numeric, autofocus true, box 64px |
| 10-390 | 390px: no sideways scroll, every tap target ≥ 48 px (picker, search, PIN, Continue as) | ✅ PASS | picker sw 390/390 min 60px; search sw 390/390 min 48px; pin sw 390/390 min 48px; continue sw 390/390 min 48px |
| 10-1280 | 1280px: no sideways scroll, every tap target ≥ 48 px (picker, search, PIN, Continue as) | ✅ PASS | picker sw 1280/1280 min 60px; search sw 1280/1280 min 48px; pin sw 1280/1280 min 48px; continue sw 1280/1280 min 48px |
| 9 | Level routing: L0 → Member Tool directly; L2 → MMT + MLT; L5 → all three | ✅ PASS | {"L0":{"url":"member_tool.html","tools":[]},"L2":{"url":"index.html","tools":["Member Tool","Leader Tool"]},"L5":{"url":"index.html","tools":["Member Tool","Leader Tool","Dashboard"]}} |
| 11 | First-time PIN set-up (set + confirm) still works | ✅ PASS | set_pin called true; landed member_tool.html |
| V | ?v= bumped in ALL consumers (one value) | ✅ PASS | multiply_shared.js?v=17 |
| E | No page errors on the login, stub and shell pages | ✅ PASS | none |

`node --check` passed on `multiply_shared.js` and every inline script of `index.html`, `member_login.html`, `leader_login.html`, `md_manual.html`, `mlt_manual.html`; `deno check` passed on `auth-login/index.ts`. No CRLF.

Screenshots: neutral church picker, branded name search (Canlubang, no branding → default palette), branded PIN step (Rosehill with sample practice branding), Continue as — each at 360 / 390 / 1280 px; plus the login after expiry, the L5 shell, and both manual sections.
