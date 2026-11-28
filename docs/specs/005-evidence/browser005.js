// Spec 005 browser test (service reminder banner) - the REAL member_tool.html in Chromium against a fake
// Supabase holding ONE test member (is_test_member) and practice devotionals.
// Nothing leaves this machine. Clock: Tue 2026-11-03 09:00 Manila (scenario 6: Sun Nov 8).
// Usage: node browser005.js <repo dir> - <out dir>
'use strict';
const path = require('path');
const fs = require('fs');
const http = require('http');
const { chromium } = require('playwright');

const REPO = process.argv[2], OLD = process.argv[3], OUT = process.argv[4];
const SUPA_UMD = path.join(__dirname, 'node_modules/@supabase/supabase-js/dist/umd/supabase.js');
const ME = 'TEST-MEMBER-1';
const ymd = d => d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0');

function freshDb() {
  const db = { members: [{ id: ME, name: 'Test Member (practice)', is_test_member: true, is_external_user: false, pipeline_level: 1,
      discipler_id: null, lc_group: null, church_id: 'c-test', status: 'active', share_with_lc: false }],
    devotionals: [], devotional_reflections: [], attendance: [] };
  // Practice devotionals Oct 19 - Nov 7 (no Sundays)
  for (let d = new Date('2026-10-19T00:00:00'); d <= new Date('2026-11-07T00:00:00'); d.setDate(d.getDate() + 1)) {
    if (d.getDay() === 0) continue;
    const s = ymd(d);
    db.devotionals.push({ id: 'dv-' + s, church_id: 'c-test', entry_date: s, title: 'Practice devotional ' + s, scripture_ref: 'Psalm 23:1',
      scripture_text: 'The Lord is my shepherd; I shall not want.', story: 'A short practice story.', explanation: 'A short practice explanation.',
      response: 'A short practice response.', prayer: 'A short practice prayer.', reflection_questions: ['What is God saying to you today?'], author: 'Practice' });
  }
  // Existing streak: Oct 26-31 + Nov 2 (Sunday Nov 1 skipped) = 7 days before today
  ['2026-10-26','2026-10-27','2026-10-28','2026-10-29','2026-10-30','2026-10-31','2026-11-02'].forEach((s, i) =>
    db.attendance.push({ id: 'at' + i, member_id: ME, event_type: 'devotional', event_date: s, present: true }));
  return db;
}

// ---- tiny PostgREST emulator ----
function applyFilters(rows, params) {
  for (const [k, v] of params) {
    if (['select', 'order', 'limit', 'offset', 'on_conflict', 'columns'].includes(k)) continue;
    let m = v.match(/^(eq|neq|lt|lte|gt|gte|in|is)\.(.*)$/); if (!m) continue;
    const [, op, val] = m;
    const f = { eq: x => String(x) === val, neq: x => String(x) !== val, lt: x => x < val, lte: x => x <= val, gt: x => x > val, gte: x => x >= val,
      in: x => val.replace(/^\(|\)$/g, '').split(',').map(s => s.replace(/^"|"$/g, '')).includes(String(x)), is: x => (val === 'null' ? x == null : String(x) === val) }[op];
    rows = rows.filter(r => f(r[k]));
  }
  return rows;
}
function handle(db, req) {
  const u = new URL(req.url()); const method = req.method();
  if (u.pathname.startsWith('/rest/v1/rpc/') || u.pathname.startsWith('/functions/') || u.pathname.startsWith('/storage/') || u.pathname.startsWith('/auth/'))
    return { status: 200, body: '[]' };
  const m = u.pathname.match(/\/rest\/v1\/([^/?]+)/); if (!m) return { status: 200, body: '[]' };
  const t = m[1]; db[t] = db[t] || []; const p = u.searchParams; const accept = req.headers()['accept'] || '';
  const single = accept.includes('vnd.pgrst.object');
  const reply = rows => single ? (rows.length === 1 ? { status: 200, body: JSON.stringify(rows[0]) } : { status: 406, body: JSON.stringify({ code: 'PGRST116', message: 'JSON object requested, multiple (or no) rows returned', details: `${rows.length} rows` }) })
                                : { status: method === 'POST' ? 201 : 200, body: JSON.stringify(rows) };
  if (method === 'GET' || method === 'HEAD') {
    let rows = applyFilters(db[t], p);
    const ord = p.get('order'); if (ord) { const [c, dir] = ord.split(',')[0].split('.'); rows = rows.slice().sort((a, b) => (a[c] < b[c] ? -1 : a[c] > b[c] ? 1 : 0) * (dir === 'desc' ? -1 : 1)); }
    const lim = p.get('limit'); if (lim) rows = rows.slice(0, +lim);
    return reply(rows.map(r => ({ ...r })));
  }
  const body = JSON.parse(req.postData() || 'null'); const arr = Array.isArray(body) ? body : [body];
  if (method === 'POST') {
    const conflict = p.get('on_conflict'); const out = [];
    for (const r of arr) {
      let ex = conflict ? db[t].find(x => conflict.split(',').every(c => x[c] === r[c])) : null;
      if (ex) { Object.assign(ex, r); out.push({ ...ex }); }
      else { const row = { id: t + '-' + (db[t].length + 1) + '-' + Math.random().toString(36).slice(2, 7), ...r }; db[t].push(row); out.push({ ...row }); }
    }
    return reply(out);
  }
  if (method === 'PATCH') { const rows = applyFilters(db[t], p); rows.forEach(r => Object.assign(r, body)); return reply(rows.map(r => ({ ...r }))); }
  if (method === 'DELETE') { const rows = applyFilters(db[t], p); db[t] = db[t].filter(r => !rows.includes(r)); return reply([]); }
  return { status: 200, body: '[]' };
}

const words = n => Array.from({ length: n }, (_, i) => ['God', 'is', 'faithful', 'and', 'His', 'mercy', 'is', 'new', 'every', 'morning', 'for', 'me', 'today', 'and', 'always'][i % 15]).join(' ');

// ===== Spec 005: service reminder banner in MMT =====
// Usage: node browser005.js <repo dir> <unused> <out dir>
// The fake DB returns EVERY service row to every viewer (no RLS), so the
// client-side "who sees it" filter is what is being tested.
const TODAY = '2026-11-28';   // Saturday
const PASTOR = 'T-PASTOR', OFF = 'T-OFFICIANT', LCL = 'T-LCLEADER', REQ = 'T-REQUESTER';

function svcDb(opts = {}) {
  const db = freshDb();
  const base = db.members[0];
  db.members = [
    { ...base, id: PASTOR, name: 'Practice Pastor', pipeline_level: 5 },
    { ...base, id: OFF, name: 'Practice Officiant', pipeline_level: 3 },
    { ...base, id: LCL, name: 'Practice LC Leader', pipeline_level: 2 },
    { ...base, id: REQ, name: 'Practice Requester (live name)', pipeline_level: 1, discipler_id: LCL },
  ];
  db.attendance = []; db.wednesday_preaching = []; db.preaching_swap_requests = [];
  const sr = (o) => ({ church_id: 'c-test', requester_id: REQ, requester_name: 'Old Stale Name', discipler_id: LCL, details: {}, preferred_date: o.scheduled_date || TODAY,
    location: null, contact_number: null, notes: null, pastor_note: null, officiant_id: null, scheduled_time: null, created_at: '2026-11-01T00:00:00Z', ...o });
  db.service_requests = opts.edge ? [
    sr({ id: 'e1', service_type: 'house_blessing', status: 'scheduled', scheduled_date: '2026-11-28', scheduled_time: null,
      details: { family_name: 'Practice Family' }, notes: Array.from({ length: 120 }, (_, i) => 'Pakidala ang Bibliya at langis. Long practice note ' + i).join(' ') }),
    sr({ id: 'e2', service_type: 'baptism_party', status: 'scheduled', scheduled_date: '2026-11-28', scheduled_time: '18:30', details: { guest_count: 40 } }),
  ] : [
    sr({ id: 's1', service_type: 'house_blessing', status: 'scheduled', scheduled_date: '2026-11-28', scheduled_time: '15:00', location: 'Blk 3 Lot 4, Practice Homes, Rodriguez',
      contact_number: '0917 555 0101', details: { family_name: 'Practice Dela Cruz Family' }, notes: 'Gate code 1234. Parking inside.', pastor_note: 'Bring anointing oil.' }),
    sr({ id: 's2', service_type: 'child_dedication', status: 'scheduled', scheduled_date: '2026-12-03', scheduled_time: '10:00', location: 'Rosehill sanctuary',
      details: { child_name: 'Practice Baby Juan', child_birthdate: '2026-06-01', mother_name: 'Practice Maria', sponsors: 'Practice Ninong A\nPractice Ninang B' } }),
    sr({ id: 's3', service_type: 'business_blessing', status: 'scheduled', scheduled_date: '2026-11-29', scheduled_time: '09:00', officiant_id: OFF, location: 'Practice Bakery',
      details: { business_name: 'Practice Bakery', business_type: 'Bakery' } }),
    sr({ id: 's4', service_type: 'wedding', status: 'scheduled', scheduled_date: '2026-12-07', scheduled_time: '14:00', officiant_id: OFF }),   // +9 days -> hidden
    sr({ id: 's5', service_type: 'funeral', status: 'scheduled', scheduled_date: '2026-11-30', scheduled_time: '19:00', officiant_id: PASTOR,
      details: { deceased_name: 'Practice Lolo', funeral_part: 'wake' } }),
    sr({ id: 'x1', service_type: 'vehicle_blessing', status: 'requested', scheduled_date: null }),
    sr({ id: 'x2', service_type: 'birthday', status: 'requested', scheduled_date: '2026-11-28' }),
    sr({ id: 'x3', service_type: 'vow_renewal', status: 'done', scheduled_date: '2026-11-28', scheduled_time: '08:00' }),
    sr({ id: 'x4', service_type: 'house_blessing', status: 'declined', scheduled_date: '2026-11-29' }),
    sr({ id: 'x5', service_type: 'house_blessing', status: 'cancelled', scheduled_date: '2026-11-30', officiant_id: OFF }),
    sr({ id: 'x6', service_type: 'house_blessing', status: 'scheduled', scheduled_date: '2026-11-27', scheduled_time: '10:00' }),   // yesterday -> hidden
  ];
  if (opts.noPending) db.service_requests = db.service_requests.filter(r => r.status !== 'requested');
  if (opts.preachToday) db.wednesday_preaching.push({ id: 'wp1', preach_date: '2026-11-29', service_type: 'sunday', preacher_member_id: PASTOR, original_preacher_member_id: PASTOR });
  return db;
}

(async () => {
  const srv = http.createServer((req, res) => {
    const rel = decodeURIComponent(req.url.split('?')[0]);
    const p = path.join(REPO, rel === '/' ? '/index.html' : rel);
    if (!p.startsWith(REPO) || !fs.existsSync(p) || fs.statSync(p).isDirectory()) { res.writeHead(404); return res.end(); }
    res.writeHead(200, { 'Content-Type': p.endsWith('.js') ? 'text/javascript' : p.endsWith('.svg') ? 'image/svg+xml' : p.endsWith('.png') ? 'image/png' : 'text/html', 'Cache-Control': 'no-store' });
    res.end(fs.readFileSync(p));
  }).listen(0);
  const base = 'http://127.0.0.1:' + srv.address().port;
  const browser = await chromium.launch({ executablePath: '/opt/pw-browsers/chromium' });
  const pageErrors = [];

  async function openMMT(db, who, { width = 390, height = 844, clock = TODAY + 'T09:00:00+08:00', lang = 'en', ctx = null } = {}) {
    const context = ctx || await browser.newContext({ viewport: { width, height }, timezoneId: 'Asia/Manila', deviceScaleFactor: 2, serviceWorkers: 'block' });
    const pg = await context.newPage();
    await pg.clock.install({ time: new Date(clock) }); await pg.clock.resume();
    db.__queries = [];
    await pg.route(/^https?:\/\/(?!127\.0\.0\.1)/, async r => {
      const rq = r.request(); const url = rq.url();
      if (/supabase\.co/.test(url)) {
        const u = new URL(url);
        if (/service_requests/.test(u.pathname)) db.__queries.push(rq.method() + ' ' + u.search);
        const prefer = rq.headers()['prefer'] || '';
        if (rq.method() === 'HEAD' || /count=exact/.test(prefer)) {
          const t = (u.pathname.match(/\/rest\/v1\/([^/?]+)/) || [])[1];
          const n = applyFilters(db[t] || [], u.searchParams).length;
          return r.fulfill({ status: 200, contentType: 'application/json', headers: { 'content-range': (n ? '0-' + (n - 1) : '*') + '/' + n, 'access-control-allow-origin': '*', 'access-control-expose-headers': 'content-range' }, body: rq.method() === 'HEAD' ? '' : '[]' });
        }
        const o = handle(db, rq); return r.fulfill({ status: o.status, contentType: 'application/json', body: o.body });
      }
      return r.fulfill({ status: 204, body: '' });
    });
    await pg.route('**/cdn.jsdelivr.net/**supabase-js**', r => r.fulfill({ contentType: 'text/javascript', body: fs.readFileSync(SUPA_UMD) }));
    await pg.route(/fonts\.(googleapis|gstatic)\.com/, r => r.fulfill({ contentType: 'text/css', body: '' }));
    await pg.addInitScript(([me, lang]) => {
      sessionStorage.setItem('multiply_member_session', JSON.stringify({ memberId: me, memberName: 'Practice', expiresAt: '2099-01-01T00:00:00Z' }));
      try { localStorage.setItem('multiply_mmt_lang', lang); } catch (e) {}
    }, [who, lang]);
    pg.on('pageerror', e => { pageErrors.push(who + ': ' + e.message); console.log('  PAGE ERROR:', who, e.message); });
    await pg.goto(base + '/member_tool.html');
    await pg.waitForFunction(() => typeof window.renderServiceReminderMMT === 'function' && typeof memberRow !== 'undefined' && memberRow, null, { timeout: 20000 });
    await pg.waitForTimeout(2500);
    await pg.evaluate(() => { const m = document.getElementById('reflectionModal'); if (m && getComputedStyle(m).display !== 'none') _dismissReflectionReminder(); });
    return pg;
  }
  const banner = pg => pg.evaluate(() => {
    const b = document.getElementById('serviceReminderBanner');
    const cards = [...b.querySelectorAll('.svc-rem-card')].map(c => ({ stage: c.dataset.stage, expanded: c.querySelector('[role=button]').getAttribute('aria-expanded') === 'true', text: c.innerText.replace(/\s+/g, ' ').trim(),
      toggleH: Math.round(c.querySelector('[role=button]').getBoundingClientRect().height) }));
    const btn = [...b.querySelectorAll('button')].map(x => ({ text: x.innerText.trim(), h: Math.round(x.getBoundingClientRect().height) }));
    const tel = [...b.querySelectorAll('a[href^="tel:"]')].map(a => ({ href: a.getAttribute('href'), h: Math.round(a.getBoundingClientRect().height) }));
    return { html: b.innerHTML, display: getComputedStyle(b).display, cards, btn, tel };
  });
  const results = []; const rec = (n, title, actual, ok) => { results.push({ n, title, actual, ok }); console.log((ok ? 'PASS ' : 'FAIL ') + n + ' ' + title + ' :: ' + actual); };
  const shot = (pg, name, full) => pg.screenshot({ path: path.join(OUT, name + '.png'), fullPage: !!full });
  const shotBanner = async (pg, name) => { await pg.evaluate(() => document.getElementById('serviceReminderBanner').scrollIntoView({ block: 'start' })); await pg.evaluate(() => window.scrollBy(0, -70)); await shot(pg, name); };

  // ---------- 1 + 6 + 9-lite: L5 Pastor ----------
  { const db = svcDb(); const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, timezoneId: 'Asia/Manila', deviceScaleFactor: 2, serviceWorkers: 'block' });
    const pg = await openMMT(db, PASTOR, { ctx }); const b = await banner(pg);
    const c1 = b.cards[0]; const ids = b.cards.map(c => c.stage + ':' + (c.text.match(/House blessing|Child dedication|Funeral service|Business blessing|Wedding/) || ['?'])[0]);
    await shotBanner(pg, 'today_card_en_390');
    rec('1a', 'L5: scheduled today, no officiant → Today card, expanded, all details, phone link', `cards ${ids.join(', ')}; today expanded ${c1 && c1.expanded}; has time/where/requester(live)/contact/details/notes/your note: ${c1 && ['Today: House blessing', '3:00 PM', 'Where:', 'Blk 3 Lot 4', 'Requested by: Practice Requester (live name)', 'Family / owner name: Practice Dela Cruz Family', 'Notes: Gate code 1234', 'Your note: Bring anointing oil.'].every(s => c1.text.includes(s))}; stale name used ${c1 && c1.text.includes('Old Stale Name')}; tel ${JSON.stringify(b.tel)}`,
      ids.join() === 'today:House blessing,soon:Funeral service,soon:Child dedication' && c1.expanded && ['Today: House blessing', '3:00 PM', 'Blk 3 Lot 4', 'Requested by: Practice Requester (live name)', 'Family / owner name: Practice Dela Cruz Family', 'Notes: Gate code 1234', 'Your note: Bring anointing oil.'].every(s => c1.text.includes(s))
      && !c1.text.includes('Old Stale Name') && b.tel.length === 1 && b.tel[0].href === 'tel:09175550101' && b.tel[0].h >= 40);
    // 1b: chip in 5 days, tap expands, reload remembers
    const chip0 = b.cards.find(c => c.text.includes('Child dedication'));
    await shotBanner(pg, 'collapsed_chip_390');
    await pg.click('#serviceReminderBanner .svc-rem-card:nth-child(3) [role=button]'); await pg.waitForTimeout(200);
    const b2 = await banner(pg); const chip1 = b2.cards.find(c => c.text.includes('Child dedication'));
    await pg.reload(); await pg.waitForFunction(() => memberRow, null, { timeout: 20000 }); await pg.waitForTimeout(2500);
    await pg.evaluate(() => { const m = document.getElementById('reflectionModal'); if (m && getComputedStyle(m).display !== 'none') _dismissReflectionReminder(); });
    const b3 = await banner(pg); const chip2 = b3.cards.find(c => c.text.includes('Child dedication'));
    rec('1b', 'L5: service in 5 days → collapsed chip; tap expands; reload remembers', `chip "${chip0 && chip0.text}" collapsed ${chip0 && !chip0.expanded}; after tap expanded ${chip1 && chip1.expanded} (shows child, sponsors, birthdate: ${chip1 && ['Child’s complete name: Practice Baby Juan', 'Practice Ninong A', 'Jun 1, 2026'].every(s => chip1.text.includes(s))}); after reload expanded ${chip2 && chip2.expanded}`,
      chip0 && !chip0.expanded && /Thu, Dec 3/.test(chip0.text) && chip0.text.includes('10:00 AM') && chip1.expanded && ['Child’s complete name: Practice Baby Juan', 'Practice Ninong A', 'Jun 1, 2026'].every(s => chip1.text.includes(s)) && chip2.expanded);
    // 6: pending line (2 requested) -> opens Dashboard
    const pend = b.btn.find(x => /new service request/.test(x.text));
    let urlAfter = '';
    pg.on('request', rq => { if (rq.isNavigationRequest() && !urlAfter) urlAfter = rq.url(); });
    await pg.click('#serviceReminderBanner button'); await pg.waitForTimeout(1500);
    await ctx.close();
    const db0 = svcDb({ noPending: true }); const p0 = await openMMT(db0, PASTOR); const b0 = await banner(p0); await p0.context().close();
    rec('6', 'L5 with 2 requested: line shows and opens the Dashboard; with 0: no line', `line "${pend && pend.text}" (${pend && pend.h}px); click → ${urlAfter.replace(base, '')}; with 0 requested: buttons ${b0.btn.length}`,
      pend && pend.text.startsWith('📥 2 new service requests waiting to be scheduled') && pend.h >= 40 && /multiply_dashboard\.html/.test(urlAfter) && b0.btn.length === 0); }

  // ---------- 2: officiant ----------
  { const db = svcDb(); const pg = await openMMT(db, OFF); const b = await banner(pg); await pg.context().close();
    rec('2', 'Officiant (non-L5): tomorrow → Tomorrow card; 9 days out and cancelled → nothing', `cards ${b.cards.map(c => c.stage + ' expanded=' + c.expanded + ' "' + c.text.slice(0, 48) + '"').join(' | ')}; wedding (+9d) shown ${b.html.includes('Wedding')}; pending line ${b.btn.length}`,
      b.cards.length === 1 && b.cards[0].stage === 'tomorrow' && b.cards[0].expanded && b.cards[0].text.includes('⛪ Tomorrow: Business blessing · 9:00 AM') && !b.html.includes('Wedding') && b.btn.length === 0); }

  // ---------- 3 + 4: LC leader and requester ----------
  for (const [n, who, label] of [['3', LCL, 'LC leader (not officiant) of the requester'], ['4', REQ, 'Requester (regular member)']]) {
    const db = svcDb(); const pg = await openMMT(db, who); const b = await banner(pg); await pg.context().close();
    rec(n, label + ' → no banner', `cards ${b.cards.length}, container html "${b.html}", display ${b.display}; queried ${db.__queries.length}x`, b.cards.length === 0 && b.html === '' && b.display === 'none');
  }

  // ---------- 5: statuses ----------
  { const db = svcDb(); const pg = await openMMT(db, PASTOR); const b = await banner(pg); await pg.context().close();
    const q = db.__queries.find(x => x.startsWith('GET') && /status=eq.scheduled/.test(x)) || '';
    rec('5', 'requested / done / declined / cancelled (and yesterday) never show', `L5 cards: ${b.cards.map(c => c.text.slice(0, 40)).join(' | ')}; vehicle/birthday/vow/yesterday present: ${['Vehicle', 'Birthday', 'Renewal', '8:00 AM'].filter(s => b.html.includes(s)).join(',') || 'none'}; query ${decodeURIComponent(q)}`,
      b.cards.length === 3 && !['Vehicle', 'Birthday', 'Renewal'].some(s => b.html.includes(s)) && /status=eq.scheduled/.test(q) && /scheduled_date=gte.2026-11-28/.test(q) && /scheduled_date=lte.2026-12-05/.test(q)); }

  // ---------- 7: Tagalog ----------
  { const db = svcDb(); const pg = await openMMT(db, PASTOR, { lang: 'tl' }); await pg.waitForTimeout(300);
    await pg.click('#serviceReminderBanner .svc-rem-card:nth-child(2) [role=button]'); await pg.waitForTimeout(200);   // open the funeral too (select field)
    const b = await banner(pg); await shotBanner(pg, 'today_card_tl_390');
    const all = b.cards.map(c => c.text).join(' || ') + ' || ' + b.btn.map(x => x.text).join();
    const tlWords = ['Ngayon: Blessing ng bahay', 'Kailan:', 'Saan:', 'Humiling:', 'Pangalan ng pamilya / may-ari:', 'Tala:', 'Iyong tala:', 'Serbisyo sa lamay / libing', 'Buong pangalan ng yumao:', 'Lamay / necrological service', 'bagong service request ang naghihintay'];
    const enWords = ['Today:', 'When:', 'Where:', 'Requested by:', 'Family / owner name', 'Notes:', 'Your note:', 'Funeral service', 'waiting to be scheduled'];
    await pg.context().close();
    rec('7', 'Tagalog: every label switches', `TL present: ${tlWords.filter(w => all.includes(w)).length}/${tlWords.length} (missing: ${tlWords.filter(w => !all.includes(w)).join('; ') || 'none'}); English labels visible: ${enWords.filter(w => all.includes(w)).join('; ') || 'none'}`,
      tlWords.every(w => all.includes(w)) && !enWords.some(w => all.includes(w))); }

  // ---------- 8: edge cases + 11:30 PM the night before ----------
  { const db = svcDb({ edge: true }); const pg = await openMMT(db, PASTOR, { width: 360, height: 740 }); const b = await banner(pg);
    const ns = await pg.evaluate(() => ({ page: document.scrollingElement.scrollWidth <= innerWidth, sw: document.scrollingElement.scrollWidth }));
    await shotBanner(pg, 'edge_long_notes_360'); await pg.context().close();
    const db2 = svcDb(); const night = await openMMT(db2, PASTOR, { clock: '2026-11-27T23:30:00+08:00' }); const bn = await banner(night); await night.context().close();
    const blessing = bn.cards.find(c => c.text.includes('House blessing') && c.text.includes('3:00 PM'));
    const e1 = b.cards.find(c => c.text.includes('House blessing')), e2 = b.cards.find(c => c.text.includes('baptism_party'));
    rec('8', 'Edge: long notes, missing time, unknown type; 11:30 PM night before is "Tomorrow"', `missing time → "${e1 && (e1.text.match(/time to be confirmed/) || ['?'])[0]}"; unknown type shown as "${e2 && e2.text.slice(0, 40)}" with detail "${e2 && (e2.text.match(/guest count: 40/) || ['?'])[0]}"; long notes ${e1 && e1.text.length} chars, page side-scroll none ${ns.page}; Nov 27 23:30 → Nov 28 service stage "${blessing && blessing.stage}" ("${blessing && blessing.text.slice(0, 30)}")`,
      e1 && /time to be confirmed/.test(e1.text) && e2 && e2.text.includes('6:30 PM') && /guest count: 40/.test(e2.text) && ns.page && blessing && blessing.stage === 'tomorrow' && blessing.text.includes('⛪ Tomorrow: House blessing')); }

  // ---------- 9: preaching + service ----------
  { const db = svcDb({ preachToday: true }); const pg = await openMMT(db, PASTOR); await pg.waitForTimeout(500);
    const order = await pg.evaluate(() => { const p = document.getElementById('preachingReminderBanner'), s = document.getElementById('serviceReminderBanner');
      return { pre: p.innerText.trim().slice(0, 50), svc: s.innerText.trim().slice(0, 30), preFirst: !!(p.compareDocumentPosition(s) & Node.DOCUMENT_POSITION_FOLLOWING), adjacent: p.nextElementSibling === s } });
    await shot(pg, 'preaching_and_service_390'); await pg.context().close();
    rec('9', 'Preaching and service the same week: both show, preaching first', `preaching "${order.pre}"; service "${order.svc}"; preaching first ${order.preFirst}; directly under it ${order.adjacent}`, !!order.pre && !!order.svc && order.preFirst && order.adjacent); }

  // ---------- 10: phone + desktop ----------
  { const out = [];
    for (const [w, h, n] of [[360, 740, '360'], [390, 844, '390'], [1280, 900, 'desktop']]) {
      const db = svcDb(); const pg = await openMMT(db, PASTOR, { width: w, height: h });
      const b = await banner(pg); const ns = await pg.evaluate(() => document.scrollingElement.scrollWidth <= innerWidth);
      const minTap = Math.min(...b.cards.map(c => c.toggleH), ...b.tel.map(t => t.h), ...b.btn.map(x => x.h));
      if (n !== '390') await shotBanner(pg, 'today_card_en_' + n);
      out.push({ ok: ns && minTap >= 40, s: `${n}: no side-scroll ${ns}, smallest tap target ${minTap}px` }); await pg.context().close();
    }
    rec('10', 'Phone 360/390 and desktop: no sideways scroll, tap targets ≥ 40 px', out.map(o => o.s).join('; '), out.every(o => o.ok)); }

  rec('11', 'No uncaught page errors', pageErrors.length ? pageErrors.join(' | ') : 'none', pageErrors.length === 0);
  fs.writeFileSync(path.join(OUT, 'results.json'), JSON.stringify(results, null, 1));
  const fails = results.filter(r => !r.ok).length;
  console.log(fails ? `${fails} FAILED` : 'ALL PASS');
  await browser.close(); srv.close(); process.exit(fails ? 1 : 0);
})().catch(e => { console.error(e); process.exit(2); });
