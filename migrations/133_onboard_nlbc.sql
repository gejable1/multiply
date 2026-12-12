-- migrations/133_onboard_nlbc.sql
-- Onboard a new tenant church: New Life Baptist Church (slug 'nlbc')
-- + its L5 pastor Michael Lu (member_pin_hash NULL -> sets his own PIN at first login)
-- + preload the December 2026 devotional guide (Daniel, 27 days) as the church's OWN copy,
--   copied from Rosehill's December rows: English + the reviewed Tagalog
--   (author 'Rosehill Christian Church'; never overwrites a day the church already has).
-- Mirrors 127 (Canlubang). church_id supplied explicitly so trg_set_church_id won't clobber.
-- No new tables (no GRANTs needed). FLAT (#209), idempotent, ledger (#212), self-verify.
-- Needs 129 (Tagalog columns).

-- (1) church
insert into churches (name, slug, timezone) values
  ('New Life Baptist Church', 'nlbc', 'Asia/Manila')
on conflict (slug) do nothing;

-- (2) L5 pastor - fresh row, NULL pin (first-login set_pin), inserted only if absent
insert into members (name, pipeline_level, church_id, is_external_user, is_test_member, is_platform_admin, share_with_lc)
select 'Michael Lu', 5, c.id, false, false, false, true
from churches c
where c.slug = 'nlbc'
  and not exists (
    select 1 from members m where m.name = 'Michael Lu' and m.church_id = c.id
  );

-- (3) December 2026 devotional guide - copy of Rosehill's December (English + Tagalog)
insert into public.devotionals
  (church_id, entry_date, title, scripture_ref, source_note, scripture_text,
   story, explanation, response, prayer, reflection_questions, weekly_summary, author,
   title_tl, scripture_text_tl, story_tl, explanation_tl, response_tl, prayer_tl,
   reflection_questions_tl, weekly_summary_tl, tl_status)
select n.id, r.entry_date, r.title, r.scripture_ref, r.source_note, r.scripture_text,
       r.story, r.explanation, r.response, r.prayer, r.reflection_questions, r.weekly_summary,
       'Rosehill Christian Church',
       r.title_tl, r.scripture_text_tl, r.story_tl, r.explanation_tl, r.response_tl, r.prayer_tl,
       r.reflection_questions_tl, r.weekly_summary_tl, r.tl_status
from devotionals r
join churches rc on rc.id = r.church_id and rc.slug = 'rosehill'
cross join churches n
where n.slug = 'nlbc'
  and r.entry_date between date '2026-12-01' and date '2026-12-31'
on conflict (church_id, entry_date) do nothing;

-- ledger (#212)
insert into public.schema_migrations (version, filename, note) values
  ('133','133_onboard_nlbc.sql','onboard New Life Baptist Church (slug nlbc) + L5 pastor Michael Lu (NULL pin) + Dec 2026 Daniel guide copied from Rosehill (EN + TL)')
on conflict (version) do update set filename=excluded.filename, note=excluded.note, applied_at=now();

-- SELF-VERIFY - every row should read PASS
select 'church present' as checkpoint,
       case when (select count(*) from churches where slug='nlbc' and status='active') = 1 then 'PASS' else 'FAIL' end as status
union all
select 'pastor L5 (exactly one)',
       case when (select count(*) from members m join churches c on c.id=m.church_id
                   where c.slug='nlbc' and m.pipeline_level=5 and m.name='Michael Lu') = 1
            then 'PASS' else 'FAIL' end
union all
select 'December guide loaded (same day count as Rosehill)',
       case when (select count(*) from devotionals d join churches c on c.id=d.church_id
                   where c.slug='nlbc' and d.entry_date between date '2026-12-01' and date '2026-12-31')
               = (select count(*) from devotionals d join churches c on c.id=d.church_id
                   where c.slug='rosehill' and d.entry_date between date '2026-12-01' and date '2026-12-31')
             and (select count(*) from devotionals d join churches c on c.id=d.church_id
                   where c.slug='nlbc' and d.entry_date between date '2026-12-01' and date '2026-12-31') > 0
            then 'PASS' else 'FAIL' end
union all
select 'Rosehill guide untouched',
       case when (select count(*) from devotionals d join churches c on c.id=d.church_id
                   where c.slug='rosehill' and d.entry_date between date '2026-12-01' and date '2026-12-31') > 0
            then 'PASS' else 'CHECK' end
union all
select 'ledger 133',
       case when exists (select 1 from public.schema_migrations where version='133') then 'PASS' else 'FAIL' end;
