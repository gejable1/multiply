// MULTIPLY - auth-login Edge Function (Path 1 - HS256 / legacy JWT_SECRET)
//
// Consolidated login surface. Three actions, all anon-callable (pre-auth) -
// the EF *is* the auth boundary, so the login pages never read/write `members`
// from the client and the PIN hash never leaves the server. This is what lets
// `members` RLS lock the table from anon while login still works.
//
//   action:"churches" {}              -> Spec 007 (Pastor, Dec 9 2026: pick the
//                                        church FIRST): the active churches'
//                                        safe fields {name,slug,branding} for
//                                        the login's church picker. No ids.
//   action:"search"  {q, church_slug,  -> name-search directory for the login
//                     min_level?}         picker, WITHIN ONE CHURCH (Spec 007:
//                                        church_slug is REQUIRED - names are
//                                        never listed across churches). Returns
//                                        id/name/role/has_pin ONLY - never
//                                        member_pin_hash - plus the church's
//                                        {name,slug,branding} (branding
//                                        sanitized). Optional min_level filters
//                                        BEFORE the limit.
//   action:"login"   {member_id,pin}  -> bcrypt-verify the PIN (service role,
//   (default)                            bypasses RLS) + mint a 24h church JWT
//                                        + last-login stamp + app_sessions row.
//   action:"set_pin" {member_id,pin}  -> FIRST-login PIN claim: only when the
//                                        member has no hash yet. bcrypt-hash,
//                                        store, stamp, then mint (auto-login).
//   action:"change_pin" {member_id,    -> member-initiated change: a hash already
//                     current_pin,         exists; bcrypt-verify current_pin, then
//                     new_pin}             overwrite. No session minted.
//   action:"refresh" {} + Authorization: Bearer <church JWT>  (Spec 007)
//                                     -> sliding session: verify the JWT's
//                                        signature + expiry, re-read the member
//                                        (must exist, SAME church_id), mint a
//                                        fresh 24h JWT with fresh claims, same
//                                        response shape as login. Anything
//                                        else -> 401 {error:"expired"}.
//
// Telemetry (S78 #322/#323): leader-ness is derived SERVER-SIDE from the
// member's pipeline_level (>= LEADER_MIN_LEVEL), never from a client-supplied
// `stamp` - the browser can no longer declare itself a leader. Every login
// (member or leader) is recorded in the unified `app_sessions` logbook, and
// each login opportunistically reaps expired-open sessions. A legacy `stamp`
// field in the body is simply ignored, so old login pages keep working.
import { createClient } from "npm:@supabase/supabase-js@2";
import bcrypt from "npm:bcryptjs@2.4.3";
import { create, verify } from "https://deno.land/x/djwt@v3.0.2/mod.ts";

const SUPABASE_URL  = Deno.env.get("SUPABASE_URL")!;
const SERVICE_ROLE  = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const JWT_SECRET    = Deno.env.get("JWT_SECRET")!;
const SESSION_HOURS = 24;   // Spec 007 (Pastor, Dec 9 2026): 24h window, renewed while in use (action "refresh")
const LEADER_MIN_LEVEL = 2;   // pipeline_level >= 2 == LCL+ == leader (Inv #33)

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const json = (b: unknown, s = 200) =>
  new Response(JSON.stringify(b), { status: s, headers: { ...cors, "Content-Type": "application/json" } });

let _key: CryptoKey | null = null;
async function hmacKey() {
  if (_key) return _key;
  _key = await crypto.subtle.importKey(
    "raw", new TextEncoder().encode(JWT_SECRET),
    { name: "HMAC", hash: "SHA-256" }, false, ["sign", "verify"],
  );
  return _key;
}

function admin() {
  return createClient(SUPABASE_URL, SERVICE_ROLE, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}

// Build the church-scoped session JWT + the public response for a verified member.
async function mintSession(m: any) {
  const now = Math.floor(Date.now() / 1000);
  const exp = now + SESSION_HOURS * 3600;
  const payload = {
    sub: m.id, role: "authenticated", aud: "authenticated",
    church_id: m.church_id ?? null,
    leader_level: m.pipeline_level ?? 0,
    name: m.name ?? null,
    is_test: !!m.is_test_member, is_guest: !!m.is_external_user,
    iat: now, exp,
  };
  const token = await create({ alg: "HS256", typ: "JWT" }, payload, await hmacKey());
  return {
    token,
    expires_at: new Date(exp * 1000).toISOString(),
    profile: {
      id: m.id, name: m.name, pipeline_level: m.pipeline_level ?? 0,
      church_id: m.church_id ?? null, facilitator_role: m.facilitator_role ?? null,
      is_test_member: !!m.is_test_member, is_external_user: !!m.is_external_user,
    },
  };
}

// Server-derived leader test - the single source of truth for telemetry (#322).
function isLeaderLevel(m: any): boolean {
  return (m?.pipeline_level ?? 0) >= LEADER_MIN_LEVEL;
}

// Best-effort post-auth stamp (S78). Records the member/leader last-login
// column AND a row in the unified app_sessions logbook (#323), then reaps any
// expired-open sessions (#324). All steps non-fatal - login never depends on
// telemetry succeeding.
async function stampLogin(sb: any, memberId: string, isLeader: boolean, ua: string, churchId: string | null) {
  const nowIso = new Date().toISOString();
  const col = isLeader ? "leader_last_login" : "member_last_login";
  try { await sb.from("members").update({ [col]: nowIso }).eq("id", memberId); } catch { /* ignore */ }
  try {
    await sb.from("app_sessions").insert({
      member_id: memberId,
      is_leader: isLeader,
      church_id: churchId ?? null,
      expires_at: new Date(Date.now() + SESSION_HOURS * 3600 * 1000).toISOString(),
      user_agent_hint: (ua || "").slice(0, 180),
    });
  } catch { /* ignore */ }
  try { await sb.rpc("reap_expired_sessions"); } catch { /* ignore */ }
}

// Spec 007: the church a search row belongs to - SAFE fields only. Branding is
// sanitized here so the login page can paint it without trusting stored JSON:
// logo_url must be https, colors must be #hex. Anything else is dropped.
const HEX = /^#[0-9a-fA-F]{3}([0-9a-fA-F]{3})?$/;
function safeBranding(b: any) {
  const out: Record<string, string> = {};
  if (!b || typeof b !== "object") return out;
  if (typeof b.logo_url === "string" && /^https:\/\/[^\s"'<>()]+$/.test(b.logo_url) && b.logo_url.length <= 500) out.logo_url = b.logo_url;
  if (typeof b.primary === "string" && HEX.test(b.primary)) out.primary = b.primary;
  if (typeof b.accent === "string" && HEX.test(b.accent)) out.accent = b.accent;
  return out;
}
function safeChurch(c: any) {
  if (!c) return null;
  return { name: c.name ?? null, slug: c.slug ?? null, branding: safeBranding(c.branding) };
}

// Spec 007 refresh: stamp the member's open app_sessions row with the new
// expiry. Best-effort and non-fatal - a refresh never depends on telemetry.
async function stampRefresh(sb: any, memberId: string, expiresIso: string) {
  try {
    await sb.from("app_sessions").update({ expires_at: expiresIso })
      .eq("member_id", memberId).is("ended_at", null);
  } catch { /* ignore */ }
}

const MEMBER_COLS =
  "id,name,pipeline_level,church_id,member_pin_hash,facilitator_role,is_test_member,is_external_user";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST")    return json({ error: "method_not_allowed" }, 405);

  let body: any;
  try { body = await req.json(); } catch { return json({ error: "bad_json" }, 400); }
  const action = (body.action || "login").toString();
  const ua = req.headers.get("user-agent") || "";
  const sb = admin();

  // -- CHURCHES (Spec 007: the login's church picker) ---------------------
  // Active churches only, safe fields only (no ids, no settings).
  if (action === "churches") {
    const { data, error } = await sb.from("churches").select("name,slug,branding,status").order("name");
    if (error) return json({ error: "churches_failed" }, 500);
    const churches = (data || []).filter((c: any) => !c.status || c.status === "active").map(safeChurch);
    return json({ churches });
  }

  // -- SEARCH ------------------------------------------------------------
  // Anon name-search for the login picker. Safe columns only; the hash is
  // reduced to a boolean (has_pin) so the client knows enter-PIN vs set-PIN.
  // Optional min_level filters BEFORE the limit (leader picker passes 2).
  if (action === "search") {
    const q = (body.q || "").toString().trim();
    const minLevel = Number.isFinite(+body.min_level) ? +body.min_level : 0;
    // Spec 007 (church first): the search runs ONLY inside one church, named
    // by its slug. No slug, or an unknown / inactive church -> no names. The
    // response also carries that church's safe fields, so a church link
    // (?church=<slug>) can brand the page before anyone types (a slug-only
    // call with no q returns just {results:[], church}).
    const slug = (body.church_slug ?? "").toString().trim().toLowerCase();
    if (!slug) return json({ results: [], church: null, error: "church_required" });
    const { data: ch, error: chErr } = await sb.from("churches").select("id,name,slug,branding,status").eq("slug", slug).maybeSingle();
    if (chErr) return json({ error: "search_failed" }, 500);
    if (!ch || (ch.status && ch.status !== "active")) return json({ results: [], church: null });
    const slugChurch = safeChurch(ch);
    if (q.length < 2) return json({ results: [], church: slugChurch });
    let query = sb
      .from("members")
      .select("id,name,pipeline_level,facilitator_role,lc_group,discipler_name,member_pin_hash,is_test_member,is_external_user,church_id")
      .ilike("name", "%" + q + "%");
    if (minLevel > 0) query = query.gte("pipeline_level", minLevel);
    query = query.eq("church_id", ch.id);
    const { data, error } = await query.order("name").limit(8);
    if (error) return json({ error: "search_failed" }, 500);
    const results = (data || []).map((m: any) => ({
      id: m.id, name: m.name, pipeline_level: m.pipeline_level ?? 0,
      facilitator_role: m.facilitator_role ?? null,
      lc_group: m.lc_group ?? null, discipler_name: m.discipler_name ?? null,
      is_test_member: !!m.is_test_member, is_external_user: !!m.is_external_user,
      has_pin: !!m.member_pin_hash,
      church: slugChurch,
    }));
    return json({ results, church: slugChurch });
  }

  // -- SET_PIN (first-login claim) ---------------------------------------
  if (action === "set_pin") {
    const memberId = (body.member_id || "").trim();
    const pin = (body.pin ?? "").toString();
    if (!memberId || pin.length < 4) return json({ error: "missing_credentials" }, 400);

    const { data: m, error } = await sb.from("members").select(MEMBER_COLS).eq("id", memberId).maybeSingle();
    if (error || !m) return json({ error: "invalid_login" }, 401);
    if (m.member_pin_hash) return json({ error: "pin_already_set" }, 409);

    const hash = bcrypt.hashSync(pin, 10);
    const { error: upErr } = await sb.from("members").update({
      member_pin_hash: hash,
      member_pin_set_at: new Date().toISOString(),
    }).eq("id", memberId);
    if (upErr) return json({ error: "set_failed" }, 500);

    await stampLogin(sb, m.id, isLeaderLevel(m), ua, m.church_id);
    return json(await mintSession({ ...m, member_pin_hash: hash }));
  }

  // -- CHANGE_PIN (member-initiated; requires the current PIN) -----------
  // Distinct from set_pin's first-login claim: here a hash already exists and
  // the caller must prove the CURRENT pin (server-side bcrypt) before we
  // overwrite. No session minted - the caller is already logged in.
  if (action === "change_pin") {
    const memberId = (body.member_id || "").trim();
    const cur = (body.current_pin ?? "").toString();
    const nw  = (body.new_pin ?? "").toString();
    if (!memberId || cur.length < 4 || nw.length < 4) return json({ error: "missing_credentials" }, 400);

    const { data: m, error } = await sb.from("members").select(MEMBER_COLS).eq("id", memberId).maybeSingle();
    if (error || !m || !m.member_pin_hash) return json({ error: "invalid_login" }, 401);

    let ok = false;
    try { ok = bcrypt.compareSync(cur, m.member_pin_hash); } catch { ok = false; }
    if (!ok) return json({ error: "invalid_login" }, 401);

    const hash = bcrypt.hashSync(nw, 10);
    const { error: upErr } = await sb.from("members").update({
      member_pin_hash: hash,
      member_pin_set_at: new Date().toISOString(),
    }).eq("id", memberId);
    if (upErr) return json({ error: "set_failed" }, 500);

    return json({ ok: true });
  }

  // -- REFRESH (Spec 007: sliding session) --------------------------------
  // The caller proves an UNEXPIRED, correctly-signed church JWT. We re-read
  // the member (must still exist, SAME church - the church can never be
  // changed by the client) and mint a fresh JWT with fresh claims (the level
  // may have changed). Lifecycle status does not block, as for login.
  if (action === "refresh") {
    const auth = req.headers.get("authorization") || "";
    const tok = auth.replace(/^Bearer\s+/i, "").trim();
    if (!tok) return json({ error: "expired" }, 401);
    let claims: any;
    try { claims = await verify(tok, await hmacKey()); }   // signature + exp
    catch { return json({ error: "expired" }, 401); }
    if (!claims || typeof claims.sub !== "string" || !claims.sub) return json({ error: "expired" }, 401);
    if (typeof claims.exp !== "number" || claims.exp * 1000 <= Date.now()) return json({ error: "expired" }, 401);

    const { data: m, error } = await sb.from("members").select(MEMBER_COLS).eq("id", claims.sub).maybeSingle();
    if (error || !m) return json({ error: "expired" }, 401);
    if ((m.church_id ?? null) !== (claims.church_id ?? null)) return json({ error: "expired" }, 401);

    const out = await mintSession(m);
    await stampRefresh(sb, m.id, out.expires_at);
    return json(out);
  }

  // -- LOGIN (default) ---------------------------------------------------
  const memberId = (body.member_id || "").trim();
  const pin = (body.pin ?? "").toString();
  if (!memberId || !pin) return json({ error: "missing_credentials" }, 400);

  const { data: m, error } = await sb.from("members").select(MEMBER_COLS).eq("id", memberId).maybeSingle();

  // Uniform failure - never reveal whether the id or the PIN was the problem.
  if (error || !m || !m.member_pin_hash) return json({ error: "invalid_login" }, 401);

  let ok = false;
  try { ok = bcrypt.compareSync(pin, m.member_pin_hash); } catch { ok = false; }
  if (!ok) return json({ error: "invalid_login" }, 401);

  await stampLogin(sb, m.id, isLeaderLevel(m), ua, m.church_id);
  return json(await mintSession(m));
});
