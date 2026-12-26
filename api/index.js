import express from "express";
import { createServer } from "node:http";
import { httpServerHandler } from "cloudflare:node";
import { env } from "cloudflare:workers";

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
    createdAt: row.created_at,
  };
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
  asyncRoute(async (req, res) => {
    const auth = await requireUser(req, res);
    if (!auth) return;
    const row = await fetchProfileRow(auth.user, auth.token);
    res.json(profileFromRow(row, auth.user));
  })
);

app.put(
  "/api/me",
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
  asyncRoute(async (req, res) => {
    const auth = await requireUser(req, res);
    if (!auth) return;

    const type = String(req.query.type ?? "").trim();
    if (type !== "" && !EXERCISE_TYPES.has(type)) {
      return res.status(400).json({ error: "ประเภทกิจกรรมไม่ถูกต้อง" });
    }

    const query = {
      select: "id,type,date,minutes,distance_km,steps,note,created_at",
      user_id: "eq." + auth.user.id,
      order: "date.desc,created_at.desc",
    };
    if (type !== "") query.type = "eq." + type;

    const result = await supabaseRequest("/rest/v1/exercises", {
      token: auth.token,
      query,
    });

    if (!result.ok) throw httpError(502, "โหลดประวัติการออกกำลังกายไม่สำเร็จ");
    const rows = Array.isArray(result.data) ? result.data : [];
    res.json(rows.map(exerciseFromRow));
  })
);

app.post(
  "/api/exercises",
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
      },
    });

    if (!result.ok) throw httpError(502, "บันทึกประวัติการออกกำลังกายไม่สำเร็จ");
    const row = Array.isArray(result.data) ? result.data[0] : null;
    if (!row) throw httpError(502, "บันทึกประวัติการออกกำลังกายไม่สำเร็จ");
    res.status(201).json(exerciseFromRow(row));
  })
);

// ---- เริ่มเซิร์ฟเวอร์ ----

createServer(app).listen(8080);
export default httpServerHandler({ port: 8080 });
