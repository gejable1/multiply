// Spec 007 - auth-login Edge Function test. Runs the REAL index.ts in Deno against a
// fake PostgREST (practice data only: two practice churches, test members).
// Usage: node ef007.js <path to index.ts> <deno binary> <deno project dir with deno.json mapping djwt>
'use strict';
const http = require('http'); const fs = require('fs'); const path = require('path'); const { spawn } = require('child_process');
const bcrypt = require('bcryptjs'); const crypto = require('crypto');
const [FN, DENO, DDIR] = process.argv.slice(2);
const SECRET = 'practice-secret-for-tests-only-0123456789';
const H = bcrypt.hashSync('1234', 4);
const db = {
  churches: [
    { id: 'c-rose', name: 'Rosehill Christian Church', slug: 'rosehill', status: 'active', settings: { secret: 'x' }, branding: { logo_url: 'https://example.org/rose.png', primary: '#123456', accent: 'red', evil: '<script>' } },
    { id: 'c-cgbc', name: 'Canlubang Grace Baptist Church', slug: 'cgbc', status: 'active', settings: {}, branding: { logo_url: 'javascript:alert(1)' } },
    { id: 'c-old', name: 'Closed Practice Church', slug: 'closed', status: 'inactive', settings: {}, branding: {} },
  ],
  members: [
    { id: 'm-rose-juan', name: 'Juan Practice', church_id: 'c-rose', pipeline_level: 5, member_pin_hash: H, is_test_member: true, is_external_user: false, facilitator_role: null },
    { id: 'm-cgbc-juan', name: 'Juan Tester', church_id: 'c-cgbc', pipeline_level: 2, member_pin_hash: H, is_test_member: true, is_external_user: false, facilitator_role: null },
    { id: 'm-old-juan', name: 'Juan Closed', church_id: 'c-old', pipeline_level: 1, member_pin_hash: H, is_test_member: true, is_external_user: false },
  ],
  app_sessions: [],
};
function filt(rows, p) {
  for (const [k, v] of p) {
    if (['select', 'order', 'limit', 'offset', 'columns'].includes(k)) continue;
    const m = v.match(/^(eq|ilike|gte|in|is)\.(.*)$/s); if (!m) continue; const [, op, val] = m;
    rows = rows.filter(r => op === 'eq' ? String(r[k]) === val : op === 'gte' ? +r[k] >= +val : op === 'is' ? (val === 'null' ? r[k] == null : String(r[k]) === val)
      : op === 'in' ? val.replace(/^\(|\)$/g, '').split(',').map(x => x.replace(/^"|"$/g, '')).includes(String(r[k]))
      : new RegExp('^' + val.split('%').map(x => x.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')).join('.*') + '$', 'i').test(String(r[k] || '')));
  }
  return rows;
}
const rest = http.createServer((req, res) => {
  let b = ''; req.on('data', c => b += c); req.on('end', () => {
    const u = new URL(req.url, 'http://x'); const send = (s, o) => { res.writeHead(s, { 'content-type': 'application/json' }); res.end(JSON.stringify(o)); };
    if (u.pathname.startsWith('/rest/v1/rpc/')) return send(200, null);
    const t = (u.pathname.match(/\/rest\/v1\/([^/]+)/) || [])[1]; if (!db[t]) return send(404, { message: 'no table' });
    let rows = filt(db[t], u.searchParams);
    if (req.method === 'GET') {
      const o = u.searchParams.get('order'); if (o) { const c = o.split('.')[0]; rows = rows.slice().sort((a, b) => String(a[c]).localeCompare(String(b[c]))); }
      const l = u.searchParams.get('limit'); if (l) rows = rows.slice(0, +l);
      const sel = (u.searchParams.get('select') || '*').split(',');
      const out = rows.map(r => sel[0] === '*' ? r : Object.fromEntries(sel.map(c => [c, r[c]])));
      if ((req.headers.accept || '').includes('vnd.pgrst.object')) return out.length === 1 ? send(200, out[0]) : send(406, { code: 'PGRST116', message: 'x' });
      return send(200, out);
    }
    const body = JSON.parse(b || 'null');
    if (req.method === 'POST') { db[t].push(Object.assign({ id: t + db[t].length }, body)); return send(201, []); }
    if (req.method === 'PATCH') { rows.forEach(r => Object.assign(r, body)); return send(200, []); }
    send(200, []);
  });
}).listen(0);

const b64u = x => Buffer.from(x).toString('base64url');
function jwt(payload, secret = SECRET) {
  const h = b64u(JSON.stringify({ alg: 'HS256', typ: 'JWT' })), p = b64u(JSON.stringify(payload));
  return h + '.' + p + '.' + crypto.createHmac('sha256', secret).update(h + '.' + p).digest('base64url');
}
const decode = t => JSON.parse(Buffer.from(t.split('.')[1], 'base64url').toString());

(async () => {
  const port = 8700 + Math.floor(Math.random() * 200);
  const env = Object.assign({}, process.env, { SUPABASE_URL: 'http://127.0.0.1:' + rest.address().port, SUPABASE_SERVICE_ROLE_KEY: 'service-role-fake', JWT_SECRET: SECRET, NO_PROXY: '127.0.0.1', no_proxy: '127.0.0.1' });
  fs.copyFileSync(FN, path.join(DDIR, 'fn.ts'));
  const wrapper = path.join(DDIR, 'serve.ts');
  fs.writeFileSync(wrapper, `const orig = Deno.serve; (Deno as any).serve = (h: any) => orig({ port: ${port}, onListen(){ console.log('READY'); } }, h); await import('./fn.ts');\n`);
  const d = spawn(DENO, ['run', '-A', wrapper], { cwd: DDIR, env });
  await new Promise((ok, no) => { let o = ''; d.stdout.on('data', c => { o += c; if (o.includes('READY')) ok(); }); d.stderr.on('data', c => process.stderr.write(c)); d.on('exit', c => no(new Error('deno exited ' + c))); });
  const call = async (body, token) => { const r = await fetch('http://127.0.0.1:' + port, { method: 'POST', headers: Object.assign({ 'content-type': 'application/json' }, token ? { authorization: 'Bearer ' + token } : {}), body: JSON.stringify(body) }); return { s: r.status, j: await r.json() }; };
  const results = []; const rec = (n, t, a, ok) => { results.push({ n, t, a, ok }); console.log((ok ? 'PASS ' : 'FAIL ') + n + ' ' + t + ' :: ' + a); };
  const H24 = 24 * 3600 * 1000;

  { const r = await call({ action: 'churches' });
    rec('E1', 'churches: active only, safe fields, branding sanitized', JSON.stringify(r.j),
      r.s === 200 && r.j.churches.length === 2 && r.j.churches.every(c => Object.keys(c).sort().join() === 'branding,name,slug')
      && JSON.stringify(r.j.churches[0].branding) === '{}' /* cgbc: javascript: logo dropped */ && JSON.stringify(r.j.churches[1].branding) === '{"logo_url":"https://example.org/rose.png","primary":"#123456"}'); }
  { const r = await call({ action: 'search', q: 'Juan' });
    rec('E2', 'search without a church: no names (church first)', JSON.stringify(r.j), r.s === 200 && r.j.results.length === 0 && r.j.error === 'church_required'); }
  { const a = await call({ action: 'search', q: 'Juan', church_slug: 'cgbc' }); const b = await call({ action: 'search', q: 'Juan', church_slug: 'rosehill' });
    const c = await call({ action: 'search', q: '', church_slug: 'cgbc' }); const x = await call({ action: 'search', q: 'Juan', church_slug: 'nope' }); const y = await call({ action: 'search', q: 'Juan', church_slug: 'closed' });
    rec('E3', 'search inside one church only; slug-only call brands; unknown / inactive church → nothing',
      `cgbc ${a.j.results.map(m => m.name)}; rosehill ${b.j.results.map(m => m.name)}; slug-only church ${c.j.church && c.j.church.name}; unknown ${x.j.results.length}; inactive ${y.j.results.length}; no hash leaked ${!JSON.stringify(a.j).includes('$2')}`,
      a.j.results.length === 1 && a.j.results[0].id === 'm-cgbc-juan' && a.j.results[0].church.slug === 'cgbc' && b.j.results.length === 1 && b.j.results[0].id === 'm-rose-juan'
      && c.j.church && c.j.church.name === 'Canlubang Grace Baptist Church' && c.j.results.length === 0 && x.j.results.length === 0 && y.j.results.length === 0 && !JSON.stringify(a.j).includes('$2')); }
  let login;
  { const t0 = Date.now(); const r = await call({ member_id: 'm-rose-juan', pin: '1234' }); login = r.j; const c = decode(r.j.token);
    const sess = db.app_sessions[db.app_sessions.length - 1];
    rec('E4', 'login: 24-hour JWT + app_sessions.expires_at 24 h', `exp in ${((Date.parse(r.j.expires_at) - t0) / 3600000).toFixed(2)} h; claims church ${c.church_id}, level ${c.leader_level}; app_sessions expires in ${((Date.parse(sess.expires_at) - t0) / 3600000).toFixed(2)} h`,
      r.s === 200 && Math.abs(Date.parse(r.j.expires_at) - t0 - H24) < 5000 && c.church_id === 'c-rose' && Math.abs(Date.parse(sess.expires_at) - t0 - H24) < 5000); }
  { db.members[0].pipeline_level = 4;                                    // level changed since login
    const before = db.app_sessions[db.app_sessions.length - 1].expires_at;
    await new Promise(r => setTimeout(r, 1100));
    const t0 = Date.now(); const r = await call({ action: 'refresh' }, login.token); const c = decode(r.j.token);
    const sess = db.app_sessions[db.app_sessions.length - 1];
    rec('E5', 'refresh: fresh 24-hour JWT, fresh claims, same shape as login, app_sessions stamped',
      `status ${r.s}; keys ${Object.keys(r.j).sort()}; new exp in ${((Date.parse(r.j.expires_at) - t0) / 3600000).toFixed(2)} h; level ${c.leader_level}; church ${c.church_id}; app_sessions ${before} → ${sess.expires_at}`,
      r.s === 200 && Object.keys(r.j).sort().join() === 'expires_at,profile,token' && Math.abs(Date.parse(r.j.expires_at) - t0 - H24) < 5000 && c.leader_level === 4 && r.j.profile.pipeline_level === 4
      && c.church_id === 'c-rose' && sess.expires_at === r.j.expires_at && sess.expires_at !== before);
    db.members[0].pipeline_level = 5; }
  { const now = Math.floor(Date.now() / 1000); const base = { sub: 'm-rose-juan', role: 'authenticated', aud: 'authenticated', church_id: 'c-rose', leader_level: 5, iat: now, exp: now + 3600 };
    const tamperedPayload = (() => { const [h, , s] = login.token.split('.'); return h + '.' + b64u(JSON.stringify(Object.assign(decode(login.token), { church_id: 'c-cgbc' }))) + '.' + s; })();
    const cases = {
      'tampered (church_id edited, old signature)': await call({ action: 'refresh' }, tamperedPayload),
      'signed with a wrong secret': await call({ action: 'refresh' }, jwt(base, 'not-the-secret')),
      'expired': await call({ action: 'refresh' }, jwt(Object.assign({}, base, { iat: now - 90000, exp: now - 10 }))),
      'deleted member': await call({ action: 'refresh' }, jwt(Object.assign({}, base, { sub: 'm-gone' }))),
      'validly signed but church_id ≠ the member\'s church': await call({ action: 'refresh' }, jwt(Object.assign({}, base, { church_id: 'c-cgbc' }))),
      'no token': await call({ action: 'refresh' }),
      'garbage token': await call({ action: 'refresh' }, 'abc.def.ghi'),
    };
    const all = Object.entries(cases).map(([k, r]) => `${k}: ${r.s} ${r.j.error}`);
    rec('E6', 'refresh security: every bad token → 401 {error:"expired"}', all.join('; '), Object.values(cases).every(r => r.s === 401 && r.j.error === 'expired')); }
  { const r = await call({ member_id: 'm-rose-juan', pin: '9999' }); const s = await call({ action: 'set_pin', member_id: 'm-rose-juan', pin: '1111' });
    rec('E7', 'PIN rules unchanged (wrong PIN 401, set_pin on a set PIN 409)', `${r.s} ${r.j.error}; ${s.s} ${s.j.error}`, r.s === 401 && r.j.error === 'invalid_login' && s.s === 409); }

  fs.writeFileSync(path.join(__dirname, 'ef_results.md'), ['| # | Check | Result | Actual |', '|---|---|---|---|', ...results.map(r => `| ${r.n} | ${r.t} | ${r.ok ? '✅ PASS' : '❌ FAIL'} | ${String(r.a).replace(/\|/g, '\\|')} |`)].join('\n') + '\n');
  console.log(`\n${results.filter(r => r.ok).length}/${results.length} passed`);
  d.kill(); rest.close();
})().catch(e => { console.error(e); process.exit(1); });
