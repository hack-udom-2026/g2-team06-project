import express from "express";
import { createServer } from "node:http";
import { httpServerHandler } from "cloudflare:node";
import { env } from "cloudflare:workers";
import { createHash, randomUUID } from "node:crypto";

const app = express();
app.use(express.json());

// ---- การเชื่อมต่อ Supabase (เก็บค่าลับใน Worker เท่านั้น ไม่มีในไฟล์ฝั่งผู้ใช้) ----

const EXERCISE_TYPES = new Set(["walk", "run", "cycle", "fitness", "swim", "aerobics", "other"]);

function readEnv(name) {
  try {
    if (env && env[name]) return String(env[name]);
  } catch {}
  try {
    if (typeof process !== "undefined" && process.env && process.env[name]) {
      return String(process.env[name]);
    }
  } catch {}
  return "";
}

function supabaseConfig() {
  const url = readEnv("SUPABASE_URL").replace(/\/+$/, "");
  const anonKey = readEnv("SUPABASE_ANON_KEY");
  if (!url || !anonKey) return null;
  return { url, anonKey };
}

function httpError(status, message) {
  const error = new Error(message);
  error.status = status;
  return error;
}

function asyncRoute(handler) {
  return async (req, res) => {
    try {
      await handler(req, res);
    } catch (error) {
      if (res.headersSent) return;
      res
        .status(error.status || 502)
        .json({ error: error.message || "เกิดข้อผิดพลาดจากเซิร์ฟเวอร์" });
    }
  };
}

async function supabaseRequest(path, options = {}) {
  const config = supabaseConfig();
  if (!config) {
    throw httpError(
      503,
      "ยังไม่ได้ตั้งค่าการเชื่อมต่อ Supabase (SUPABASE_URL, SUPABASE_ANON_KEY) ใน Worker"
    );
  }

  const url = new URL(config.url + path);
  for (const [key, value] of Object.entries(options.query || {})) {
    if (value !== undefined && value !== null && value !== "") {
      url.searchParams.set(key, String(value));
    }
  }

  const headers = { apikey: config.anonKey, Accept: "application/json" };
  if (options.token) headers.Authorization = "Bearer " + options.token;
  if (options.body !== undefined) headers["Content-Type"] = "application/json";
  if (options.headers) Object.assign(headers, options.headers);

  const response = await fetch(url.toString(), {
    method: options.method || "GET",
    headers,
    body: options.body !== undefined ? JSON.stringify(options.body) : undefined,
  });

  const text = await response.text();
  let data = null;
  if (text) {
    try {
      data = JSON.parse(text);
    } catch {
      data = null;
    }
  }

  return { ok: response.ok, status: response.status, data };
}

function supabaseErrorMessage(result) {
  const data = result && result.data;
  if (data && typeof data === "object") {
    return String(
      data.msg || data.message || data.error_description || data.error || data.code || ""
    );
  }
  return "";
}

function mapAuthError(result, fallbackStatus, fallbackMessage) {
  const message = supabaseErrorMessage(result).toLowerCase();
  const code = result.data && result.data.code ? String(result.data.code).toLowerCase() : "";
  const combined = message + " " + code;

  if (
    result.status === 429 ||
    combined.includes("rate limit") ||
    combined.includes("over_request_rate_limit")
  ) {
    return httpError(429, "มีการเรียกใช้งานถี่เกินไป กรุณาลองใหม่อีกครั้งภายหลัง");
  }
  if (
    combined.includes("already registered") ||
    combined.includes("already exists") ||
    combined.includes("user_already_exists")
  ) {
    return httpError(409, "อีเมลนี้ถูกใช้สมัครสมาชิกแล้ว");
  }
  if (combined.includes("email not confirmed")) {
    return httpError(403, "กรุณายืนยันอีเมลก่อนเข้าสู่ระบบ");
  }
  if (combined.includes("invalid_credentials") || combined.includes("invalid login credentials") || combined.includes("invalid grant")) {
    return httpError(401, "อีเมลหรือรหัสผ่านไม่ถูกต้อง");
  }
  if (
    combined.includes("signup is disabled") ||
    combined.includes("signup_disabled") ||
    combined.includes("email_provider_disabled")
  ) {
    return httpError(403, "ระบบสมัครสมาชิกด้วยอีเมลถูกปิดไว้ใน Supabase");
  }
  if (combined.includes("weak_password") || combined.includes("password")) {
    return httpError(400, "รหัสผ่านไม่ผ่านเงื่อนไข ต้องมีอย่างน้อย 6 ตัวอักษร");
  }
  if (
    combined.includes("email_address_invalid") ||
    combined.includes("invalid email") ||
    combined.includes("unable to validate email")
  ) {
    return httpError(400, "รูปแบบอีเมลไม่ถูกต้อง");
  }
  return httpError(fallbackStatus, fallbackMessage);
}

function isMissingTableResult(result) {
  if (!result || result.ok) return false;
  const data = result.data || {};
  const code = String(data.code || "");
  const message = String(data.message || data.msg || "");
  if (code === "42P01" || code === "PGRST205") return true;
  return /does not exist|could not find the table|schema cache/i.test(message);
}

function getBearerToken(req) {
  const header = req.headers.authorization || "";
  return header.startsWith("Bearer ") ? header.slice(7).trim() : "";
}

function getOrigin(req) {
  if (req.headers.origin) return String(req.headers.origin).replace(/\/+$/, "");
  const host = req.headers.host || "localhost:8787";
  const isLocal = host.startsWith("localhost") || host.startsWith("127.0.0.1");
  const protoHeader = req.headers["x-forwarded-proto"];
  const proto = protoHeader
    ? String(protoHeader).split(",")[0].trim()
    : isLocal
      ? "http"
      : "https";
  return proto + "://" + host;
}

async function requireUser(req, res) {
  const token = getBearerToken(req);
  if (!token) {
    res.status(401).json({ error: "กรุณาเข้าสู่ระบบก่อน" });
    return null;
  }
  const result = await supabaseRequest("/auth/v1/user", { token });
  if (!result.ok || !result.data || !result.data.id) {
    res.status(401).json({ error: "เซสชันหมดอายุหรือไม่ถูกต้อง กรุณาเข้าสู่ระบบอีกครั้ง" });
    return null;
  }
  return { token, user: result.data };
}

// ---- profiles (RLS: เห็นเฉพาะแถวของตัวเอง) ----

function profileFromRow(row, user) {
  const meta = user.user_metadata || {};
  return {
    id: user.id,
    email: user.email || "",
    name: row && row.name ? row.name : meta.name || "",
    birthDate: row && row.birth_date ? row.birth_date : "",
    weight:
      row && row.weight !== null && row.weight !== undefined ? Number(row.weight) : null,
    height:
      row && row.height !== null && row.height !== undefined ? Number(row.height) : null,
    goal: row && row.goal ? row.goal : "",
    createdAt: row && row.created_at ? row.created_at : user.created_at || "",
  };
}

async function fetchProfileRow(user, token) {
  const result = await supabaseRequest("/rest/v1/profiles", {
    token,
    query: { select: "*", id: "eq." + user.id, limit: "1" },
  });
  if (!result.ok) {
    if (isMissingTableResult(result)) {
      throw httpError(
        503,
        "ยังไม่ได้สร้างตาราง profiles ใน Supabase — กรุณารันไฟล์ database/supabase.sql ใน Supabase SQL Editor"
      );
    }
    throw httpError(result.status === 401 ? 401 : 502, "โหลดข้อมูลส่วนตัวไม่สำเร็จ");
  }
  return Array.isArray(result.data) && result.data.length > 0 ? result.data[0] : null;
}

// ---- exercises (RLS: เห็นเฉพาะแถวของตัวเอง) ----

function exerciseFromRow(row) {
  return {
    id: row.id,
    type: row.type,
    date: row.date,
    minutes: row.minutes,
    distanceKm:
      row.distance_km === null || row.distance_km === undefined
        ? null
        : Number(row.distance_km),
    steps: row.steps === null || row.steps === undefined ? null : row.steps,
    note: row.note || "",
    route: Array.isArray(row.route) ? row.route : null,
    createdAt: row.created_at,
  };
}

// ---- โหมดสำรอง: Cloudflare D1 (ใช้เมื่อยังไม่ได้ตั้งค่า Supabase ทำให้ใช้งานได้ทันที) ----

const D1_SCHEMA = [
  `CREATE TABLE IF NOT EXISTS users (
    id TEXT PRIMARY KEY,
    email TEXT NOT NULL UNIQUE,
    salt TEXT NOT NULL,
    password_hash TEXT NOT NULL,
    name TEXT NOT NULL DEFAULT '',
    birth_date TEXT,
    weight REAL,
    height REAL,
    goal TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL
  )`,
  `CREATE TABLE IF NOT EXISTS sessions (
    token TEXT PRIMARY KEY,
    refresh_token TEXT NOT NULL UNIQUE,
    user_id TEXT NOT NULL,
    expires_at INTEGER NOT NULL,
    refresh_expires_at INTEGER NOT NULL,
    created_at TEXT NOT NULL
  )`,
  `CREATE TABLE IF NOT EXISTS exercises (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id TEXT NOT NULL,
    type TEXT NOT NULL,
    date TEXT NOT NULL,
    minutes INTEGER NOT NULL,
    distance_km REAL,
    steps INTEGER,
    note TEXT NOT NULL DEFAULT '',
    route TEXT,
    created_at TEXT NOT NULL
  )`,
  `CREATE INDEX IF NOT EXISTS exercises_user_date_idx ON exercises (user_id, date DESC)`,
  `CREATE TABLE IF NOT EXISTS activities (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    owner_key TEXT NOT NULL,
    title TEXT NOT NULL,
    created_at TEXT NOT NULL
  )`,
  `CREATE INDEX IF NOT EXISTS activities_owner_idx ON activities (owner_key, id)`,
  `CREATE TABLE IF NOT EXISTS site_files (
    path TEXT PRIMARY KEY,
    kind TEXT NOT NULL,
    title TEXT NOT NULL DEFAULT '',
    content TEXT NOT NULL,
    content_type TEXT NOT NULL DEFAULT '',
    synced_at TEXT NOT NULL
  )`,
];

const D1_ACCESS_TTL_MS = 60 * 60 * 1000;
const D1_REFRESH_TTL_MS = 30 * 24 * 60 * 60 * 1000;

const SITE_FILES = [
  "index.html",
  "sports.html",
  "locations.html",
  "running.html",
  "cycling.html",
  "fitness.html",
  "login.html",
  "register.html",
  "forgot-password.html",
  "walking.html",
  "style.css",
  "script.js",
];

let d1InitPromise = null;

function getD1() {
  try {
    if (env && env.DB) return env.DB;
  } catch {}
  return null;
}

function getHtmlTitle(html) {
  const match = /<title>([^<]*)<\/title>/i.exec(html || "");
  return match ? match[1].trim() : "";
}

async function syncSiteFilesToD1(db) {
  let assets = null;
  try {
    if (env && env.ASSETS && typeof env.ASSETS.fetch === "function") {
      assets = env.ASSETS;
    }
  } catch {}
  if (!assets) return;

  const syncedAt = new Date().toISOString();
  for (const filePath of SITE_FILES) {
    try {
      const response = await assets.fetch(new Request("https://assets.local/" + filePath));
      if (!response || !response.ok) continue;
      const content = await response.text();
      const kind = filePath.endsWith(".html") ? "page" : "asset";
      const title = kind === "page" ? getHtmlTitle(content) : "";
      const contentType = response.headers.get("content-type") || "";
      await db
        .prepare(
          "INSERT INTO site_files (path, kind, title, content, content_type, synced_at) VALUES (?, ?, ?, ?, ?, ?) ON CONFLICT(path) DO UPDATE SET kind = excluded.kind, title = excluded.title, content = excluded.content, content_type = excluded.content_type, synced_at = excluded.synced_at WHERE site_files.content <> excluded.content OR site_files.title <> excluded.title OR site_files.kind <> excluded.kind"
        )
        .bind(filePath, kind, title, content, contentType, syncedAt)
        .run();
    } catch {}
  }
}

async function ensureD1() {
  const db = getD1();
  if (!db) {
    throw httpError(503, "ยังไม่ได้ตั้งค่าฐานข้อมูล Cloudflare D1 (binding DB)");
  }
  if (!d1InitPromise) {
    d1InitPromise = (async () => {
      for (const statement of D1_SCHEMA) {
        await db.prepare(statement).run();
      }
      await syncSiteFilesToD1(db);
    })().catch((error) => {
      d1InitPromise = null;
      throw error;
    });
  }
  await d1InitPromise;
  return db;
}

function hashD1Password(password, salt) {
  return createHash("sha256").update(salt + ":" + password).digest("hex");
}

function d1PublicUser(row) {
  return {
    id: row.id,
    email: row.email || "",
    name: row.name || "",
    birthDate: row.birth_date || "",
    weight:
      row.weight === null || row.weight === undefined ? null : Number(row.weight),
    height:
      row.height === null || row.height === undefined ? null : Number(row.height),
    goal: row.goal || "",
    createdAt: row.created_at || "",
  };
}

function d1ExerciseFromRow(row) {
  let route = null;
  if (row.route) {
    try {
      route = JSON.parse(row.route);
    } catch {
      route = null;
    }
  }
  return {
    id: row.id,
    type: row.type,
    date: row.date,
    minutes: row.minutes,
    distanceKm:
      row.distance_km === null || row.distance_km === undefined
        ? null
        : Number(row.distance_km),
    steps: row.steps === null || row.steps === undefined ? null : row.steps,
    note: row.note || "",
    route: Array.isArray(route) ? route : null,
    createdAt: row.created_at,
  };
}

function d1Only(handler) {
  return (req, res, next) => {
    if (supabaseConfig()) return next();
    Promise.resolve(handler(req, res)).catch((error) => {
      if (res.headersSent) return;
      res
        .status(error.status || 502)
        .json({ error: error.message || "เกิดข้อผิดพลาดจากเซิร์ฟเวอร์" });
    });
  };
}

async function requireD1User(req, res) {
  const token = getBearerToken(req);
  if (!token) {
    res.status(401).json({ error: "กรุณาเข้าสู่ระบบก่อน" });
    return null;
  }
  const db = await ensureD1();
  const row = await db
    .prepare(
      "SELECT u.id, u.email, u.name, u.birth_date, u.weight, u.height, u.goal, u.created_at FROM sessions s JOIN users u ON u.id = s.user_id WHERE s.token = ? AND s.expires_at > ?"
    )
    .bind(token, Date.now())
    .first();
  if (!row) {
    res.status(401).json({ error: "เซสชันหมดอายุหรือไม่ถูกต้อง กรุณาเข้าสู่ระบบอีกครั้ง" });
    return null;
  }
  return { token, user: row, db };
}

async function createD1Session(db, userId) {
  const token = randomUUID();
  const refreshToken = randomUUID();
  const now = Date.now();
  const expiresAt = now + D1_ACCESS_TTL_MS;
  await db
    .prepare(
      "INSERT INTO sessions (token, refresh_token, user_id, expires_at, refresh_expires_at, created_at) VALUES (?, ?, ?, ?, ?, ?)"
    )
    .bind(
      token,
      refreshToken,
      userId,
      expiresAt,
      now + D1_REFRESH_TTL_MS,
      new Date(now).toISOString()
    )
    .run();
  return { token, refreshToken, expiresAt };
}

function d1SessionPayload(user, session) {
  return {
    token: session.token,
    refreshToken: session.refreshToken,
    expiresAt: session.expiresAt,
    user: d1PublicUser(user),
  };
}

async function d1Register(req, res) {
  const body = req.body || {};
  const email = String(body.email ?? "").trim().toLowerCase();
  const password = String(body.password ?? "");
  const name = String(body.name ?? "").trim();

  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
    return res.status(400).json({ error: "กรุณากรอกอีเมลให้ถูกต้อง" });
  }
  if (password.length < 6) {
    return res.status(400).json({ error: "รหัสผ่านต้องมีอย่างน้อย 6 ตัวอักษร" });
  }

  const db = await ensureD1();
  const existing = await db
    .prepare("SELECT id FROM users WHERE email = ?")
    .bind(email)
    .first();
  if (existing) {
    return res.status(409).json({ error: "อีเมลนี้ถูกใช้สมัครสมาชิกแล้ว" });
  }

  const id = randomUUID();
  const salt = randomUUID();
  const displayName = (name || email.split("@")[0]).slice(0, 80);
  await db
    .prepare(
      "INSERT INTO users (id, email, salt, password_hash, name, created_at) VALUES (?, ?, ?, ?, ?, ?)"
    )
    .bind(
      id,
      email,
      salt,
      hashD1Password(password, salt),
      displayName,
      new Date().toISOString()
    )
    .run();

  res.status(201).json({
    message: "สมัครสมาชิกสำเร็จ กรุณาเข้าสู่ระบบ",
    needEmailConfirm: false,
  });
}

async function d1Login(req, res) {
  const body = req.body || {};
  const email = String(body.email ?? "").trim().toLowerCase();
  const password = String(body.password ?? "");
  if (!email || !password) {
    return res.status(400).json({ error: "กรุณากรอกอีเมลและรหัสผ่าน" });
  }
  const db = await ensureD1();
  const user = await db
    .prepare("SELECT * FROM users WHERE email = ?")
    .bind(email)
    .first();
  if (!user || user.password_hash !== hashD1Password(password, user.salt)) {
    return res.status(401).json({ error: "อีเมลหรือรหัสผ่านไม่ถูกต้อง" });
  }
  const session = await createD1Session(db, user.id);
  res.json(d1SessionPayload(user, session));
}

async function d1Refresh(req, res) {
  const body = req.body || {};
  const refreshToken = String(body.refreshToken ?? "");
  if (!refreshToken) {
    return res.status(400).json({ error: "ไม่พบ refresh token" });
  }

  const db = await ensureD1();
  const row = await db
    .prepare(
      "SELECT s.user_id, u.id, u.email, u.name, u.birth_date, u.weight, u.height, u.goal, u.created_at FROM sessions s JOIN users u ON u.id = s.user_id WHERE s.refresh_token = ? AND s.refresh_expires_at > ?"
    )
    .bind(refreshToken, Date.now())
    .first();
  if (!row) {
    return res.status(401).json({ error: "เซสชันหมดอายุ กรุณาเข้าสู่ระบบใหม่" });
  }

  await db.prepare("DELETE FROM sessions WHERE refresh_token = ?").bind(refreshToken).run();
  const session = await createD1Session(db, row.user_id);
  res.json(d1SessionPayload(row, session));
}

async function d1Logout(req, res) {
  const token = getBearerToken(req);
  if (token) {
    try {
      const db = await ensureD1();
      await db.prepare("DELETE FROM sessions WHERE token = ?").bind(token).run();
    } catch {}
  }
  res.status(204).end();
}

async function d1ForgotPassword(req, res) {
  return res.status(503).json({
    error:
      "ระบบลืมรหัสผ่านต้องใช้ Supabase Auth (ยังไม่ได้ตั้งค่า SUPABASE_URL, SUPABASE_ANON_KEY)",
  });
}

async function d1ResetPassword(req, res) {
  return res.status(400).json({
    error: "ลิงก์ตั้งรหัสผ่านไม่ถูกต้องหรือหมดอายุ (โหมดสำรองไม่รองรับอีเมล)",
  });
}

async function d1GetMe(req, res) {
  const auth = await requireD1User(req, res);
  if (!auth) return;
  res.json(d1PublicUser(auth.user));
}

async function d1UpdateMe(req, res) {
  const auth = await requireD1User(req, res);
  if (!auth) return;

  const body = req.body || {};
  let name = auth.user.name || "";
  let birthDate = auth.user.birth_date || "";
  let weight = auth.user.weight === undefined ? null : auth.user.weight;
  let height = auth.user.height === undefined ? null : auth.user.height;
  let goal = auth.user.goal || "";

  if (body.name !== undefined) {
    const value = String(body.name).trim();
    if (value === "") return res.status(400).json({ error: "กรุณากรอกชื่อ" });
    name = value.slice(0, 80);
  }
  if (body.birthDate !== undefined) {
    const value = String(body.birthDate).trim();
    if (value !== "" && !/^\d{4}-\d{2}-\d{2}$/.test(value)) {
      return res.status(400).json({ error: "กรุณากรอกวันเกิดในรูปแบบ ปี-เดือน-วัน" });
    }
    birthDate = value;
  }
  if (body.weight !== undefined) {
    weight =
      body.weight === "" || body.weight === null ? null : Number(body.weight);
    if (weight !== null && (!Number.isFinite(weight) || weight <= 0 || weight > 500)) {
      return res.status(400).json({ error: "น้ำหนักต้องอยู่ระหว่าง 1-500 กิโลกรัม" });
    }
  }
  if (body.height !== undefined) {
    height =
      body.height === "" || body.height === null ? null : Number(body.height);
    if (height !== null && (!Number.isFinite(height) || height < 30 || height > 300)) {
      return res.status(400).json({ error: "ส่วนสูงต้องอยู่ระหว่าง 30-300 เซนติเมตร" });
    }
  }
  if (body.goal !== undefined) {
    goal = String(body.goal).trim().slice(0, 120);
  }

  await auth.db
    .prepare(
      "UPDATE users SET name = ?, birth_date = ?, weight = ?, height = ?, goal = ? WHERE id = ?"
    )
    .bind(name, birthDate || null, weight, height, goal, auth.user.id)
    .run();

  const updated = await auth.db
    .prepare(
      "SELECT id, email, name, birth_date, weight, height, goal, created_at FROM users WHERE id = ?"
    )
    .bind(auth.user.id)
    .first();
  res.json(d1PublicUser(updated || auth.user));
}

async function d1GetExercises(req, res) {
  const auth = await requireD1User(req, res);
  if (!auth) return;

  const type = String(req.query.type ?? "").trim();
  if (type !== "" && !EXERCISE_TYPES.has(type)) {
    return res.status(400).json({ error: "ประเภทกิจกรรมไม่ถูกต้อง" });
  }

  const result = type
    ? await auth.db
        .prepare(
          "SELECT * FROM exercises WHERE user_id = ? AND type = ? ORDER BY date DESC, created_at DESC"
        )
        .bind(auth.user.id, type)
        .all()
    : await auth.db
        .prepare("SELECT * FROM exercises WHERE user_id = ? ORDER BY date DESC, created_at DESC")
        .bind(auth.user.id)
        .all();

  const rows = Array.isArray(result.results) ? result.results : [];
  res.json(rows.map(d1ExerciseFromRow));
}

async function d1PostExercises(req, res) {
  const auth = await requireD1User(req, res);
  if (!auth) return;

  const body = req.body || {};

  const type = String(body.type ?? "").trim();
  if (!EXERCISE_TYPES.has(type)) {
    return res.status(400).json({ error: "กรุณาเลือกประเภทกิจกรรม" });
  }

  const date = String(body.date ?? "").trim();
  if (!/^\d{4}-\d{2}-\d{2}$/.test(date) || Number.isNaN(Date.parse(date))) {
    return res.status(400).json({ error: "กรุณากรอกวันที่ให้ถูกต้อง" });
  }

  const minutes = Number(body.minutes);
  if (!Number.isFinite(minutes) || minutes < 1 || minutes > 1440) {
    return res.status(400).json({ error: "กรุณากรอกเวลาเป็นนาที (1-1440)" });
  }

  let distanceKm = null;
  if (body.distanceKm !== undefined && body.distanceKm !== null && body.distanceKm !== "") {
    distanceKm = Number(body.distanceKm);
    if (!Number.isFinite(distanceKm) || distanceKm < 0 || distanceKm > 1000) {
      return res.status(400).json({ error: "ระยะทางต้องเป็นตัวเลขตั้งแต่ 0 ขึ้นไป" });
    }
  }

  let steps = null;
  if (body.steps !== undefined && body.steps !== null && body.steps !== "") {
    steps = Number(body.steps);
    if (!Number.isInteger(steps) || steps < 0 || steps > 1000000) {
      return res.status(400).json({ error: "จำนวนก้าวต้องเป็นจำนวนเต็มตั้งแต่ 0 ขึ้นไป" });
    }
  }

  let route = null;
  if (body.route !== undefined && body.route !== null) {
    if (!Array.isArray(body.route)) {
      return res.status(400).json({ error: "ข้อมูลเส้นทางไม่ถูกต้อง" });
    }
    if (body.route.length > 5000) {
      return res.status(400).json({ error: "ข้อมูลเส้นทางยาวเกินไป" });
    }
    if (body.route.length > 0) {
      const points = [];
      for (const pair of body.route) {
        if (!Array.isArray(pair) || pair.length !== 2) {
          return res.status(400).json({ error: "ข้อมูลเส้นทางไม่ถูกต้อง" });
        }
        const lat = Number(pair[0]);
        const lon = Number(pair[1]);
        if (
          !Number.isFinite(lat) ||
          lat < -90 ||
          lat > 90 ||
          !Number.isFinite(lon) ||
          lon < -180 ||
          lon > 180
        ) {
          return res.status(400).json({ error: "พิกัดในเส้นทางไม่ถูกต้อง" });
        }
        points.push([
          Math.round(lat * 1000000) / 1000000,
          Math.round(lon * 1000000) / 1000000,
        ]);
      }
      route = points;
    }
  }

  const row = await auth.db
    .prepare(
      "INSERT INTO exercises (user_id, type, date, minutes, distance_km, steps, note, route, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?) RETURNING *"
    )
    .bind(
      auth.user.id,
      type,
      date,
      Math.round(minutes),
      distanceKm,
      steps,
      String(body.note ?? "").trim().slice(0, 200),
      route ? JSON.stringify(route) : null,
      new Date().toISOString()
    )
    .first();

  if (!row) throw httpError(502, "บันทึกประวัติการออกกำลังกายไม่สำเร็จ");
  res.status(201).json(d1ExerciseFromRow(row));
}

async function d1DeleteExercise(req, res) {
  const auth = await requireD1User(req, res);
  if (!auth) return;

  const id = String(req.params.id ?? "").trim();
  if (!/^\d+$/.test(id)) {
    return res.status(400).json({ error: "รหัสประวัติไม่ถูกต้อง" });
  }

  const row = await auth.db
    .prepare("DELETE FROM exercises WHERE id = ? AND user_id = ? RETURNING id")
    .bind(Number(id), auth.user.id)
    .first();
  if (!row) {
    return res.status(404).json({ error: "ไม่พบประวัติการออกกำลังกายนี้" });
  }
  res.status(204).end();
}

function getGuestId(req) {
  const value = String(req.headers["x-guest-id"] || "").trim();
  if (!/^[A-Za-z0-9_-]{12,64}$/.test(value)) return "";
  return value;
}

async function resolveD1ActivityOwner(req, res) {
  const token = getBearerToken(req);
  const db = await ensureD1();
  if (token) {
    const row = await db
      .prepare(
        "SELECT u.id FROM sessions s JOIN users u ON u.id = s.user_id WHERE s.token = ? AND s.expires_at > ?"
      )
      .bind(token, Date.now())
      .first();
    if (row) {
      return { kind: "user", key: "user:" + row.id, userId: row.id, db };
    }
  }
  const guestId = getGuestId(req);
  if (guestId) {
    return { kind: "guest", key: "guest:" + guestId, guestId, db };
  }
  res.status(401).json({ error: "กรุณาเข้าสู่ระบบหรือระบุรหัสอุปกรณ์ก่อน" });
  return null;
}

function activityFromD1Row(row) {
  return { id: row.id, title: row.title, createdAt: row.created_at || "" };
}

async function d1GetActivities(req, res) {
  const owner = await resolveD1ActivityOwner(req, res);
  if (!owner) return;
  const result = await owner.db
    .prepare("SELECT id, title, created_at FROM activities WHERE owner_key = ? ORDER BY id ASC")
    .bind(owner.key)
    .all();
  const rows = Array.isArray(result.results) ? result.results : [];
  res.json(rows.map(activityFromD1Row));
}

async function d1PostActivity(req, res) {
  const owner = await resolveD1ActivityOwner(req, res);
  if (!owner) return;
  const title = String((req.body || {}).title ?? "").trim();
  if (title === "") {
    return res.status(400).json({ error: "กรุณาพิมพ์ชื่อกิจกรรม" });
  }
  if (title.length > 120) {
    return res.status(400).json({ error: "ชื่อกิจกรรมยาวเกินไป (ไม่เกิน 120 ตัวอักษร)" });
  }
  const row = await owner.db
    .prepare(
      "INSERT INTO activities (owner_key, title, created_at) VALUES (?, ?, ?) RETURNING id, title, created_at"
    )
    .bind(owner.key, title, new Date().toISOString())
    .first();
  if (!row) throw httpError(502, "บันทึกกิจกรรมไม่สำเร็จ");
  res.status(201).json(activityFromD1Row(row));
}

async function d1DeleteActivity(req, res) {
  const owner = await resolveD1ActivityOwner(req, res);
  if (!owner) return;
  const id = String(req.params.id ?? "").trim();
  if (!/^\d+$/.test(id)) {
    return res.status(400).json({ error: "รหัสกิจกรรมไม่ถูกต้อง" });
  }
  const row = await owner.db
    .prepare("DELETE FROM activities WHERE id = ? AND owner_key = ? RETURNING id")
    .bind(Number(id), owner.key)
    .first();
  if (!row) {
    return res.status(404).json({ error: "ไม่พบกิจกรรมนี้" });
  }
  res.status(204).end();
}

// ---- สมัครสมาชิก / เข้าสู่ระบบ / ออกจากระบบ / ลืมรหัสผ่าน (Supabase Auth) ----

async function sessionResponse(session) {
  const user = session.user;
  const row = await fetchProfileRow(user, session.access_token);
  return {
    token: session.access_token,
    refreshToken: session.refresh_token,
    expiresAt: Date.now() + Number(session.expires_in || 3600) * 1000,
    user: profileFromRow(row, user),
  };
}

app.post(
  "/api/register",
  d1Only(d1Register),
  asyncRoute(async (req, res) => {
    const body = req.body || {};
    const email = String(body.email ?? "").trim().toLowerCase();
    const password = String(body.password ?? "");
    const name = String(body.name ?? "").trim();

    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
      return res.status(400).json({ error: "กรุณากรอกอีเมลให้ถูกต้อง" });
    }
    if (password.length < 6) {
      return res.status(400).json({ error: "รหัสผ่านต้องมีอย่างน้อย 6 ตัวอักษร" });
    }

    const result = await supabaseRequest("/auth/v1/signup", {
      method: "POST",
      body: { email, password, data: { name: name.slice(0, 80) } },
    });

    if (!result.ok) {
      throw mapAuthError(result, 400, "สมัครสมาชิกไม่สำเร็จ");
    }

    const user = result.data && result.data.user;
    const session = result.data && result.data.session;
    const emailConfirmed =
      Boolean(session) || Boolean(user && (user.email_confirmed_at || user.confirmed_at));

    res.status(201).json({
      message: emailConfirmed
        ? "สมัครสมาชิกสำเร็จ กรุณาเข้าสู่ระบบ"
        : "สมัครสมาชิกสำเร็จ กรุณาตรวจสอบอีเมลเพื่อยืนยันบัญชีก่อนเข้าสู่ระบบ",
      needEmailConfirm: !emailConfirmed,
    });
  })
);

app.post(
  "/api/login",
  d1Only(d1Login),
  asyncRoute(async (req, res) => {
    const body = req.body || {};
    const email = String(body.email ?? "").trim().toLowerCase();
    const password = String(body.password ?? "");

    if (!email || !password) {
      return res.status(400).json({ error: "กรุณากรอกอีเมลและรหัสผ่าน" });
    }

    const result = await supabaseRequest("/auth/v1/token", {
      method: "POST",
      query: { grant_type: "password" },
      body: { email, password },
    });

    if (!result.ok || !result.data || !result.data.access_token) {
      throw mapAuthError(result, 401, "อีเมลหรือรหัสผ่านไม่ถูกต้อง");
    }

    res.json(await sessionResponse(result.data));
  })
);

app.post(
  "/api/refresh",
  d1Only(d1Refresh),
  asyncRoute(async (req, res) => {
    const body = req.body || {};
    const refreshToken = String(body.refreshToken ?? "");

    if (!refreshToken) {
      return res.status(400).json({ error: "ไม่พบ refresh token" });
    }

    const result = await supabaseRequest("/auth/v1/token", {
      method: "POST",
      query: { grant_type: "refresh_token" },
      body: { refresh_token: refreshToken },
    });

    if (!result.ok || !result.data || !result.data.access_token) {
      return res.status(401).json({ error: "เซสชันหมดอายุ กรุณาเข้าสู่ระบบใหม่" });
    }

    res.json(await sessionResponse(result.data));
  })
);

app.post(
  "/api/logout",
  d1Only(d1Logout),
  asyncRoute(async (req, res) => {
    const token = getBearerToken(req);
    if (token) {
      try {
        await supabaseRequest("/auth/v1/logout", { method: "POST", token });
      } catch {}
    }
    res.status(204).end();
  })
);

app.post(
  "/api/forgot-password",
  d1Only(d1ForgotPassword),
  asyncRoute(async (req, res) => {
    const body = req.body || {};
    const email = String(body.email ?? "").trim().toLowerCase();

    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
      return res.status(400).json({ error: "กรุณากรอกอีเมลให้ถูกต้อง" });
    }

    const redirectTo = getOrigin(req) + "/forgot-password.html";
    const result = await supabaseRequest("/auth/v1/recover", {
      method: "POST",
      query: { redirect_to: redirectTo },
      body: { email },
    });

    if (result.status === 429) {
      return res.status(429).json({ error: "ส่งคำขอถี่เกินไป กรุณาลองใหม่อีกครั้งภายหลัง" });
    }

    res.json({
      message: "ถ้าอีเมลนี้มีบัญชีอยู่ ระบบได้ส่งลิงก์สำหรับตั้งรหัสผ่านใหม่ไปให้แล้ว",
    });
  })
);

app.post(
  "/api/reset-password",
  d1Only(d1ResetPassword),
  asyncRoute(async (req, res) => {
    const token = getBearerToken(req);
    if (!token) {
      return res.status(401).json({ error: "ลิงก์ตั้งรหัสผ่านไม่ถูกต้องหรือหมดอายุ" });
    }

    const body = req.body || {};
    const password = String(body.password ?? "");
    if (password.length < 6) {
      return res.status(400).json({ error: "รหัสผ่านใหม่ต้องมีอย่างน้อย 6 ตัวอักษร" });
    }

    const result = await supabaseRequest("/auth/v1/user", {
      method: "PUT",
      token,
      body: { password },
    });

    if (!result.ok) {
      return res
        .status(400)
        .json({ error: "ตั้งรหัสผ่านใหม่ไม่สำเร็จ ลิงก์อาจหมดอายุ กรุณาขอลิงก์ใหม่" });
    }

    res.json({ message: "ตั้งรหัสผ่านใหม่เรียบร้อยแล้ว กรุณาเข้าสู่ระบบด้วยรหัสผ่านใหม่" });
  })
);

// ---- ข้อมูลส่วนตัว ----

app.get(
  "/api/me",
  d1Only(d1GetMe),
  asyncRoute(async (req, res) => {
    const auth = await requireUser(req, res);
    if (!auth) return;
    const row = await fetchProfileRow(auth.user, auth.token);
    res.json(profileFromRow(row, auth.user));
  })
);

app.put(
  "/api/me",
  d1Only(d1UpdateMe),
  asyncRoute(async (req, res) => {
    const auth = await requireUser(req, res);
    if (!auth) return;

    const body = req.body || {};
    const fields = {};

    if (body.name !== undefined) {
      const name = String(body.name).trim();
      if (name === "") return res.status(400).json({ error: "กรุณากรอกชื่อ" });
      fields.name = name.slice(0, 80);
    }

    if (body.birthDate !== undefined) {
      const birthDate = String(body.birthDate).trim();
      if (birthDate !== "" && !/^\d{4}-\d{2}-\d{2}$/.test(birthDate)) {
        return res.status(400).json({ error: "กรุณากรอกวันเกิดในรูปแบบ ปี-เดือน-วัน" });
      }
      fields.birth_date = birthDate === "" ? null : birthDate;
    }

    if (body.weight !== undefined) {
      const weight =
        body.weight === "" || body.weight === null ? null : Number(body.weight);
      if (weight !== null && (!Number.isFinite(weight) || weight <= 0 || weight > 500)) {
        return res.status(400).json({ error: "น้ำหนักต้องอยู่ระหว่าง 1-500 กิโลกรัม" });
      }
      fields.weight = weight;
    }

    if (body.height !== undefined) {
      const height =
        body.height === "" || body.height === null ? null : Number(body.height);
      if (height !== null && (!Number.isFinite(height) || height < 30 || height > 300)) {
        return res.status(400).json({ error: "ส่วนสูงต้องอยู่ระหว่าง 30-300 เซนติเมตร" });
      }
      fields.height = height;
    }

    if (body.goal !== undefined) {
      fields.goal = String(body.goal).trim().slice(0, 120);
    }

    const existing = await fetchProfileRow(auth.user, auth.token);

    if (Object.keys(fields).length === 0) {
      return res.json(profileFromRow(existing, auth.user));
    }

    let updated = existing;
    if (existing) {
      const result = await supabaseRequest("/rest/v1/profiles", {
        method: "PATCH",
        token: auth.token,
        query: { id: "eq." + auth.user.id },
        headers: { Prefer: "return=representation" },
        body: fields,
      });
      if (!result.ok) throw httpError(502, "บันทึกข้อมูลส่วนตัวไม่สำเร็จ");
      updated = Array.isArray(result.data) ? result.data[0] : updated;
    } else {
      const result = await supabaseRequest("/rest/v1/profiles", {
        method: "POST",
        token: auth.token,
        headers: { Prefer: "return=representation" },
        body: { id: auth.user.id, ...fields },
      });
      if (!result.ok) throw httpError(502, "บันทึกข้อมูลส่วนตัวไม่สำเร็จ");
      updated = Array.isArray(result.data) ? result.data[0] : updated;
    }

    res.json(profileFromRow(updated, auth.user));
  })
);

// ---- ประวัติการออกกำลังกาย ----

app.get(
  "/api/exercises",
  d1Only(d1GetExercises),
  asyncRoute(async (req, res) => {
    const auth = await requireUser(req, res);
    if (!auth) return;

    const type = String(req.query.type ?? "").trim();
    if (type !== "" && !EXERCISE_TYPES.has(type)) {
      return res.status(400).json({ error: "ประเภทกิจกรรมไม่ถูกต้อง" });
    }

    const query = {
      select: "id,type,date,minutes,distance_km,steps,note,route,created_at",
      user_id: "eq." + auth.user.id,
      order: "date.desc,created_at.desc",
    };
    if (type !== "") query.type = "eq." + type;

    const result = await supabaseRequest("/rest/v1/exercises", {
      token: auth.token,
      query,
    });

    if (!result.ok) {
      if (isMissingTableResult(result)) {
        throw httpError(
          503,
          "ยังไม่ได้สร้างตาราง exercises ใน Supabase — กรุณารันไฟล์ database/supabase.sql ใน Supabase SQL Editor"
        );
      }
      throw httpError(502, "โหลดประวัติการออกกำลังกายไม่สำเร็จ");
    }
    const rows = Array.isArray(result.data) ? result.data : [];
    res.json(rows.map(exerciseFromRow));
  })
);

app.post(
  "/api/exercises",
  d1Only(d1PostExercises),
  asyncRoute(async (req, res) => {
    const auth = await requireUser(req, res);
    if (!auth) return;

    const body = req.body || {};

    const type = String(body.type ?? "").trim();
    if (!EXERCISE_TYPES.has(type)) {
      return res.status(400).json({ error: "กรุณาเลือกประเภทกิจกรรม" });
    }

    const date = String(body.date ?? "").trim();
    if (!/^\d{4}-\d{2}-\d{2}$/.test(date) || Number.isNaN(Date.parse(date))) {
      return res.status(400).json({ error: "กรุณากรอกวันที่ให้ถูกต้อง" });
    }

    const minutes = Number(body.minutes);
    if (!Number.isFinite(minutes) || minutes < 1 || minutes > 1440) {
      return res.status(400).json({ error: "กรุณากรอกเวลาเป็นนาที (1-1440)" });
    }

    let distanceKm = null;
    if (body.distanceKm !== undefined && body.distanceKm !== null && body.distanceKm !== "") {
      distanceKm = Number(body.distanceKm);
      if (!Number.isFinite(distanceKm) || distanceKm < 0 || distanceKm > 1000) {
        return res.status(400).json({ error: "ระยะทางต้องเป็นตัวเลขตั้งแต่ 0 ขึ้นไป" });
      }
    }

    let steps = null;
    if (body.steps !== undefined && body.steps !== null && body.steps !== "") {
      steps = Number(body.steps);
      if (!Number.isInteger(steps) || steps < 0 || steps > 1000000) {
        return res.status(400).json({ error: "จำนวนก้าวต้องเป็นจำนวนเต็มตั้งแต่ 0 ขึ้นไป" });
      }
    }

    let route = null;
    if (body.route !== undefined && body.route !== null) {
      if (!Array.isArray(body.route)) {
        return res.status(400).json({ error: "ข้อมูลเส้นทางไม่ถูกต้อง" });
      }
      if (body.route.length > 5000) {
        return res.status(400).json({ error: "ข้อมูลเส้นทางยาวเกินไป" });
      }
      if (body.route.length > 0) {
        const points = [];
        for (const pair of body.route) {
          if (!Array.isArray(pair) || pair.length !== 2) {
            return res.status(400).json({ error: "ข้อมูลเส้นทางไม่ถูกต้อง" });
          }
          const lat = Number(pair[0]);
          const lon = Number(pair[1]);
          if (
            !Number.isFinite(lat) ||
            lat < -90 ||
            lat > 90 ||
            !Number.isFinite(lon) ||
            lon < -180 ||
            lon > 180
          ) {
            return res.status(400).json({ error: "พิกัดในเส้นทางไม่ถูกต้อง" });
          }
          points.push([Math.round(lat * 1000000) / 1000000, Math.round(lon * 1000000) / 1000000]);
        }
        route = points;
      }
    }

    const result = await supabaseRequest("/rest/v1/exercises", {
      method: "POST",
      token: auth.token,
      headers: { Prefer: "return=representation" },
      body: {
        user_id: auth.user.id,
        type,
        date,
        minutes: Math.round(minutes),
        distance_km: distanceKm,
        steps,
        note: String(body.note ?? "").trim().slice(0, 200),
        route,
      },
    });

    if (!result.ok) {
      if (isMissingTableResult(result)) {
        throw httpError(
          503,
          "ยังไม่ได้สร้างตาราง exercises ใน Supabase — กรุณารันไฟล์ database/supabase.sql ใน Supabase SQL Editor"
        );
      }
      throw httpError(502, "บันทึกประวัติการออกกำลังกายไม่สำเร็จ");
    }
    const row = Array.isArray(result.data) ? result.data[0] : null;
    if (!row) throw httpError(502, "บันทึกประวัติการออกกำลังกายไม่สำเร็จ");
    res.status(201).json(exerciseFromRow(row));
  })
);

app.delete(
  "/api/exercises/:id",
  d1Only(d1DeleteExercise),
  asyncRoute(async (req, res) => {
    const auth = await requireUser(req, res);
    if (!auth) return;

    const id = String(req.params.id ?? "").trim();
    if (!/^\d+$/.test(id)) {
      return res.status(400).json({ error: "รหัสประวัติไม่ถูกต้อง" });
    }

    const result = await supabaseRequest("/rest/v1/exercises", {
      method: "DELETE",
      token: auth.token,
      query: { id: "eq." + id, user_id: "eq." + auth.user.id },
      headers: { Prefer: "return=representation" },
    });

    if (!result.ok) throw httpError(502, "ลบประวัติการออกกำลังกายไม่สำเร็จ");

    const rows = Array.isArray(result.data) ? result.data : [];
    if (rows.length === 0) {
      return res.status(404).json({ error: "ไม่พบประวัติการออกกำลังกายนี้" });
    }

    res.status(204).end();
  })
);

// ---- รายการกิจกรรมของฉัน (activity checklist) ----

async function resolveSupabaseActivityOwner(req, res) {
  const token = getBearerToken(req);
  if (token) {
    const userResult = await supabaseRequest("/auth/v1/user", { token });
    if (userResult.ok && userResult.data && userResult.data.id) {
      return { kind: "user", userId: userResult.data.id, token, headers: {} };
    }
  }
  const guestId = getGuestId(req);
  if (guestId) {
    const config = supabaseConfig();
    return {
      kind: "guest",
      guestId,
      token: config ? config.anonKey : "",
      headers: { "x-guest-id": guestId },
    };
  }
  res.status(401).json({ error: "กรุณาเข้าสู่ระบบหรือระบุรหัสอุปกรณ์ก่อน" });
  return null;
}

function supabaseActivityRow(row) {
  return { id: row.id, title: row.title, createdAt: row.created_at || "" };
}

app.get(
  "/api/activities",
  d1Only(d1GetActivities),
  asyncRoute(async (req, res) => {
    const owner = await resolveSupabaseActivityOwner(req, res);
    if (!owner) return;

    const query = { select: "id,title,created_at", order: "id.asc" };
    if (owner.kind === "user") {
      query.user_id = "eq." + owner.userId;
    } else {
      query.user_id = "is.null";
      query.guest_id = "eq." + owner.guestId;
    }

    const result = await supabaseRequest("/rest/v1/activities", {
      token: owner.token,
      headers: owner.headers,
      query,
    });
    if (!result.ok) {
      if (isMissingTableResult(result)) {
        throw httpError(
          503,
          "ยังไม่ได้สร้างตาราง activities ใน Supabase — กรุณารันไฟล์ database/supabase.sql ใน Supabase SQL Editor"
        );
      }
      throw httpError(502, "โหลดรายการกิจกรรมไม่สำเร็จ");
    }
    const rows = Array.isArray(result.data) ? result.data : [];
    res.json(rows.map(supabaseActivityRow));
  })
);

app.post(
  "/api/activities",
  d1Only(d1PostActivity),
  asyncRoute(async (req, res) => {
    const owner = await resolveSupabaseActivityOwner(req, res);
    if (!owner) return;

    const title = String((req.body || {}).title ?? "").trim();
    if (title === "") {
      return res.status(400).json({ error: "กรุณาพิมพ์ชื่อกิจกรรม" });
    }
    if (title.length > 120) {
      return res.status(400).json({ error: "ชื่อกิจกรรมยาวเกินไป (ไม่เกิน 120 ตัวอักษร)" });
    }

    const insertBody =
      owner.kind === "user"
        ? { user_id: owner.userId, title }
        : { guest_id: owner.guestId, title };

    const result = await supabaseRequest("/rest/v1/activities", {
      method: "POST",
      token: owner.token,
      headers: { ...owner.headers, Prefer: "return=representation" },
      body: insertBody,
    });
    if (!result.ok) {
      if (isMissingTableResult(result)) {
        throw httpError(
          503,
          "ยังไม่ได้สร้างตาราง activities ใน Supabase — กรุณารันไฟล์ database/supabase.sql ใน Supabase SQL Editor"
        );
      }
      throw httpError(502, "บันทึกกิจกรรมไม่สำเร็จ");
    }
    const row = Array.isArray(result.data) ? result.data[0] : null;
    if (!row) throw httpError(502, "บันทึกกิจกรรมไม่สำเร็จ");
    res.status(201).json(supabaseActivityRow(row));
  })
);

app.delete(
  "/api/activities/:id",
  d1Only(d1DeleteActivity),
  asyncRoute(async (req, res) => {
    const owner = await resolveSupabaseActivityOwner(req, res);
    if (!owner) return;

    const id = String(req.params.id ?? "").trim();
    if (!/^\d+$/.test(id)) {
      return res.status(400).json({ error: "รหัสกิจกรรมไม่ถูกต้อง" });
    }

    const query = { id: "eq." + id };
    if (owner.kind === "user") {
      query.user_id = "eq." + owner.userId;
    } else {
      query.user_id = "is.null";
      query.guest_id = "eq." + owner.guestId;
    }

    const result = await supabaseRequest("/rest/v1/activities", {
      method: "DELETE",
      token: owner.token,
      headers: { ...owner.headers, Prefer: "return=representation" },
      query,
    });
    if (!result.ok) {
      if (isMissingTableResult(result)) {
        throw httpError(
          503,
          "ยังไม่ได้สร้างตาราง activities ใน Supabase — กรุณารันไฟล์ database/supabase.sql ใน Supabase SQL Editor"
        );
      }
      throw httpError(502, "ลบกิจกรรมไม่สำเร็จ");
    }
    const rows = Array.isArray(result.data) ? result.data : [];
    if (rows.length === 0) {
      return res.status(404).json({ error: "ไม่พบกิจกรรมนี้" });
    }
    res.status(204).end();
  })
);

// ---- เริ่มเซิร์ฟเวอร์ ----

createServer(app).listen(8080);
export default httpServerHandler({ port: 8080 });
