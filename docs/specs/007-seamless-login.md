# Spec 007 — One seamless login (no more bounce, no lost place on refresh, branded per church)

**Files:**
- `index.html` (shell)
- `member_login.html` (the ONE login)
- `leader_login.html` (becomes a redirect stub)
- `multiply_shared.js` → **bump `?v=` across ALL consumers** (Inv #138)
- `supabase/functions/auth-login/index.ts` (Edge Function, **Pastor deploys**)
- `md_manual.html`, `mlt_manual.html` (manual rule)

**No SQL.**

## Why (what the Pastor sees)
1. **The bounce.**
   - He logs in → the home menu → taps Dashboard or Leader Tool → the **old Leader Login** appears inside the tool,
     with the Desktop/Mobile chooser.
   - Cause: every session is a fixed **8 hours** (`SESSION_HOURS = 8` in auth-login), with no renewal.
   - The shell checks the session only once, at boot. After 8 h, the home menu still shows. The tool's own gate then fails
     inside the iframe and redirects **the iframe** to `leader_login.html`, the old per-tool login.
   - About 15 pages redirect there: MD, MLT, attendance_admin, reports, admins…
2. **Ctrl+Shift+R loses his place.**
   - Opening a tool never changes the address bar: the overlay is an iframe on `index.html`.
   - A hard refresh therefore reloads the home menu, or the login if the 8 h are up, never the tool he was in.
3. **Multi-tenant.** MULTIPLY serves several churches (Rosehill, Canlubang Grace Baptist…). The login can't carry one
   church's brand. It must show the right church **after it knows who is signing in**.

## What to build

### A. One login only (retire the old Leader Login)
1. **`leader_login.html` becomes a tiny redirect stub.** No UI, no chooser. On load:
   - **Inside the shell** (`window.top !== window` and `top` is same-origin): send the **top** window to
     `member_login.html?next=index.html%23<tool>`. `<tool>` is the shell's open tool (see C). Read it from
     `top.location.hash`; fall back to `index.html`.
   - **Opened directly** (a bookmark, a report page's gate): `location.replace('member_login.html?next=' + <the page that sent us>)`.
     Use `document.referrer` only if it is same-origin and passes the same rule as `_safeNextUrl`. Otherwise use `index.html`.
   - Keep the file so every existing `gateOrRedirect('leader_login.html')` and `location.replace('leader_login.html')`
     call site works **unchanged**.
   - **Do not modify** `getValidSession`, `gateOrRedirect`, `getValidMemberSession` or `gateMemberOrRedirect`.
2. **`member_login.html` framed:** if it is ever loaded inside an iframe, break out the same way (top → the login, with `next` back
   to the shell + tool). Never show a login inside the overlay.
3. **`_safeNextUrl`** already allows `index.html#md`. Keep that, and add a harness case.
4. After login, `next` returns to the shell, and the shell reopens the tool from the hash (C).

### B. Stay signed in while in use (sliding session, 24-hour window; Pastor chose this, Dec 9 2026)
0. **Session length becomes 24 hours:** `SESSION_HOURS = 24` in auth-login (login and refresh both mint 24-hour JWTs; `app_sessions.expires_at` follows).
1. **auth-login, new action `refresh`.**
   - Body `{action:'refresh'}`, with the current church JWT as `Authorization: Bearer`.
   - Verify the signature and that it is unexpired.
   - Re-read the member: must exist and keep the same `church_id`.
   - If `status`/lifecycle is not active, still allow it (lifecycle doesn't block login today).
   - Mint a **new** JWT with fresh claims (level may have changed), via the same `mintSession`, and return the same shape as login.
   - Expired or invalid → 401 `{error:'expired'}`.
   - Stamp `app_sessions.expires_at` for the member's open session, best-effort and non-fatal.
2. **`MultiplyShared.keepSessionAlive()`** (new; names unique):
   - **When it runs:** on `visibilitychange` → visible, on `focus`, and on any `pointerdown`/`keydown`. Throttle to at most one call per 10 min.
   - **When it refreshes:** only if the session is valid and was issued more than 30 min ago (`expiresAt − now < 23.5 h`).
   - **On success:** update `multiply_jwt` and **both** session keys' `expiresAt` (and level/role if changed). Keep the same field shapes.
   - **On 401:** do nothing (the next gate sends them to login). On a network error: do nothing, and retry on the next activity.
   - **Where it is called:** once from the shell AND from each tool's boot (MMT/MLT/MD and the admin pages that load shared.js).
     Embedded tools share sessionStorage with the shell (same tab, same origin), so a refresh anywhere renews everywhere.
3. **Net effect:** while he keeps using the app, he stays signed in. After **24 hours of not using it**, the next action asks
   him to log in, then returns him to where he was.
4. **Shell guard:**
   - Before `openOverlay(key)`, if `getValidSession()`/`getValidMemberSession()` is no longer valid → go to
     `member_login.html?next=index.html%23<key>` instead of opening a tool that will fail.
   - On `visibilitychange` → visible with no valid session → the same, with the current hash.

### C. Each tool gets its own address (fixes Ctrl+Shift+R)
1. **When a tool opens,** the shell sets the hash: `#mmt`, `#mlt` or `#md`.
   - Use `history.pushState({shellOverlay:true}, '', '#md')` in place of today's pushState without a URL.
   - Closing (Home, or Back) returns to `index.html` with no hash, and the existing popstate logic keeps working.
2. **On boot,** if `location.hash` names a tool the user's level may open (same `minLevel` gate), open it immediately.
   - Don't push a second history entry: use `replaceState` for this boot-open, so Back still closes to the home menu.
   - A hash for a tool the level can't open → ignore it and show home.
3. **Result:**
   - Ctrl+Shift+R (or the browser reload) while in the Dashboard reloads the shell, which reopens **the Dashboard**.
   - With a valid session there's no login.
   - The PWA keeps working, and the SW keeps network-first for HTML (don't touch `multiply-sw.js` beyond what is needed;
     the hash is not part of the cache key).
4. **Level < 2 users** are unchanged: they go straight to `member_tool.html`, which has its own address already.

### D. The login screen: fresh look, branded per church after identification (Pastor's multi-tenant rule)
1. **Neutral start.** Before anyone is identified, show **MULTIPLY** (no church name, no "MEMBER TOOL" label): the M mark,
   "Welcome, kapatid", and "Type your name to begin."
   - Keep the green/gold palette and fonts as default.
   - Phone-first, with big inputs (≥ 48 px).
2. **Search results show the church:**
   - auth-login `search` also returns each member's church `{name, slug, branding}`. Join `churches` via `church_id`;
     safe fields only.
   - The dropdown shows the church name under each person (small, muted), so two churches' "Juan" are told apart.
3. **After a person is picked:**
   - The card re-brands to **their church**: the church name as the header line, and `churches.branding` if set
     (`logo_url`, `primary`, `accent`; all optional).
   - Fall back to the default MULTIPLY green/gold and the plain church name. Never another church's brand.
4. **PIN step:**
   - A large, tap-friendly PIN entry: `inputmode="numeric"`, big digit boxes or a keypad, autofocus, works with the phone's number pad.
   - Same PIN rules and Edge Function calls as today; only the look changes.
5. **"Continue as …" on this phone:**
   - After a successful login, remember on this device (localStorage, try/catch) **only**
     `{memberId, name, church name/slug/branding}`. **Never** the PIN, the token or anything else.
   - Next time, the login opens already branded for that church, with a big **"Continue as Gerry"** button that goes straight
     to the PIN step, plus **"Not you? Use another name"**, which forgets it.
6. **Per-church login link (optional, for pastors to share):**
   - `member_login.html?church=<slug>` brands the screen for that church from the start.
   - It limits the name search to that church: auth-login `search` gets optional `church_slug` and filters by its `church_id`.
   - Without the parameter, the search stays as today (all churches), now labelled.
7. **Remove "MEMBER TOOL"** and the old leader-only wording everywhere on the login.

### E. Manuals
- **`md_manual.html` (Chapter "one front door") and `mlt_manual.html`:**
  - one login for everyone;
  - stays signed in while you use it (asks again after 24 hours unused);
  - "Continue as …" and "Not you?";
  - refreshing keeps you in the same tool.
- **`md_manual.html`:** a short pastor section, "Your church's login link", explaining `?church=<slug>` and that the login
  shows their church's name and branding.

## Must NOT change
- The four gate functions. RLS. JWT claims shape (only the expiry renews). PIN hashing and the set/change-PIN flows.
- Level routing (L<2 → MMT direct; MD ≥ 3; MLT ≥ 2). The shell's same-origin postMessage handshake.
- Telemetry stamps on login. `multiply-sw.js` caching strategy.

## Test scenarios (test members/test church only, practice data)
1. **The bounce is gone:**
   - Log in as an L5 test member, then set both sessions' `expiresAt` to the past (devtools) while on the home menu.
   - Tap Dashboard → the **main login** opens full-screen (not inside the overlay, and not the Desktop/Mobile chooser).
   - Log in → it lands in the **Dashboard** (`index.html#md`).
2. **Old links:** open `leader_login.html` directly → the main login. Open `attendance_admin.html` with no session →
   the main login → back to `attendance_admin.html` after login.
3. **Sliding session:**
   - A fresh login has `expiresAt` = login time + 24 h.
   - Stub the clock/expiry so `expiresAt − now = 23 h`, then click → `refresh` is called once and the new `expiresAt` is now + 24 h.
   - After it: `multiply_jwt`, the leader session and the member session all have the new `expiresAt`.
   - A second click within 10 min → no call. An expired JWT → 401 → nothing breaks, and the next gate sends you to login.
4. **refresh security:** a tampered JWT → 401. A JWT for a deleted member → 401. The church_id claim can't be changed by the client.
5. **Ctrl+Shift+R:** open Leader Tool → the URL shows `#mlt` → reload → the Leader Tool reopens, with no login.
   - Back → home menu. Back again → leaves the site (normal).
   - The same check for `#md` and `#mmt`.
6. **Hash safety:** an L2 user opens `index.html#md` → home, with no Dashboard. A garbage hash → home.
7. **Branding:**
   - A Rosehill test member and a Canlubang test member: the search shows the church under each name.
   - Picking one re-brands to that church. With no `branding` set → the default palette plus the church name.
   - `?church=cgbc` → only Canlubang names, branded from the start.
8. **Continue as:** log in, log out → "Continue as <name>" (church-branded) → PIN → in. "Not you?" → the neutral screen, and localStorage cleared.
   Confirm with devtools that localStorage holds no token or PIN.
9. **Level routing:** an L0 member → MMT directly; an L2 → shell with MMT+MLT; an L5 → all three.
10. **Phone (360/390 px) and desktop:** no sideways scroll, tap targets ≥ 48 px. Screenshots: neutral login, search with church labels,
    branded PIN step, Continue-as. **`?v=` bumped in ALL consumers** (grep shows one value). `node --check` on everything touched.

## Pastor's manual steps (after merge)
1. **Deploy the Edge Function** `auth-login`: Supabase dashboard → Edge Functions → auth-login → paste the merged
   `supabase/functions/auth-login/index.ts` → Deploy. Keep **Verify JWT OFF**, as today.
   CC's PR must include these steps click by click.
2. Hard-refresh / relaunch the app once.
3. Optional: set each church's `branding` (logo URL, colors). This can be a later small SQL; it isn't needed for launch.
