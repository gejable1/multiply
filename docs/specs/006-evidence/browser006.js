// Spec 006 browser test (Tagalog bulk upload) - the REAL devotional_admin.html (and member_tool.html) in Chromium
// against a fake Supabase holding practice devotionals for TWO practice churches. Nothing leaves this machine.
// Fake RLS: the church comes from the Bearer token in sessionStorage multiply_jwt (tok-rose / tok-canl).
// Clock: Thu 2026-12-03 09:00 Manila.
// Usage (from a folder holding node_modules with @supabase/supabase-js, mammoth and docx):
//   node browser006.js <repo dir> <out dir>
'use strict';
const path = require('path');
const fs = require('fs');
const http = require('http');
const { chromium } = require('playwright');
const docx = require('docx');

const REPO = process.argv[2], OUT = process.argv[3];
const NM = path.join(__dirname, 'node_modules');
const SUPA_UMD = path.join(NM, '@supabase/supabase-js/dist/umd/supabase.js');
const MAMMOTH = path.join(NM, 'mammoth/mammoth.browser.min.js');
const TODAY = '2026-12-03';
const ME = 'TEST-MEMBER-1';
const TOKENS = { 'tok-rose': 'c-rose', 'tok-canl': 'c-canl' };
const TL_COLS = ['title_tl','scripture_text_tl','story_tl','explanation_tl','response_tl','prayer_tl','reflection_questions_tl','weekly_summary_tl','tl_status'];
const EN_COLS = ['entry_date','title','scripture_ref','source_note','scripture_text','story','explanation','response','prayer','weekly_summary','author','church_id'];
const VERSE = { '2026-12-01': 'In the third year of the reign of Jehoiakim king of Judah, Nebuchadnezzar king of Babylon came to Jerusalem and besieged it.',
  '2026-12-02': 'But Daniel resolved in his heart not to defile himself with the king\'s food or wine.',
  '2026-12-03': 'To these four young men God gave knowledge and understanding in every kind of literature and wisdom.',
  '2026-12-04': 'The king talked with them, and among all of them no one was found equal to Daniel.',
  '2026-12-05': 'And Daniel remained there until the first year of King Cyrus.' };

function freshDb({ churches = ['c-rose'], canlDays = ['2026-12-01','2026-12-02','2026-12-03'], pre129 = false } = {}) {
  const db = { members: [{ id: ME, name: 'Test Member (practice)', is_test_member: true, is_external_user: false, pipeline_level: 1,
      discipler_id: null, lc_group: null, church_id: 'c-rose', status: 'active', share_with_lc: false }],
    devotionals: [], devotional_reflections: [], attendance: [], __pre129: pre129, __patches: [], __posts: [] };
  for (const ch of churches) {
    const days = ch === 'c-rose' ? Object.keys(VERSE) : canlDays;
    for (const s of days) {
      const r = { id: 'dv-' + ch + '-' + s, church_id: ch, entry_date: s, title: 'Practice EN title ' + s + ' (' + ch + ')', scripture_ref: 'Daniel 1:' + s.slice(-1),
        source_note: null, scripture_text: VERSE[s], story: 'ENGLISH STORY ' + s, explanation: 'ENGLISH EXPLANATION ' + s, response: 'ENGLISH RESPONSE ' + s,
        prayer: 'ENGLISH PRAYER ' + s, weekly_summary: s === '2026-12-05' ? 'ENGLISH WEEKLY SUMMARY' : null, reflection_questions: ['What is God saying to you today?'], author: 'Practice' };
      if (!pre129) TL_COLS.forEach(c => { r[c] = null; });
      db.devotionals.push(r);
    }
  }
  return db;
}

// ---- tiny PostgREST emulator with church RLS ----
function applyFilters(rows, params) {
  for (const [k, v] of params) {
    if (['select', 'order', 'limit', 'offset', 'on_conflict', 'columns'].includes(k)) continue;
    const m = v.match(/^(eq|neq|lt|lte|gt|gte|in|is)\.(.*)$/); if (!m) continue;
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
  const t = m[1]; db[t] = db[t] || []; const p = u.searchParams; const hdr = req.headers(); const accept = hdr['accept'] || '';
  const auth = (hdr['authorization'] || '').replace(/^Bearer\s+/, '');
  const church = TOKENS[auth] || 'c-rose';            // anon key (no church JWT) = the home church, like before tenancy
  const visible = rows => t === 'devotionals' ? rows.filter(r => r.church_id === church) : rows;   // RLS
  const body = (() => { try { return JSON.parse(req.postData() || 'null'); } catch (e) { return null; } })();
  const sel = p.get('select') || '*';
  if (t === 'devotionals' && db.__pre129) {
    const wantsTl = sel.split(',').some(c => TL_COLS.includes(c.trim()));
    const writesTl = body && (Array.isArray(body) ? body : [body]).some(r => r && Object.keys(r).some(k => TL_COLS.includes(k)));
    if (wantsTl) return { status: 400, body: JSON.stringify({ code: '42703', message: 'column devotionals.tl_status does not exist' }) };
    if (writesTl) return { status: 400, body: JSON.stringify({ code: 'PGRST204', message: "Could not find the 'title_tl' column" }) };
  }
  const proj = r => sel === '*' ? { ...r } : Object.fromEntries(sel.split(',').map(c => c.trim()).map(c => [c, r[c]]));
  const single = accept.includes('vnd.pgrst.object');
  const reply = rows => single ? (rows.length === 1 ? { status: 200, body: JSON.stringify(rows[0]) } : { status: 406, body: JSON.stringify({ code: 'PGRST116', message: 'no rows' }) })
                                : { status: method === 'POST' ? 201 : 200, body: JSON.stringify(rows) };
  if (method === 'GET' || method === 'HEAD') {
    let rows = applyFilters(visible(db[t]), p);
    const ord = p.get('order'); if (ord) { const [c, dir] = ord.split(',')[0].split('.'); rows = rows.slice().sort((a, b) => (a[c] < b[c] ? -1 : a[c] > b[c] ? 1 : 0) * (dir === 'desc' ? -1 : 1)); }
    const lim = p.get('limit'); if (lim) rows = rows.slice(0, +lim);
    return reply(rows.map(proj));
  }
  const arr = Array.isArray(body) ? body : [body];
  if (method === 'POST') {
    if (t === 'devotionals') db.__posts.push(body);
    const out = [];
    for (const r of arr) { const row = { id: t + '-' + (db[t].length + 1), ...(t === 'devotionals' ? { church_id: church } : {}), ...r }; if (t === 'devotionals' && !db.__pre129) TL_COLS.forEach(c => { if (!(c in row)) row[c] = null; }); db[t].push(row); out.push(proj(row)); }
    return reply(out);
  }
  if (method === 'PATCH') {
    if (t === 'devotionals') db.__patches.push({ q: u.search, body });
    const rows = applyFilters(visible(db[t]), p); rows.forEach(r => Object.assign(r, body)); return reply(rows.map(proj));
  }
  if (method === 'DELETE') { const rows = applyFilters(visible(db[t]), p); db[t] = db[t].filter(r => !rows.includes(r)); return reply([]); }
  return { status: 200, body: '[]' };
}

// ---- practice Tagalog source texts ----
const tlDay = (iso, wd, d, title, { verse, noTugon, buod } = {}) => [
  `☀️ ${wd}, Disyembre ${d}, 2026: ${title}`,
  `(English: Practice English title ${d})`,
  '',
  '🌱 Kuwentong Paglalarawan',
  `TL KUWENTO ${iso}: may isang batang nabunot sa kanyang tahanan.`,
  '',
  `📜 Talata: Daniel 1:${d}`,
  verse != null ? verse : VERSE[iso],
  '',
  '✍️ Paliwanag',
  `TL PALIWANAG ${iso}: hindi tayo nakakalimutan ng Diyos.`,
  '',
  ...(noTugon ? [] : ['👣 Tugon', `TL TUGON ${iso}: magtiwala ngayong araw.`, '']),
  '🙏 Panalangin',
  `TL PANALANGIN ${iso}: Panginoon, salamat po.`,
  '',
  ...(buod ? ['📝 Lingguhang Buod', `TL BUOD ${iso}: buod ng linggo.`, ''] : []),
].join('\n');
const WD = { 1: 'Martes', 2: 'Miyerkoles', 3: 'Huwebes', 4: 'Biyernes', 5: 'Sabado', 6: 'Linggo' };
const tlMonth = (days, opts = {}) => 'Unang Linggo: Nabunot\n\n' + days.map(d => {
  const iso = '2026-12-0' + d; const o = (opts[d] || {});
  return tlDay(iso, WD[d], d, o.title || ('Pamagat TL ' + d), o) + (d === 3 ? '\nIkalawang Linggo: Bagong Simula\n' : '');
}).join('\n');

async function makeDocx(text, file) {
  const doc = new docx.Document({ sections: [{ children: text.split('\n').map(l => new docx.Paragraph({ children: [new docx.TextRun(l)] })) }] });
  fs.writeFileSync(file, await docx.Packer.toBuffer(doc));
}

(async () => {
  fs.mkdirSync(OUT, { recursive: true });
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

  async function open(db, file, { width = 390, height = 844, session = 'leader', token = 'tok-rose' } = {}) {
    const ctx = await browser.newContext({ viewport: { width, height }, timezoneId: 'Asia/Manila', deviceScaleFactor: 2, serviceWorkers: 'block' });
    const pg = await ctx.newPage();
    pg.__dialogs = []; pg.__dialogAction = 'accept';
    await pg.clock.install({ time: new Date(TODAY + 'T09:00:00+08:00') }); await pg.clock.resume();
    await pg.route(/^https?:\/\/(?!127\.0\.0\.1)/, async r => {
      const url = r.request().url();
      if (/supabase\.co/.test(url)) { const o = handle(db, r.request()); return r.fulfill({ status: o.status, contentType: 'application/json', body: o.body }); }
      return r.fulfill({ status: 204, body: '' });
    });
    await pg.route('**/cdn.jsdelivr.net/**supabase-js**', r => r.fulfill({ contentType: 'text/javascript', body: fs.readFileSync(SUPA_UMD) }));
    await pg.route('**/cdn.jsdelivr.net/**mammoth**', r => r.fulfill({ contentType: 'text/javascript', body: fs.readFileSync(MAMMOTH) }));
    await pg.route(/fonts\.(googleapis|gstatic)\.com/, r => r.fulfill({ contentType: 'text/css', body: '' }));
    await pg.addInitScript(([me, session, token]) => {
      if (session === 'member') sessionStorage.setItem('multiply_member_session', JSON.stringify({ memberId: me, memberName: 'Test Member (practice)', expiresAt: '2099-01-01T00:00:00Z' }));
      if (session === 'leader') sessionStorage.setItem('multiply_leader_session', JSON.stringify({ leaderId: 'TEST-PASTOR', leaderName: 'Practice Pastor', leaderLevel: 5, expiresAt: '2099-01-01T00:00:00Z' }));
      if (token) sessionStorage.setItem('multiply_jwt', JSON.stringify({ token, expires_at: '2099-01-01T00:00:00Z' }));
      try { localStorage.setItem('multiply_mmt_lang', 'tl'); } catch (e) {}
    }, [ME, session, token]);
    pg.on('pageerror', e => { pageErrors.push(file + ': ' + e.message); console.log('  PAGE ERROR:', file, e.message); });
    pg.on('dialog', d => { pg.__dialogs.push(d.message()); pg.__dialogAction === 'dismiss' ? d.dismiss() : d.accept(); });
    await pg.goto(base + '/' + file);
    return pg;
  }
  async function openAdmin(db, o = {}) {
    const pg = await open(db, 'devotional_admin.html', o);
    await pg.waitForSelector('#appShell', { state: 'visible', timeout: 20000 }); await pg.waitForTimeout(300);
    await pg.evaluate(() => { window.__toasts = []; const o = window.showToast; window.showToast = function (x) { window.__toasts.push(String(x)); return o.apply(this, arguments); }; });
    return pg;
  }
  const poll = async (pg, fn, arg, ms = 10000) => { const t0 = Date.now(); while (Date.now() - t0 < ms) { if (await pg.evaluate(fn, arg)) return true; await pg.waitForTimeout(100); } return false; };
  const goBulkTL = async pg => { await pg.evaluate(() => { setMode('bulk'); setBulkLang('tl'); }); };
  async function pasteTL(pg, text) {
    await goBulkTL(pg);
    await pg.fill('#bulkText', text); await pg.click('#previewSection, .bulk-actions button.primary >> nth=0').catch(() => {});
    await pg.evaluate(() => parseBulk());
    await poll(pg, () => document.querySelectorAll('#previewList .preview-item').length > 0 || /Nothing parsed|Could not/.test(document.getElementById('previewList').textContent));
  }
  const statuses = pg => pg.evaluate(() => Object.fromEntries([...document.querySelectorAll('#previewList .preview-item')].map(e => [e.dataset.date, e.dataset.status])));
  async function saveTL(pg, status = 'draft') {
    await pg.selectOption('#tlBulkStatus', status);
    const n = await pg.evaluate(() => window.__toasts.length);
    await pg.click('#tlBulkSaveBtn');
    await poll(pg, n => window.__toasts.length > n, n);
    return pg.evaluate(() => window.__toasts[window.__toasts.length - 1]);
  }
  const row = (db, d, ch = 'c-rose') => db.devotionals.find(r => r.entry_date === d && r.church_id === ch);
  const enSnap = (db, ch) => JSON.stringify(db.devotionals.filter(r => !ch || r.church_id === ch).map(r => EN_COLS.map(c => r[c])));
  const fullSnap = (db, ch) => JSON.stringify(db.devotionals.filter(r => r.church_id === ch));
  const allTl = r => TL_COLS.map(c => r[c] == null ? '' : String(r[c])).join(' | ');
  const results = []; const rec = (n, title, actual, ok) => { results.push({ n, title, actual, ok }); console.log((ok ? 'PASS ' : 'FAIL ') + n + ' ' + title + ' :: ' + actual); };
  const shot = (pg, name, full = true) => pg.screenshot({ path: path.join(OUT, name + '.png'), fullPage: full });

  // ---------- 1. Draft .docx format, 3 days, via 📄 Upload Source File ----------
  { const db = freshDb(); const enBefore = enSnap(db);
    const text = tlMonth([1, 2, 3], { 3: { verse: 'Sa apat na kabataang ito, binigyan ng Diyos ng kaalaman at pang-unawa.', buod: true } });
    const f = path.join(OUT, 'sample_tl_draft.docx'); await makeDocx(text, f);
    const pg = await openAdmin(db); await goBulkTL(pg);
    await pg.setInputFiles('#fileInput', f);
    await poll(pg, () => document.querySelectorAll('#previewList .preview-item').length === 3);
    const st = await statuses(pg);
    await shot(pg, 'tl_preview_upload_390');
    const toast = await saveTL(pg, 'draft');
    const r1 = row(db, '2026-12-01'), r2 = row(db, '2026-12-02'), r3 = row(db, '2026-12-03');
    const leak = [r1, r2, r3].some(r => /English:|Unang Linggo|Ikalawang Linggo|Bagong Simula/.test(allTl(r)));
    const okFields = [1, 2, 3].every(d => { const r = row(db, '2026-12-0' + d); return r.title_tl === 'Pamagat TL ' + d && r.story_tl.startsWith('TL KUWENTO') && r.explanation_tl.startsWith('TL PALIWANAG')
      && r.response_tl.startsWith('TL TUGON') && r.prayer_tl.startsWith('TL PANALANGIN') && r.tl_status === 'draft'; });
    const patchKeys = [...new Set(db.__patches.flatMap(p => Object.keys(p.body)))].sort().join(',');
    rec('1', 'Draft .docx (3 days, uploaded): English verses not saved; (English:…) + week headers do not leak',
      `preview ${JSON.stringify(st)}; toast "${toast}"; fields ok ${okFields}; scripture_text_tl Dec1=${JSON.stringify(r1.scripture_text_tl)} Dec2=${JSON.stringify(r2.scripture_text_tl)} Dec3="${r3.scripture_text_tl}"; weekly_summary_tl Dec3="${r3.weekly_summary_tl}"; leak ${leak}; English cols unchanged ${enSnap(db) === enBefore}; inserts ${db.__posts.length}; PATCH keys [${patchKeys}]`,
      Object.values(st).every(s => s === 'update') && toast === '3 updated · 0 skipped (no English) · 0 kept' && okFields && r1.scripture_text_tl == null && r2.scripture_text_tl == null
      && r3.scripture_text_tl === 'Sa apat na kabataang ito, binigyan ng Diyos ng kaalaman at pang-unawa.' && r3.weekly_summary_tl === 'TL BUOD 2026-12-03: buod ng linggo.' && !leak && enSnap(db) === enBefore && db.__posts.length === 0
      && patchKeys === 'explanation_tl,prayer_tl,response_tl,scripture_text_tl,story_tl,title_tl,tl_status,updated_at,weekly_summary_tl');
    await pg.context().close(); }

  // ---------- 2. Plain format (Disyembre 3, 2026 + Pamagat:) ----------
  { const db = freshDb(); const pg = await openAdmin(db);
    const text = ['Disyembre 3, 2026', 'Pamagat: Ang Simpleng Anyo', '', 'Kuwento:', 'TL plain kuwento.', '', 'Kasulatan:', 'Daniel 1:17', 'Ibang salin ng talata.', '', 'Paliwanag:', 'TL plain paliwanag.', '', 'Tugon:', 'TL plain tugon.', '', 'Panalangin:', 'TL plain panalangin.', '',
      'Disyembre 4, 2026', 'Pamagat: Pangalawang Araw', '', 'Kuwento:', 'TL plain 2.', '', 'Paliwanag:', 'x', '', 'Tugon:', 'y', '', 'Panalangin:', 'z'].join('\n');
    await pasteTL(pg, text);
    const p = await pg.evaluate(() => parsedPreview.map(e => ({ d: e.entry_date, t: e.title, s: e.story, x: e.scripture_text, e: e.explanation, r: e.response, pr: e.prayer })));
    rec('2', 'Plain format: "Disyembre 3, 2026" + "Pamagat:"', JSON.stringify(p),
      p.length === 2 && p[0].d === '2026-12-03' && p[0].t === 'Ang Simpleng Anyo' && p[0].s === 'TL plain kuwento.' && /Ibang salin/.test(p[0].x) && p[0].e === 'TL plain paliwanag.' && p[0].r === 'TL plain tugon.' && p[0].pr === 'TL plain panalangin.' && p[1].t === 'Pangalawang Araw');
    await pg.context().close(); }

  // ---------- 3. Mixed: Tagalog date lines + English section labels ----------
  { const db = freshDb(); const pg = await openAdmin(db);
    const text = ['☀️ Biyernes, Disyembre 4, 2026: Halo-halong Anyo', '', 'Illustrative Story:', 'Mixed kuwento.', '', 'Passage: Daniel 1:19', VERSE['2026-12-04'], '', 'Expository Explanation:', 'Mixed paliwanag.', '', 'Response:', 'Mixed tugon.', '', 'Prayer:', 'Mixed panalangin.', '',
      '☀️ Sabado, December 5, 2026: English month too', '', 'Story', 'S5.', '', 'Explanation', 'E5.', '', 'Response', 'R5.', '', 'Prayer', 'P5.', '', '📝 Weekly Summary', 'W5.'].join('\n');
    await pasteTL(pg, text);
    const p = await pg.evaluate(() => parsedPreview.map(e => ({ d: e.entry_date, t: e.title, s: e.story, e: e.explanation, r: e.response, pr: e.prayer, w: e.weekly_summary })));
    rec('3', 'Mixed: Tagalog date lines with English labels (and an English month)', JSON.stringify(p),
      p.length === 2 && p[0].t === 'Halo-halong Anyo' && p[0].s === 'Mixed kuwento.' && p[0].e === 'Mixed paliwanag.' && p[0].r === 'Mixed tugon.' && p[0].pr === 'Mixed panalangin.'
      && p[1].d === '2026-12-05' && p[1].s === 'S5.' && p[1].w === 'W5.');
    await pg.context().close(); }

  // ---------- 4 + 5. Draft save of 5 days, then Reviewed ----------
  const db45 = freshDb();
  { const pg = await openAdmin(db45, { width: 1280, height: 900 });
    await pasteTL(pg, tlMonth([1, 2, 3, 4, 5], { 5: { buod: true } }));
    const toast = await saveTL(pg, 'draft');
    const sts = Object.keys(VERSE).map(d => row(db45, d).tl_status);
    await poll(pg, () => document.querySelectorAll('.cal-cell .tl-badge').length >= 5);
    const badges = await pg.evaluate(() => [...document.querySelectorAll('.cal-cell .tl-badge')].map(b => b.textContent));
    await shot(pg, 'calendar_tl_draft_1280', false); await pg.context().close();
    const m = await open(db45, 'member_tool.html', { session: 'member' });
    await m.waitForFunction(() => typeof window.openDevoReader === 'function' && typeof todayDevo !== 'undefined' && todayDevo, null, { timeout: 20000 }); await m.waitForTimeout(1200);
    await m.evaluate(() => { const x = document.getElementById('reflectionModal'); if (x && getComputedStyle(x).display !== 'none') _dismissReflectionReminder(); openDevoReader('today'); });
    await m.waitForSelector('#readerDevoText', { timeout: 10000 }); await m.waitForTimeout(400);
    const pill = await m.$('#readerBody .devo-lang-pill'); const t = await m.evaluate(() => document.getElementById('readerDevoText').innerText);
    await m.context().close();
    rec('4', 'Draft save of 5 days: tl_status=draft, MMT still English, badges TL draft',
      `toast "${toast}"; tl_status ${sts.join(',')}; badges [${badges.join(', ')}]; MMT (app in TL) pill ${!!pill}, English ${t.includes('ENGLISH STORY 2026-12-03')}, Tagalog shown ${t.includes('TL KUWENTO')}`,
      toast === '5 updated · 0 skipped (no English) · 0 kept' && sts.every(s => s === 'draft') && badges.length === 5 && badges.every(b => b === 'TL draft') && !pill && t.includes('ENGLISH STORY 2026-12-03') && !t.includes('TL KUWENTO')); }
  { const pg = await openAdmin(db45, { width: 1280, height: 900 });
    await pasteTL(pg, tlMonth([1, 2, 3, 4, 5], { 5: { buod: true } }));
    const st = await statuses(pg);
    const toast = await saveTL(pg, 'reviewed');
    const sts = Object.keys(VERSE).map(d => row(db45, d).tl_status);
    await poll(pg, () => [...document.querySelectorAll('.cal-cell .tl-badge')].filter(b => b.textContent === 'TL ✓').length >= 5);
    const badges = await pg.evaluate(() => [...document.querySelectorAll('.cal-cell .tl-badge')].map(b => b.textContent));
    await shot(pg, 'calendar_tl_reviewed_1280', false); await pg.context().close();
    const m = await open(db45, 'member_tool.html', { session: 'member' });
    await m.waitForFunction(() => typeof window.openDevoReader === 'function' && typeof todayDevo !== 'undefined' && todayDevo, null, { timeout: 20000 }); await m.waitForTimeout(1200);
    await m.evaluate(() => { const x = document.getElementById('reflectionModal'); if (x && getComputedStyle(x).display !== 'none') _dismissReflectionReminder(); openDevoReader('today'); });
    await m.waitForSelector('#readerDevoText', { timeout: 10000 }); await m.waitForTimeout(400);
    const pill = await m.$('#readerBody .devo-lang-pill'); const t = await m.evaluate(() => document.getElementById('readerDevoText').innerText);
    await shot(m, 'mmt_tl_after_reviewed_390', false); await m.context().close();
    rec('5', 'Reviewed save: MMT shows EN|TL pill (opens TL), badges TL ✓',
      `preview over drafts ${JSON.stringify(Object.values(st))}; toast "${toast}"; tl_status ${sts.join(',')}; badges [${badges.join(', ')}]; MMT pill ${!!pill}, Tagalog shown ${t.includes('TL KUWENTO 2026-12-03')}`,
      Object.values(st).every(s => s === 'update') && toast === '5 updated · 0 skipped (no English) · 0 kept' && sts.every(s => s === 'reviewed') && badges.filter(b => b === 'TL ✓').length === 5 && !!pill && t.includes('TL KUWENTO 2026-12-03')); }

  // ---------- 6. No English row → skipped, never created ----------
  { const db = freshDb(); const n0 = db.devotionals.length; const pg = await openAdmin(db);
    await pasteTL(pg, tlMonth([5, 6]));
    const st = await statuses(pg); const sub = await pg.evaluate(() => document.querySelector('#previewList [data-date="2026-12-06"]').textContent);
    await shot(pg, 'tl_preview_skipped_390');
    const toast = await saveTL(pg, 'draft');
    rec('6', 'No English row: listed as skipped, no row created',
      `preview ${JSON.stringify(st)}; Dec 6 row text "${sub.replace(/\s+/g, ' ')}"; toast "${toast}"; rows ${n0}→${db.devotionals.length}; inserts ${db.__posts.length}; Dec 6 rows ${db.devotionals.filter(r => r.entry_date === '2026-12-06').length}`,
      st['2026-12-06'] === 'skip' && st['2026-12-05'] === 'update' && /no English yet/.test(sub) && toast === '1 updated · 1 skipped (no English) · 0 kept' && db.devotionals.length === n0 && db.__posts.length === 0); }

  // ---------- 7. Already Reviewed → kept; ticked + confirmed → replaced ----------
  { const db = freshDb();
    ['2026-12-01', '2026-12-02'].forEach(d => Object.assign(row(db, d), { title_tl: 'OLD REVIEWED ' + d, story_tl: 'OLD STORY ' + d, tl_status: 'reviewed' }));
    Object.assign(row(db, '2026-12-03'), { title_tl: 'OLD DRAFT', tl_status: 'draft' });
    const pg = await openAdmin(db);
    await pasteTL(pg, tlMonth([1, 2, 3]));
    const st1 = await statuses(pg);
    await shot(pg, 'tl_preview_kept_390');
    const toast1 = await saveTL(pg, 'draft');
    const after1 = [row(db, '2026-12-01').title_tl, row(db, '2026-12-01').tl_status, row(db, '2026-12-03').title_tl];
    await pasteTL(pg, tlMonth([1, 2, 3]));
    await pg.check('#tlReplaceReviewed'); await pg.waitForTimeout(150);
    const st2 = await statuses(pg);
    await shot(pg, 'tl_save_controls_replace_390');
    pg.__dialogAction = 'dismiss'; await pg.click('#tlBulkSaveBtn'); await pg.waitForTimeout(400);
    const cancelled = row(db, '2026-12-01').title_tl;
    pg.__dialogAction = 'accept';
    const toast2 = await saveTL(pg, 'reviewed');
    const r1 = row(db, '2026-12-01');
    rec('7', 'Already Reviewed: kept; with the box ticked + confirmed, replaced',
      `first preview ${JSON.stringify(st1)}, toast "${toast1}", after: Dec1 "${after1[0]}"/${after1[1]}, Dec3 "${after1[2]}"; ticked preview ${JSON.stringify(st2)}; confirm text "${pg.__dialogs[0]}"; after Cancel Dec1 "${cancelled}"; toast "${toast2}"; Dec1 now "${r1.title_tl}"/${r1.tl_status}`,
      st1['2026-12-01'] === 'kept' && st1['2026-12-02'] === 'kept' && st1['2026-12-03'] === 'update' && toast1 === '1 updated · 0 skipped (no English) · 2 kept'
      && after1[0] === 'OLD REVIEWED 2026-12-01' && after1[1] === 'reviewed' && after1[2] === 'Pamagat TL 3' && Object.values(st2).every(s => s === 'update')
      && /REPLACE the Tagalog on 2 days already Reviewed/.test(pg.__dialogs[0] || '') && cancelled === 'OLD REVIEWED 2026-12-01' && pg.__dialogs.length === 2
      && toast2 === '3 updated · 0 skipped (no English) · 0 kept' && r1.title_tl === 'Pamagat TL 1' && r1.tl_status === 'reviewed');
    await pg.context().close(); }

  // ---------- 8. A day missing Tugon keeps its existing response_tl ----------
  { const db = freshDb(); Object.assign(row(db, '2026-12-02'), { response_tl: 'LUMANG TUGON na naka-save', tl_status: 'draft' });
    const pg = await openAdmin(db);
    await pasteTL(pg, tlMonth([2], { 2: { noTugon: true } }));
    const issues = await pg.evaluate(() => document.getElementById('parseIssues').innerText);
    const toast = await saveTL(pg, 'draft');
    const r = row(db, '2026-12-02'); const pb = db.__patches[0].body;
    rec('8', 'Missing Tugon keeps the saved response_tl', `issue listed ${/missing Tugon/.test(issues)}; toast "${toast}"; PATCH has response_tl ${'response_tl' in pb}; response_tl "${r.response_tl}"; story_tl updated ${r.story_tl.startsWith('TL KUWENTO')}`,
      /missing Tugon/.test(issues) && toast === '1 updated · 0 skipped (no English) · 0 kept' && !('response_tl' in pb) && r.response_tl === 'LUMANG TUGON na naka-save' && r.story_tl.startsWith('TL KUWENTO'));
    await pg.context().close(); }

  // ---------- 9. Two churches: a Canlubang upload changes only Canlubang rows ----------
  { const db = freshDb({ churches: ['c-rose', 'c-canl'] });
    const roseBefore = fullSnap(db, 'c-rose'); const canlEnBefore = enSnap(db, 'c-canl');
    const pg = await openAdmin(db, { token: 'tok-canl' });
    await pasteTL(pg, tlMonth([1, 2, 3, 4]));
    const st = await statuses(pg);
    const toast = await saveTL(pg, 'draft');
    const canl = ['2026-12-01', '2026-12-02', '2026-12-03'].map(d => row(db, d, 'c-canl').title_tl);
    const patchIds = db.__patches.map(p => (p.q.match(/id=eq\.([^&]+)/) || [])[1]);
    rec('9', 'Two churches: Canlubang L5 upload changes only Canlubang rows (both queried before/after)',
      `preview ${JSON.stringify(st)} (Dec 4 exists only at Rosehill); toast "${toast}"; Canlubang titles_tl [${canl.join(', ')}]; Canlubang English unchanged ${enSnap(db, 'c-canl') === canlEnBefore}; Rosehill rows byte-identical ${fullSnap(db, 'c-rose') === roseBefore}; PATCH ids [${patchIds.join(', ')}]`,
      st['2026-12-04'] === 'skip' && toast === '3 updated · 1 skipped (no English) · 0 kept' && canl.every((t, i) => t === 'Pamagat TL ' + (i + 1)) && enSnap(db, 'c-canl') === canlEnBefore
      && fullSnap(db, 'c-rose') === roseBefore && patchIds.every(id => /c-canl/.test(decodeURIComponent(id))));
    await pg.context().close(); }

  // ---------- 10. English bulk import unchanged (both buttons), Tagalog kept ----------
  { const db = freshDb(); Object.assign(row(db, '2026-12-01'), { title_tl: 'TL KEEP 1', story_tl: 'TL STORY KEEP', tl_status: 'reviewed' });
    const pg = await openAdmin(db);
    await pg.evaluate(() => { setMode('bulk'); setBulkLang('tl'); setBulkLang('en'); });
    const enText = d => [`December ${d}, 2026`, `Title: New English ${d}`, '', 'Illustrative Story:', `NEW EN STORY ${d}`, '', 'Passage:', `Daniel 2:${d} (BSB)`, `New verse ${d}.`, '', 'Expository Explanation:', `NEW EN EXPL ${d}`, '', 'Response:', `NEW EN RESP ${d}`, '', 'Prayer:', `NEW EN PRAYER ${d}`, ''].join('\n');
    const text = enText(1) + '\n' + enText(7);
    const visible = await pg.evaluate(() => ({ en: getComputedStyle(document.getElementById('enSaveControls')).display !== 'none', tl: getComputedStyle(document.getElementById('tlSaveControls')).display !== 'none' }));
    await pg.fill('#bulkText', text); await pg.evaluate(() => parseBulk()); await pg.waitForTimeout(300);
    const pills = await pg.evaluate(() => [...document.querySelectorAll('#previewList .pi-status')].map(e => e.textContent.trim()));
    await pg.click('#enSaveControls button:has-text("Skip Existing")'); await poll(pg, () => window.__toasts.length > 0);
    const t1 = await pg.evaluate(() => window.__toasts.slice(-1)[0]);
    const dec7 = row(db, '2026-12-07'); const dec1a = row(db, '2026-12-01').title;
    await pg.evaluate(() => { setMode('bulk'); }); await pg.fill('#bulkText', text); await pg.evaluate(() => parseBulk()); await pg.waitForTimeout(300);
    await pg.click('#enSaveControls button:has-text("Replace Existing")'); await poll(pg, () => window.__toasts.length > 1);
    const t2 = await pg.evaluate(() => window.__toasts.slice(-1)[0]); const r1 = row(db, '2026-12-01');
    rec('10', 'English bulk import as before (both buttons); Tagalog kept',
      `EN controls shown ${visible.en}, TL controls hidden ${!visible.tl}; preview pills [${pills.join(', ')}]; Skip Existing toast "${t1}", Dec 7 created ${!!dec7}, Dec 1 English untouched ${dec1a === 'Practice EN title 2026-12-01 (c-rose)'}; Replace Existing confirm "${pg.__dialogs.slice(-1)[0]}", toast "${t2}"; Dec 1 now "${r1.title}", TL kept "${r1.title_tl}"/${r1.tl_status}/"${r1.story_tl}"`,
      visible.en && !visible.tl && t1 === '✓ Saved 1 entry' && !!dec7 && dec7.title === 'New English 7' && dec1a === 'Practice EN title 2026-12-01 (c-rose)'
      && /REPLACE 1 existing entry and add 0 new|REPLACE 2 existing entries and add 0 new/.test(pg.__dialogs.slice(-1)[0] || '') && /✓ Saved 2 entries/.test(t2)
      && r1.title === 'New English 1' && r1.title_tl === 'TL KEEP 1' && r1.tl_status === 'reviewed' && r1.story_tl === 'TL STORY KEEP');
    await pg.context().close(); }

  // ---------- 11. Before migration 129 ----------
  { const db = freshDb({ pre129: true }); const pg = await openAdmin(db);
    await pg.evaluate(() => setMode('bulk'));
    const ui = await pg.evaluate(() => ({ tlBtn: getComputedStyle(document.getElementById('bulkLangTlBtn')).display, note: getComputedStyle(document.getElementById('bulkTlNote')).display !== 'none' ? document.getElementById('bulkTlNote').textContent : null }));
    await pg.evaluate(() => setBulkLang('tl')); const lang = await pg.evaluate(() => _bulkLang);
    await shot(pg, 'pre129_bulk_390', false);
    await pg.fill('#bulkText', ['December 4, 2026', 'Title: Pre 129 English', '', 'Illustrative Story:', 'S', '', 'Expository Explanation:', 'E', '', 'Response:', 'R', '', 'Prayer:', 'P'].join('\n'));
    await pg.evaluate(() => parseBulk()); await pg.waitForTimeout(300);
    const pills = await pg.evaluate(() => [...document.querySelectorAll('#previewList .pi-status')].map(e => e.textContent.trim()));
    await pg.click('#enSaveControls button:has-text("Replace Existing")'); await poll(pg, () => window.__toasts.length > 0);
    const t = await pg.evaluate(() => window.__toasts.slice(-1)[0]);
    rec('11', 'Before 129: Tagalog pill hidden, note shows, English works',
      `TL pill display "${ui.tlBtn}"; note "${ui.note}"; forcing TL → stays "${lang}"; English preview [${pills.join(', ')}]; Replace toast "${t}"; Dec 4 title "${row(db, '2026-12-04').title}"`,
      ui.tlBtn === 'none' && ui.note === 'Run migration 129 to add Tagalog.' && lang === 'en' && pills.length === 1 && t === '✓ Saved 1 entry' && row(db, '2026-12-04').title === 'Pre 129 English');
    await pg.context().close(); }

  // ---------- 12. 360 / 390 px: no sideways scroll, targets ≥ 40 px, screenshots ----------
  for (const w of [360, 390]) {
    const db = freshDb(); Object.assign(row(db, '2026-12-02'), { tl_status: 'reviewed', title_tl: 'OLD' });
    const pg = await openAdmin(db, { width: w });
    await pasteTL(pg, tlMonth([1, 2, 6]));
    const st = await statuses(pg);
    const m = await pg.evaluate(() => {
      const se = document.scrollingElement;
      const vis = el => el.offsetParent !== null || getComputedStyle(el).position === 'fixed';
      const els = [...document.querySelectorAll('#bulkLangPills button, #bulkView .btn, #tlBulkStatus, .tl-check')].filter(vis);
      return { sw: se.scrollWidth, vw: innerWidth, minH: Math.min(...els.map(e => Math.round(e.getBoundingClientRect().height))), n: els.length,
        small: els.filter(e => e.getBoundingClientRect().height < 40).map(e => e.textContent.trim().slice(0, 20)) };
    });
    await shot(pg, `tl_preview_states_${w}`);
    await pg.evaluate(() => document.getElementById('tlSaveControls').scrollIntoView({ block: 'center' })); await pg.waitForTimeout(100);
    await shot(pg, `tl_save_controls_${w}`, false);
    rec('12-' + w, `${w}px: no sideways scroll, pills/buttons ≥ 40px`, `states ${JSON.stringify(st)}; scrollWidth ${m.sw} vs ${m.vw}; ${m.n} controls, smallest ${m.minH}px ${m.small.length ? 'small: ' + m.small.join('|') : ''}`,
      m.sw <= m.vw && m.minH >= 40 && st['2026-12-01'] === 'update' && st['2026-12-02'] === 'kept' && st['2026-12-06'] === 'skip');
    await pg.context().close();
  }

  rec('E', 'No page errors', pageErrors.length ? pageErrors.join(' | ') : 'none', pageErrors.length === 0);
  const md = ['| # | Scenario | Result | Actual |', '|---|---|---|---|', ...results.map(r => `| ${r.n} | ${r.title} | ${r.ok ? '✅ PASS' : '❌ FAIL'} | ${String(r.actual).replace(/\|/g, '\\|')} |`)].join('\n');
  fs.writeFileSync(path.join(OUT, 'results_table.md'), md + '\n');
  console.log(`\n${results.filter(r => r.ok).length}/${results.length} passed`);
  await browser.close(); srv.close();
})().catch(e => { console.error(e); process.exit(1); });
