// Spec 007 browser test (one seamless login) - the REAL index.html shell, member_login.html,
// leader_login.html stub and tools in Chromium, against a fake auth-login Edge Function and a
// fake PostgREST. Practice data only: two practice churches, test members. Nothing leaves this machine.
// Usage (from a folder with node_modules/@supabase/supabase-js): node browser007.js <repo dir> <out dir>
'use strict';
const path = require('path'); const fs = require('fs'); const http = require('http');
const { chromium } = require('playwright');
const REPO = process.argv[2], OUT = process.argv[3];
const SUPA_UMD = path.join(__dirname, 'node_modules/@supabase/supabase-js/dist/umd/supabase.js');
const T0 = Date.parse('2026-12-09T09:00:00+08:00');
const H = 3600 * 1000;

const CHURCHES = [
  { id: 'c-rose', name: 'Rosehill Christian Church', slug: 'rosehill', branding: { primary: '#5a2a82', accent: '#d4a017' } },
  { id: 'c-cgbc', name: 'Canlubang Grace Baptist Church', slug: 'cgbc', branding: {} },
  // A long list (follow-up: dropdown + quick search): 28 more practice churches.
  ...['Agape', 'Bethel', 'Cornerstone', 'Damascus Road', 'Emmanuel', 'Faith', 'Gethsemane', 'Hope', 'Immanuel', 'Jubilee', 'Kingdom Life', 'Living Water',
    'Maranatha', 'New Life', 'Olive Grove', 'Peniel', 'Redeemer', 'Shalom', 'Trinity', 'Upper Room', 'Victory', 'Word of Grace', 'Zion', 'Calvary',
    'Ebenezer', 'Grace Point', 'Harvest', 'Lighthouse'].map((n, i) => ({ id: 'c-x' + i, name: n + ' Practice Church', slug: 'x' + i, branding: {} })),
];
const MEMBERS = [
  { id: 'T-GERRY', name: 'Gerry Practice', church_id: 'c-rose', pipeline_level: 5, has_pin: true },
  { id: 'T-LINA', name: 'Lina Practice Leader', church_id: 'c-rose', pipeline_level: 2, has_pin: true },
  { id: 'T-NINA', name: 'Nina Practice Member', church_id: 'c-rose', pipeline_level: 0, has_pin: true },
  { id: 'T-JUAN-R', name: 'Juan Rosehill Practice', church_id: 'c-rose', pipeline_level: 1, has_pin: true },
  { id: 'T-JUAN-C', name: 'Juan Canlubang Practice', church_id: 'c-cgbc', pipeline_level: 2, has_pin: true },
  { id: 'T-NEW', name: 'Newbie Practice', church_id: 'c-cgbc', pipeline_level: 0, has_pin: false },
];
const safeCh = c => c && ({ name: c.name, slug: c.slug, branding: c.branding });

function fakeEF(state, req) {
  const body = JSON.parse(req.postData() || '{}'); const a = body.action || 'login';
  const auth = (req.headers()['authorization'] || '').replace(/^Bearer /, '');
  state.calls.push(a);
  const mint = (m, now) => { const exp = now + 24 * H; const token = 'fake.' + Buffer.from(JSON.stringify({ sub: m.id, church_id: m.church_id, exp, n: state.calls.length })).toString('base64url') + '.sig';
    return { token, expires_at: new Date(exp).toISOString(), profile: { id: m.id, name: m.name, pipeline_level: m.pipeline_level, church_id: m.church_id, facilitator_role: null, is_test_member: true, is_external_user: false } }; };
  if (a === 'churches') return [200, { churches: CHURCHES.map(safeCh) }];
  if (a === 'search') {
    const ch = CHURCHES.find(c => c.slug === body.church_slug);
    if (!body.church_slug) return [200, { results: [], church: null, error: 'church_required' }];
    if (!ch) return [200, { results: [], church: null }];
    const q = String(body.q || '').toLowerCase(); if (q.length < 2) return [200, { results: [], church: safeCh(ch) }];
    return [200, { church: safeCh(ch), results: MEMBERS.filter(m => m.church_id === ch.id && m.name.toLowerCase().includes(q)).map(m => ({ id: m.id, name: m.name, pipeline_level: m.pipeline_level, facilitator_role: null, lc_group: null, discipler_name: null, is_test_member: true, is_external_user: false, has_pin: m.has_pin, church: safeCh(ch) })) }];
  }
  const m = MEMBERS.find(x => x.id === body.member_id);
  if (a === 'set_pin') { if (!m || m.has_pin) return [409, { error: 'pin_already_set' }]; m.has_pin = true; state.pins[m.id] = body.pin; return [200, mint(m, state.now())]; }
  if (a === 'refresh') {
    if (state.refreshFails) return [401, { error: 'expired' }];
    try { const c = JSON.parse(Buffer.from(auth.split('.')[1], 'base64url')); const mm = MEMBERS.find(x => x.id === c.sub);
      if (!mm || c.exp <= state.now() || mm.church_id !== c.church_id) return [401, { error: 'expired' }]; return [200, mint(mm, state.now())]; }
    catch (e) { return [401, { error: 'expired' }]; }
  }
  if (!m || (state.pins[m.id] || '1234') !== body.pin) return [401, { error: 'invalid_login' }];
  return [200, mint(m, state.now())];
}

(async () => {
  fs.mkdirSync(OUT, { recursive: true });
  const srv = http.createServer((req, res) => {
    const rel = decodeURIComponent(req.url.split('?')[0]); const p = path.join(REPO, rel === '/' ? '/index.html' : rel);
    if (!p.startsWith(REPO) || !fs.existsSync(p) || fs.statSync(p).isDirectory()) { res.writeHead(404); return res.end(); }
    res.writeHead(200, { 'Content-Type': p.endsWith('.js') ? 'text/javascript' : p.endsWith('.svg') ? 'image/svg+xml' : p.endsWith('.png') ? 'image/png' : p.endsWith('.webmanifest') ? 'application/manifest+json' : 'text/html', 'Cache-Control': 'no-store' });
    res.end(fs.readFileSync(p));
  }).listen(0);
  const base = 'http://127.0.0.1:' + srv.address().port + '/';
  const browser = await chromium.launch({ executablePath: '/opt/pw-browsers/chromium' });
  const loginErrors = [];

  async function newPage({ width = 390, height = 844 } = {}) {
    const ctx = await browser.newContext({ viewport: { width, height }, timezoneId: 'Asia/Manila', deviceScaleFactor: 2, serviceWorkers: 'block' });
    const pg = await ctx.newPage();
    const state = { calls: [], pins: {}, refreshFails: false, now: () => T0 };
    pg.__state = state;
    await pg.clock.install({ time: new Date(T0) }); await pg.clock.resume();
    state.now = () => pg.__now || T0;
    await pg.route(/^https?:\/\/(?!127\.0\.0\.1)/, async r => {
      const url = r.request().url();
      if (/supabase\.co\/functions\/v1\/auth-login/.test(url)) {
        if (r.request().method() === 'OPTIONS') return r.fulfill({ status: 200, body: 'ok' });
        const [s, j] = fakeEF(state, r.request()); return r.fulfill({ status: s, contentType: 'application/json', body: JSON.stringify(j) });
      }
      if (/supabase\.co/.test(url)) return r.fulfill({ status: 200, contentType: 'application/json', body: r.request().method() === 'GET' ? '[]' : '[]' });
      if (/supabase-js/.test(url)) return r.fulfill({ contentType: 'text/javascript', body: fs.readFileSync(SUPA_UMD) });
      return r.fulfill({ status: 204, body: '' });
    });
    pg.on('pageerror', e => { const u = pg.url(); if (/member_login|leader_login|index\.html|\/$/.test(u)) { loginErrors.push(u + ': ' + e.message); console.log('  PAGE ERROR', u, e.message); } });
    pg.on('dialog', d => d.accept());
    return pg;
  }
  const setNow = async (pg, t) => { pg.__now = t; await pg.clock.setSystemTime(new Date(t)); };
  const waitUrl = async (pg, re, ms = 12000) => { const t = Date.now(); while (Date.now() - t < ms) { if (re.test(pg.url())) return true; await pg.waitForTimeout(100); } return false; };
  const visible = (pg, sel) => pg.evaluate(s => { const e = document.querySelector(s); return !!e && !!(e.offsetWidth || e.offsetHeight) && getComputedStyle(e).visibility !== 'hidden'; }, sel).catch(() => false);
  const waitVis = async (pg, sel, ms = 10000) => { const t = Date.now(); while (Date.now() - t < ms) { if (await visible(pg, sel)) return true; await pg.waitForTimeout(80); } return false; };

  async function pickChurchUI(pg, church, typed) {
    await waitVis(pg, '#churchSearch'); await pg.click('#churchSearch');
    if (typed) await pg.fill('#churchSearch', typed);
    await waitVis(pg, `#churchDropdown .church-opt:has-text("${church}")`); await pg.click(`#churchDropdown .church-opt:has-text("${church}")`);
  }
  async function uiLogin(pg, { church, q, name, pin = '1234', viaContinue = false }) {
    if (viaContinue) { await waitVis(pg, '#continueBtn'); await pg.click('#continueBtn'); }
    else {
      if (church) { await pickChurchUI(pg, church); }
      await waitVis(pg, '#nameSearch'); await pg.fill('#nameSearch', q);
      await waitVis(pg, `.search-item:has-text("${name}")`); await pg.click(`.search-item:has-text("${name}")`);
    }
    await waitVis(pg, '#step2 #pinInput'); await pg.waitForTimeout(150);
    await pg.focus('#pinInput'); await pg.keyboard.type(pin);
    await pg.waitForFunction(() => !/member_login\.html/.test(location.href), null, { timeout: 12000 });
    await pg.waitForLoadState('domcontentloaded'); await pg.waitForTimeout(500);
  }
  const ss = (pg, k) => pg.evaluate(k => { try { return JSON.parse(sessionStorage.getItem(k)); } catch (e) { return null; } }, k);
  const overlay = pg => pg.evaluate(() => ({ open: document.getElementById('overlay') && document.getElementById('overlay').classList.contains('open'), src: (() => { try { const u = document.getElementById('ovFrame').contentWindow.location; return u.pathname.split('/').pop() + u.search; } catch (e) { return null; } })(), hash: location.hash, tools: [...document.querySelectorAll('#toolList .tool .en')].map(e => e.textContent) })).catch(() => null);
  const expireAll = pg => pg.evaluate(() => { ['multiply_leader_session', 'multiply_member_session', 'multiply_jwt'].forEach(k => { const v = JSON.parse(sessionStorage.getItem(k) || 'null'); if (v) { if ('expiresAt' in v) v.expiresAt = '2020-01-01T00:00:00Z'; if ('expires_at' in v) v.expires_at = '2020-01-01T00:00:00Z'; sessionStorage.setItem(k, JSON.stringify(v)); } }); });
  const results = []; const rec = (n, t, a, ok) => { results.push({ n, t, a, ok }); console.log((ok ? 'PASS ' : 'FAIL ') + n + ' ' + t + ' :: ' + a); };
  const shot = (pg, name, full = false) => pg.screenshot({ path: path.join(OUT, name + '.png'), fullPage: full });

  // ---------- 1. The bounce is gone ----------
  { const pg = await newPage();
    await pg.goto(base + 'index.html');
    await waitUrl(pg, /member_login\.html/);
    const firstUrl = pg.url();
    await uiLogin(pg, { church: 'Rosehill', q: 'Gerry', name: 'Gerry Practice' });
    const home = await overlay(pg);
    await expireAll(pg);
    await pg.click('#toolList .tool:has-text("Dashboard")');
    const toLogin = await waitUrl(pg, /member_login\.html\?next=index\.html%23md/);
    const inFrame = pg.frames().length > 1 && pg.frames().some(f => /member_login|leader_login/.test(f.url()) && f !== pg.mainFrame());
    const chooser = await pg.evaluate(() => /Desktop|Mobile/.test(document.body.innerText));
    await shot(pg, '1_login_after_expiry_continue_390');
    await uiLogin(pg, { viaContinue: true });
    const back = await overlay(pg);
    // 1b: expiry while a leader tool is OPEN, then the tool re-gates inside the overlay (old bounce path)
    await pg.evaluate(() => { history.replaceState(null, '', 'index.html'); });
    await pg.click('#ovFrame').catch(() => {});
    await pg.goto(base + 'index.html'); await pg.waitForTimeout(600);
    await pg.click('#toolList .tool:has-text("Leader Tool")'); await pg.waitForTimeout(1500);
    await expireAll(pg);
    await pg.evaluate(() => document.getElementById('ovFrame').contentWindow.location.reload());
    const b1 = await waitUrl(pg, /member_login\.html\?next=index\.html%23mlt/);
    const b1Framed = pg.mainFrame().url().includes('member_login');
    // 1c: the Member Tool re-gates inside the overlay → member_login framebreaks to the top
    await uiLogin(pg, { viaContinue: true });
    const mltBack = await overlay(pg);
    await pg.goto(base + 'index.html'); await pg.waitForTimeout(500);
    await pg.click('#toolList .tool:has-text("Member Tool")'); await pg.waitForTimeout(1500);
    await expireAll(pg);
    await pg.evaluate(() => document.getElementById('ovFrame').contentWindow.location.reload());
    const c1 = await waitUrl(pg, /member_login\.html\?next=index\.html%23mmt/);
    rec('1', 'The bounce is gone: expired → the MAIN login full screen → back in the same tool',
      `first visit → ${firstUrl.replace(base, '')}; home tools [${home.tools}]; expired + tap Dashboard → top ${toLogin ? pg.url().includes('member_login') ? 'member_login?next=index.html#md' : '?' : 'NOT the login'}, login inside overlay ${inFrame}, Desktop/Mobile chooser ${chooser}; after login → ${back.hash} overlay ${back.open} ${back.src}; MLT re-gate inside overlay → top login next=#mlt ${b1} (top window ${b1Framed}); back in ${mltBack.hash} ${mltBack.src}; MMT re-gate → top login next=#mmt ${c1}`,
      /member_login\.html\?next=index\.html$/.test(firstUrl) && home.tools.join() === 'Member Tool,Leader Tool,Dashboard' && toLogin && !inFrame && !chooser
      && back.open && back.hash === '#md' && /multiply_dashboard\.html/.test(back.src) && b1 && b1Framed && mltBack.hash === '#mlt' && /lc_leader_tool/.test(mltBack.src) && c1);
    await pg.context().close(); }

  // ---------- 2. Old links ----------
  { const pg = await newPage();
    await pg.goto(base + 'leader_login.html'); await waitUrl(pg, /member_login/);
    const direct = pg.url().replace(base, '');
    const chooser = await pg.evaluate(() => /Desktop|Mobile|Leader Login/i.test(document.body.innerText));
    await pg.goto(base + 'attendance_admin.html'); await waitUrl(pg, /member_login/);
    const viaGate = pg.url().replace(base, '');
    await uiLogin(pg, { church: 'Rosehill', q: 'Lina', name: 'Lina Practice Leader' });
    const landed = pg.url().replace(base, '');
    await pg.context().close();
    const p2 = await newPage();
    await p2.goto(base + 'member_login.html');
    await uiLogin(p2, { church: 'Rosehill', q: 'Nina', name: 'Nina Practice Member' });
    const ninaHome = p2.url().replace(base, '');
    await p2.goto(base + 'attendance_admin.html'); await p2.waitForTimeout(2500);
    const ninaAdmin = p2.url().replace(base, '');
    await p2.context().close();
    rec('2', 'Old links: leader_login.html → main login; attendance_admin → login → back to attendance_admin; L0 on a leader page → home (no loop)',
      `leader_login direct → ${direct}; Leader-Login chooser text ${chooser}; attendance_admin (no session) → ${viaGate}; after login → ${landed}; L0 member lands ${ninaHome}, then attendance_admin → ${ninaAdmin}`,
      direct === 'member_login.html?next=index.html' && !chooser && viaGate === 'member_login.html?next=attendance_admin.html' && landed === 'attendance_admin.html' && ninaHome === 'member_tool.html' && ninaAdmin === 'member_tool.html'); }

  // ---------- 3. Sliding session ----------
  { const pg = await newPage();
    await pg.goto(base + 'member_login.html?next=index.html');
    await uiLogin(pg, { church: 'Rosehill', q: 'Gerry', name: 'Gerry Practice' });
    const s0 = await ss(pg, 'multiply_member_session');
    const fresh = Math.round((Date.parse(s0.expiresAt) - T0) / 60000);
    const n0 = pg.__state.calls.filter(c => c === 'refresh').length;
    await pg.mouse.click(10, 10); await pg.waitForTimeout(300);
    const nFresh = pg.__state.calls.filter(c => c === 'refresh').length - n0;
    await setNow(pg, T0 + 1 * H);                         // expiresAt − now = 23 h
    await pg.mouse.click(10, 10); await pg.waitForTimeout(600);
    const n1 = pg.__state.calls.filter(c => c === 'refresh').length - n0;
    const [j, l, m] = [await ss(pg, 'multiply_jwt'), await ss(pg, 'multiply_leader_session'), await ss(pg, 'multiply_member_session')];
    const want = new Date(T0 + 25 * H).toISOString();
    await setNow(pg, T0 + 1 * H + 5 * 60000); await pg.mouse.click(10, 10); await pg.keyboard.press('Shift'); await pg.waitForTimeout(400);
    const n2 = pg.__state.calls.filter(c => c === 'refresh').length - n0;
    pg.__state.refreshFails = true;
    await setNow(pg, T0 + 3 * H); await pg.mouse.click(10, 10); await pg.waitForTimeout(600);
    const n3 = pg.__state.calls.filter(c => c === 'refresh').length - n0;
    const m3 = await ss(pg, 'multiply_member_session'); const ov = await overlay(pg);
    rec('3', 'Sliding session: 24 h at login; refresh once at 23 h left; all three keys renewed; throttled; 401 harmless',
      `fresh login expiresAt = login + ${fresh / 60} h; click on a fresh session → ${nFresh} calls; at 23 h left click → ${n1} call; new expiresAt jwt ${j.expires_at} / leader ${l.expiresAt} / member ${m.expiresAt} (want ${want}); click again 5 min later → total ${n2}; refresh answers 401 → total ${n3}, member session kept ${m3.expiresAt === want}, shell still up ${ov && ov.tools.length === 3}`,
      fresh === 24 * 60 && nFresh === 0 && n1 === 1 && j.expires_at === want && l.expiresAt === want && m.expiresAt === want && n2 === 1 && n3 === 2 && m3.expiresAt === want && ov && ov.tools.length === 3);
    await pg.context().close(); }

  // ---------- 5. Reload keeps the tool; Back / Back ----------
  { const pg = await newPage();
    await pg.goto(base + 'favicon.svg');                 // a page before the app, so "Back again" has somewhere to go
    await pg.goto(base + 'member_login.html?next=index.html');
    await uiLogin(pg, { church: 'Rosehill', q: 'Gerry', name: 'Gerry Practice' });
    const out = [];
    for (const [key, label, file] of [['mlt', 'Leader Tool', 'lc_leader_tool'], ['md', 'Dashboard', 'multiply_dashboard'], ['mmt', 'Member Tool', 'member_tool']]) {
      await pg.click(`#toolList .tool:has-text("${label}")`); await pg.waitForTimeout(400);
      const h1 = await pg.evaluate(() => location.hash);
      await pg.reload(); await pg.waitForTimeout(1200);
      const r = await overlay(pg); const login = pg.url().includes('member_login');
      await pg.evaluate(() => history.back()); await pg.waitForTimeout(700);
      const home = await overlay(pg);
      out.push({ key, h1, reopened: r && r.open && r.hash === '#' + key && new RegExp(file).test(r.src), login, homeAfterBack: home && !home.open && home.hash === '' });
    }
    if (out[0].key === 'mlt') await shot(pg, '5_shell_home_after_back_390');
    await pg.evaluate(() => history.back()).catch(() => {}); await pg.waitForTimeout(1500);
    const left = pg.url();
    rec('5', 'Ctrl+Shift+R: the URL shows the tool, reload reopens it (no login); Back → home; Back again leaves',
      out.map(o => `${o.key}: URL ${o.h1}, reload reopened ${o.reopened}, login shown ${o.login}, Back → home ${o.homeAfterBack}`).join('; ') + `; second Back → ${left.replace(base, '')}`,
      out.every(o => o.h1 === '#' + o.key && o.reopened && !o.login && o.homeAfterBack) && /favicon\.svg$/.test(left));
    await pg.context().close(); }

  // ---------- 6. Hash safety ----------
  { const pg = await newPage();
    await pg.goto(base + 'member_login.html?next=index.html%23md');
    await uiLogin(pg, { church: 'Rosehill', q: 'Lina', name: 'Lina Practice Leader' });
    const a = await overlay(pg);
    await pg.goto(base + 'index.html#xyz<script>'); await pg.waitForTimeout(700);      // hash-only change (no reload)
    const b = await overlay(pg);
    await pg.goto(base + 'index.html#md'); await pg.waitForTimeout(700);               // hash-only change to a tool L2 can't open
    const b2 = await overlay(pg);
    await pg.reload(); await pg.waitForTimeout(700);
    await pg.evaluate(() => { location.hash = 'xyz'; }); await pg.reload(); await pg.waitForTimeout(900);   // garbage hash on a full reload
    const b3 = await overlay(pg);
    await pg.goto(base + 'index.html#mlt'); await pg.waitForTimeout(900);
    const c = await overlay(pg);
    rec('6', 'Hash safety: an L2 at index.html#md → home, no Dashboard; garbage hash → home; #mlt (allowed) opens',
      `L2 via #md (login next) → open ${a.open}, hash "${a.hash}", tools [${a.tools}]; garbage hash typed → open ${b.open}, hash "${b.hash}"; #md typed → open ${b2.open}, hash "${b2.hash}"; garbage on reload → open ${b3.open}, hash "${b3.hash}"; #mlt (allowed) → open ${c.open} ${c.src}`,
      !a.open && a.hash === '' && a.tools.join() === 'Member Tool,Leader Tool' && !b.open && b.hash === '' && !b2.open && b2.hash === '' && !b3.open && b3.hash === '' && c.open && /lc_leader_tool/.test(c.src));
    await pg.context().close(); }

  // ---------- 7 + 8 + 10. Church first, branding, Continue as, phone sizes ----------
  for (const w of [360, 390, 1280]) {
    const pg = await newPage({ width: w, height: w === 1280 ? 900 : 800 });
    await pg.goto(base + 'member_login.html?next=index.html');
    await waitVis(pg, '#churchSearch'); await pg.waitForTimeout(300);
    const neutral0 = await pg.evaluate(() => ({ name: document.getElementById('brandName').textContent, eyebrow: document.getElementById('brandEyebrow').textContent, mark: document.getElementById('brandMark').textContent, body: document.body.innerText, listOpen: document.getElementById('churchDropdown').classList.contains('show'), count: document.getElementById('churchCount').textContent }));
    await shot(pg, `neutral_church_picker_${w}`);
    await pg.click('#churchSearch'); await waitVis(pg, '#churchDropdown .church-opt');
    const neutral = Object.assign(neutral0, await pg.evaluate(() => ({ churches: [...document.querySelectorAll('#churchDropdown .c-name')].map(e => e.textContent), dropH: Math.round(document.getElementById('churchDropdown').getBoundingClientRect().height), scrollable: document.getElementById('churchDropdown').scrollHeight > document.getElementById('churchDropdown').clientHeight })));
    await shot(pg, `church_dropdown_open_${w}`);
    await pg.fill('#churchSearch', 'grace');
    const filtered = await pg.evaluate(() => [...document.querySelectorAll('#churchDropdown .c-name')].map(e => e.textContent));
    await shot(pg, `church_dropdown_search_${w}`);
    await pg.fill('#churchSearch', 'zzz');
    const none = await pg.evaluate(() => document.getElementById('churchDropdown').innerText.trim());
    await pg.fill('#churchSearch', '');
    const metrics = async () => pg.evaluate(() => {
      const vis = e => !!(e.offsetWidth || e.offsetHeight) && getComputedStyle(e).visibility !== 'hidden';
      const els = [...document.querySelectorAll('.church-opt, .search-input, .search-item, .btn-main, .link-btn, .pin-input')].filter(vis);
      return { sw: document.scrollingElement.scrollWidth, vw: innerWidth, minH: els.length ? Math.min(...els.map(e => Math.round(e.getBoundingClientRect().height))) : 999,
        small: els.filter(e => e.getBoundingClientRect().height < 48).map(e => e.className + ':' + e.textContent.trim().slice(0, 15)) };
    });
    await pg.click('#churchSearch'); await waitVis(pg, '#churchDropdown .church-opt');
    const m0 = await metrics();
    await pickChurchUI(pg, 'Canlubang', 'canl');
    const cgbcHead = await pg.evaluate(() => ({ name: document.getElementById('brandName').textContent, brand: getComputedStyle(document.documentElement).getPropertyValue('--brand').trim() }));
    await pg.fill('#nameSearch', 'Juan'); await waitVis(pg, '.search-item');
    const cgbcNames = await pg.evaluate(() => [...document.querySelectorAll('.search-item .si-name')].map(e => e.textContent.trim()));
    const m1 = await metrics();
    await shot(pg, `search_branded_cgbc_${w}`);
    await pg.click('button:has-text("Change church")'); await waitVis(pg, '#churchSearch');
    const afterChange = await pg.evaluate(() => document.getElementById('brandName').textContent);
    await pickChurchUI(pg, 'Rosehill', 'rose');
    const roseHead = await pg.evaluate(() => ({ name: document.getElementById('brandName').textContent, brand: getComputedStyle(document.documentElement).getPropertyValue('--brand').trim(), accent: getComputedStyle(document.documentElement).getPropertyValue('--accent').trim() }));
    await pg.fill('#nameSearch', 'Juan'); await waitVis(pg, '.search-item');
    const roseNames = await pg.evaluate(() => [...document.querySelectorAll('.search-item .si-name')].map(e => e.textContent.trim()));
    await pg.fill('#nameSearch', 'Gerry'); await waitVis(pg, '.search-item:has-text("Gerry")'); await pg.click('.search-item:has-text("Gerry")');
    await waitVis(pg, '#pinInput'); await pg.waitForTimeout(200);
    const pinAttrs = await pg.evaluate(() => { const i = document.getElementById('pinInput'); return { im: i.getAttribute('inputmode'), focused: document.activeElement === i, box: Math.round(document.querySelector('.pin-box').getBoundingClientRect().height) }; });
    await pg.keyboard.type('12');
    const m2 = await metrics();
    await shot(pg, `pin_step_branded_rosehill_${w}`);
    await pg.keyboard.type('34');
    await pg.waitForFunction(() => /index\.html/.test(location.href), null, { timeout: 10000 }); await pg.waitForTimeout(500);
    const ls = await pg.evaluate(() => Object.fromEntries(Object.keys(localStorage).map(k => [k, localStorage.getItem(k)])));
    const jwt = await ss(pg, 'multiply_jwt');
    const lsAll = JSON.stringify(ls);
    // sign out → Continue as
    await pg.click('button.signout'); await waitUrl(pg, /member_login/); await waitVis(pg, '#continueBtn');
    const cont = await pg.evaluate(() => ({ btn: document.getElementById('continueBtn').textContent, name: document.getElementById('brandName').textContent, brand: getComputedStyle(document.documentElement).getPropertyValue('--brand').trim() }));
    const m3 = await metrics();
    await shot(pg, `continue_as_${w}`);
    await uiLogin(pg, { viaContinue: true });
    const backIn = pg.url().replace(base, '');
    await pg.click('button.signout'); await waitUrl(pg, /member_login/); await waitVis(pg, '#notYouBtn');
    await pg.click('#notYouBtn'); await waitVis(pg, '#nameSearch');
    const forgot = await pg.evaluate(() => ({ ls: localStorage.getItem('multiply_login_remember'), name: document.getElementById('brandName').textContent, brand: getComputedStyle(document.documentElement).getPropertyValue('--brand').trim(), savedChurch: JSON.parse(localStorage.getItem('multiply_login_church') || 'null') }));
    // a fresh page load on this phone now opens on the saved church (no Continue-as, no picker)
    await pg.reload(); await waitVis(pg, '#nameSearch'); await pg.waitForTimeout(400);
    const defaulted = await pg.evaluate(() => ({ name: document.getElementById('brandName').textContent, picker: !document.getElementById('stepChurch').classList.contains('hidden'), step1: !document.getElementById('step1').classList.contains('hidden') }));
    await shot(pg, `default_saved_church_${w}`);
    await pg.click('button:has-text("Change church")'); await waitVis(pg, '#churchSearch');
    await pickChurchUI(pg, 'Canlubang', 'canl');
    const switched = await pg.evaluate(() => JSON.parse(localStorage.getItem('multiply_login_church') || 'null'));
    await pg.reload(); await waitVis(pg, '#nameSearch'); await pg.waitForTimeout(400);
    const defaulted2 = await pg.evaluate(() => document.getElementById('brandName').textContent);
    // ?church=cgbc link
    await pg.goto(base + 'member_login.html?church=cgbc'); await waitVis(pg, '#nameSearch');
    const linkHead = await pg.evaluate(() => document.getElementById('brandName').textContent);
    await pg.fill('#nameSearch', 'Juan'); await waitVis(pg, '.search-item');
    const linkNames = await pg.evaluate(() => [...document.querySelectorAll('.search-item .si-name')].map(e => e.textContent.trim()));
    const sizes = [m0, m1, m2, m3];
    if (w === 390) {
      rec('7', 'Church first + branding: pick a church, search only its names, card re-brands; no branding → default palette; ?church=cgbc',
        `neutral header "${neutral.name}" (mark ${neutral.mark}, eyebrow "${neutral.eyebrow}", "MEMBER TOOL" shown ${/MEMBER TOOL/i.test(neutral.body)}); churches ${neutral.churches.length}; Canlubang header "${cgbcHead.name}", --brand ${cgbcHead.brand}; Canlubang "Juan" → [${cgbcNames}]; Change church → "${afterChange}"; Rosehill header "${roseHead.name}", --brand ${roseHead.brand}, --accent ${roseHead.accent}; Rosehill "Juan" → [${roseNames}]; ?church=cgbc header "${linkHead}", "Juan" → [${linkNames}]`,
        neutral.name === 'MULTIPLY' && neutral.mark === 'M' && !/MEMBER TOOL/i.test(neutral.body) && neutral.churches.length === 30 && cgbcHead.name === 'Canlubang Grace Baptist Church' && cgbcHead.brand === '#0e3a2c'
        && cgbcNames.length === 1 && /Juan Canlubang/.test(cgbcNames[0]) && afterChange === 'MULTIPLY' && roseHead.name === 'Rosehill Christian Church' && roseHead.brand === '#5a2a82' && roseHead.accent === '#d4a017'
        && roseNames.length === 1 && /Juan Rosehill/.test(roseNames[0]) && linkHead === 'Canlubang Grace Baptist Church' && linkNames.length === 1 && /Juan Canlubang/.test(linkNames[0]));
      rec('12', 'Church dropdown with quick search (30 churches): closed until tapped, scrolls, filters as you type, "no match" message',
        `before tapping: list open ${neutral0.listOpen}, "${neutral0.count}"; tapped: ${neutral.churches.length} churches, dropdown ${neutral.dropH}px tall, scrolls ${neutral.scrollable}; typed "grace" → [${filtered}]; "zzz" → "${none}"`,
        !neutral0.listOpen && neutral0.count === '30 churches use MULTIPLY.' && neutral.churches.length === 30 && neutral.scrollable && neutral.dropH <= 380
        && filtered.length === 3 && filtered.every(n => /grace/i.test(n)) && none === 'No church matches that name.');
      rec('13', 'The phone remembers the church: the next login opens on it; Change church → the new one becomes the default',
        `saved after login ${JSON.stringify(forgot.savedChurch && forgot.savedChurch.slug)} (keys ${forgot.savedChurch && Object.keys(forgot.savedChurch)}); Not you? → name step on "${forgot.name}"; reload → "${defaulted.name}", picker shown ${defaulted.picker}, name step ${defaulted.step1}; Change church → Canlubang saved "${switched && switched.slug}"; reload → "${defaulted2}"`,
        forgot.savedChurch && forgot.savedChurch.slug === 'rosehill' && Object.keys(forgot.savedChurch).sort().join() === 'branding,name,slug' && forgot.name === 'Rosehill Christian Church'
        && defaulted.name === 'Rosehill Christian Church' && !defaulted.picker && defaulted.step1 && switched && switched.slug === 'cgbc' && defaulted2 === 'Canlubang Grace Baptist Church');
      rec('8', 'Continue as: remembered, church-branded → PIN → in; Not you? → forgets the person (church stays the default); localStorage holds no token or PIN',
        `localStorage keys [${Object.keys(ls)}] = ${ls.multiply_login_remember}; token in localStorage ${lsAll.includes(jwt.token)}; PIN in localStorage ${/1234/.test(lsAll)}; after sign-out: "${cont.btn}" on "${cont.name}" (--brand ${cont.brand}); PIN → ${backIn}; Not you? → remember ${forgot.ls}, header "${forgot.name}"; PIN numeric keypad ${pinAttrs.im}, autofocus ${pinAttrs.focused}, box ${pinAttrs.box}px`,
        Object.keys(ls).sort().join() === 'multiply_login_church,multiply_login_remember' && JSON.parse(ls.multiply_login_remember).memberId === 'T-GERRY' && Object.keys(JSON.parse(ls.multiply_login_remember)).sort().join() === 'church,memberId,name' && !lsAll.includes(jwt.token) && !/1234/.test(lsAll)
        && cont.btn === 'Continue as Gerry' && cont.name === 'Rosehill Christian Church' && cont.brand === '#5a2a82' && backIn === 'index.html' && forgot.ls === null && forgot.name === 'Rosehill Christian Church'
        && pinAttrs.im === 'numeric' && pinAttrs.focused && pinAttrs.box >= 48);
    }
    rec('10-' + w, `${w}px: no sideways scroll, every tap target ≥ 48 px (picker, search, PIN, Continue as)`,
      sizes.map((m, i) => `${['church dropdown', 'search', 'pin', 'continue'][i]} sw ${m.sw}/${m.vw} min ${m.minH}px${m.small.length ? ' small ' + m.small.join('|') : ''}`).join('; '),
      sizes.every(m => m.sw <= m.vw && m.minH >= 48));
    await pg.context().close();
  }

  // ---------- 9. Level routing ----------
  { const out = {};
    for (const [who, q, name] of [['L0', 'Nina', 'Nina Practice Member'], ['L2', 'Lina', 'Lina Practice Leader'], ['L5', 'Gerry', 'Gerry Practice']]) {
      const pg = await newPage(); await pg.goto(base + 'index.html'); await waitUrl(pg, /member_login/);
      await uiLogin(pg, { church: 'Rosehill', q, name }); await pg.waitForTimeout(500);
      const o = await overlay(pg); out[who] = { url: pg.url().replace(base, ''), tools: o ? o.tools : null };
      if (who === 'L5') await shot(pg, 'shell_l5_390');
      await pg.context().close();
    }
    rec('9', 'Level routing: L0 → Member Tool directly; L2 → MMT + MLT; L5 → all three', JSON.stringify(out),
      out.L0.url === 'member_tool.html' && out.L2.tools.join() === 'Member Tool,Leader Tool' && out.L5.tools.join() === 'Member Tool,Leader Tool,Dashboard'); }

  // ---------- extra: first-time PIN set-up still works ----------
  { const pg = await newPage(); await pg.goto(base + 'member_login.html');
    await pickChurchUI(pg, 'Canlubang'); await pg.fill('#nameSearch', 'Newbie'); await waitVis(pg, '.search-item'); await pg.click('.search-item');
    await waitVis(pg, '#pinNew'); await pg.focus('#pinInput'); await pg.keyboard.type('4321');
    await waitVis(pg, '#pinInputC'); await pg.waitForTimeout(150); await pg.focus('#pinInputC'); await pg.keyboard.type('4321');
    const ok = await waitUrl(pg, /member_tool\.html/);
    rec('11', 'First-time PIN set-up (set + confirm) still works', `set_pin called ${pg.__state.calls.includes('set_pin')}; landed ${pg.url().replace(base, '')}`, ok && pg.__state.calls.includes('set_pin'));
    await pg.context().close(); }

  // ---------- ?v= one value ----------
  { const vs = new Set(); for (const f of fs.readdirSync(REPO).filter(f => f.endsWith('.html'))) { const m = fs.readFileSync(path.join(REPO, f), 'utf8').match(/multiply_shared\.js\?v=(\d+)/g); (m || []).forEach(x => vs.add(x)); }
    rec('V', '?v= bumped in ALL consumers (one value)', [...vs].join(', '), vs.size === 1 && vs.has('multiply_shared.js?v=17')); }
  rec('E', 'No page errors on the login, stub and shell pages', loginErrors.length ? loginErrors.join(' | ') : 'none', loginErrors.length === 0);
  fs.writeFileSync(path.join(OUT, 'browser_results.md'), ['| # | Scenario | Result | Actual |', '|---|---|---|---|', ...results.map(r => `| ${r.n} | ${r.t} | ${r.ok ? '✅ PASS' : '❌ FAIL'} | ${String(r.a).replace(/\|/g, '\\|')} |`)].join('\n') + '\n');
  console.log(`\n${results.filter(r => r.ok).length}/${results.length} passed`);
  await browser.close(); srv.close();
})().catch(e => { console.error(e); process.exit(1); });
