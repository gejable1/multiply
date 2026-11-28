# Spec 005 — Service reminder banner in MMT (like the preaching reminder)

**File:** `member_tool.html` only. **No SQL. No `multiply_shared.js` change** (no `?v=` bump).

## Why
The Pastor schedules church services (blessings, dedications, weddings, funerals…) in the Dashboard's
⛪ Service Requests page. Once the notification is gone, nothing reminds him on the day; he almost
missed one on Nov 29. MMT already shows a preaching reminder banner on the home screen
(`#preachingReminderBanner`, via `MultiplyShared.preaching.renderReminderBanner`). Give services the
same kind of reminder.

## Who sees it
- **The assigned officiant**: `status = 'scheduled'` and `officiant_id = MEMBER.memberId`.
- **The Pastor (L5)** also sees scheduled services with **no officiant** (`officiant_id IS NULL`), since those default to him.
- No one else sees it. The RLS from 123 already limits SELECT to requester / LC leader / officiant / L5.
  Still filter on the client exactly as above, so an LC leader doesn't get reminders for their members' requests.

## What to build
1. Add `<div id="serviceReminderBanner" style="padding:0 1rem"></div>` **directly under** `#preachingReminderBanner`.
2. Add a renderer `renderServiceReminderMMT()`. Call it right after the preaching banner call (same place in the home render).
   - Query `service_requests`: `status='scheduled'`, `scheduled_date` between **today and today+7**.
     Use **Manila local Y-M-D**, the same way as `_ymdLocal` in the shared preaching code, never `toISOString()`.
   - Order by `scheduled_date`, then `scheduled_time`. Apply the client filter from "Who sees it".
   - Fail-soft: on any error, log with `console.warn` and hide the container. Never show an error toast on the home screen.
3. **One card per service**, styled like the preaching banner (same card look and the bilingual
   `en-text`/`tl-text` spans), urgency by day:
   - **Today** (gold/red accent, like the preaching "today" stage): "⛪ Today: House blessing · 3:00 PM"
     / TL "⛪ Ngayon: Blessing ng bahay · 3:00 PM". **Expanded by default.**
   - **Tomorrow**: "Bukas" / "Tomorrow". **Expanded by default.**
   - **2–7 days**: a one-line chip ("⛪ Sat, Dec 5 · Child dedication · 10:00 AM"), collapsed by default
     and tappable to expand. Remember the toggle per `id|stage` in localStorage (try/catch), as the preaching banner does.
   - Use the type label and icon from `SVC_TYPES` (`_svcMeta(service_type)`). For an unknown type, show `service_type` as is.
4. **The expanded card shows everything needed to do the service:**
   - date and time, and location
   - requester name (resolved from `requester_id` → live member record; `requester_name` only as fallback, Inv #166)
   - contact number as a tap-to-call `tel:` link
   - every filled `details` field, with its label from the `SVC_TYPES` fields (EN/TL)
   - notes, and pastor_note (labelled "Your note")
5. **For L5 only, one extra line** when there are unscheduled requests: count `status='requested'` (head count).
   If > 0, show "📥 3 new service requests waiting to be scheduled" / TL "📥 3 bagong service request ang naghihintay".
   Make it a link that opens `multiply_dashboard.html` (opening straight to the Service Requests page is a bonus,
   only if the Dashboard already supports it; do not add routing to the Dashboard for this spec).
6. When there's nothing to show, the container stays **empty**: no heading, no empty card.

## Must NOT change
- The preaching banner, the service request form, "My requests", and the Dashboard queue.
- Requesters still see only their own requests, in the existing "My requests" list.
- No writes from this banner. It is read-only.

## Test scenarios (test members only, practice data)
1. **L5 Pastor:**
   - A scheduled service today with officiant NULL → a Today card, expanded, all details shown, and the phone link works.
   - Another in 5 days → a collapsed chip; tap expands it; reload remembers the choice.
2. **Officiant (non-L5)** assigned to a service tomorrow → a Tomorrow card. Officiant assigned to one in 9 days → nothing.
3. **LC leader** whose member has a scheduled service, but who is not the officiant → **no** banner.
4. **Requester** (a regular member) → no banner for their own request.
5. Statuses `requested`, `done`, `declined` and `cancelled` never show as cards.
6. **L5 with 2 `requested`:** the "2 new service requests" line shows and opens the Dashboard. With 0: no line.
7. **Language:** switch to Tagalog and every label switches.
8. **Edge cases:** a long notes text, a missing time ("time to be confirmed" / "oras: kukumpirmahin"), an unknown service_type,
   and a 11:30 PM check on the night before (still "Tomorrow", not "Today": Manila date).
9. **Preaching and service on the same day:** both banners show, preaching first.
10. **Phone:** 360/390 px with no sideways scroll, tap targets ≥ 40 px. Also check desktop.
    Include screenshots of a Today card (EN and TL) and a collapsed chip. `node --check` on the extracted scripts.

## Pastor's manual steps
None after merge, besides a hard refresh of the app.
