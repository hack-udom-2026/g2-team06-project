import express from "express";
import { createServer } from "node:http";
import { httpServerHandler } from "cloudflare:node";
import { createHash, randomUUID } from "node:crypto";

const app = express();
app.use(express.json());

// ---- ข้อมูลบัญชีและการออกกำลังกาย (เก็บในรายการธรรมดา ยังไม่ใช้ D1) ----

const users = [];
const sessions = new Map();
const exercises = [];
const EXERCISE_TYPES = new Set(["walk", "run", "cycle", "fitness", "swim", "aerobics", "other"]);

function hashPassword(password, salt) {
  return createHash("sha256").update(salt + password).digest("hex");
}

function publicUser(user) {
  return {
    username: user.username,
    name: user.name,
    birthDate: user.birthDate,
    weight: user.weight,
    height: user.height,
    goal: user.goal,
    createdAt: user.createdAt,
  };
}

function publicExercise(exercise) {
  return {
    id: exercise.id,
    type: exercise.type,
    date: exercise.date,
    minutes: exercise.minutes,
    distanceKm: exercise.distanceKm,
    steps: exercise.steps,
    note: exercise.note,
    createdAt: exercise.createdAt,
  };
}

function getToken(req) {
  const header = req.headers.authorization || "";
  return header.startsWith("Bearer ") ? header.slice(7).trim() : "";
}

function getCurrentUser(req) {
  const token = getToken(req);
  const username = token ? sessions.get(token) : "";
  if (!username) return null;
  return users.find((user) => user.username === username) || null;
}

// ---- สมัครสมาชิก / เข้าสู่ระบบ / ออกจากระบบ / ลืมรหัสผ่าน ----

app.post("/api/register", (req, res) => {
  const body = req.body || {};
  const username = String(body.username ?? "").trim();
  const password = String(body.password ?? "");
  const name = String(body.name ?? "").trim();

  if (!/^[A-Za-z0-9_.-]{3,30}$/.test(username)) {
    return res.status(400).json({
      error: "ชื่อผู้ใช้ต้องเป็นอังกฤษหรือตัวเลข 3-30 ตัว และไม่มีเว้นวรรค",
    });
  }
  if (password.length < 4) {
    return res.status(400).json({ error: "รหัสผ่านต้องมีอย่างน้อย 4 ตัวอักษร" });
  }
  if (users.some((user) => user.username === username)) {
    return res.status(409).json({ error: "ชื่อผู้ใช้นี้ถูกใช้แล้ว" });
  }

  const salt = randomUUID();
  const user = {
    username,
    name: name || username,
    birthDate: "",
    weight: null,
    height: null,
    goal: "",
    salt,
    passwordHash: hashPassword(password, salt),
    createdAt: new Date().toISOString(),
  };
  users.push(user);
  res.status(201).json(publicUser(user));
});

app.post("/api/login", (req, res) => {
  const body = req.body || {};
  const username = String(body.username ?? "").trim();
  const password = String(body.password ?? "");
  const user = users.find((item) => item.username === username);

  if (!user || user.passwordHash !== hashPassword(password, user.salt)) {
    return res.status(401).json({ error: "ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง" });
  }

  const token = randomUUID();
  sessions.set(token, user.username);
  res.json({ token, user: publicUser(user) });
});

app.post("/api/logout", (req, res) => {
  const token = getToken(req);
  if (token) sessions.delete(token);
  res.status(204).end();
});

app.post("/api/forgot-password", (req, res) => {
  const body = req.body || {};
  const username = String(body.username ?? "").trim();
  const newPassword = String(body.newPassword ?? "");

  if (username === "") {
    return res.status(400).json({ error: "กรุณากรอกชื่อผู้ใช้" });
  }
  if (newPassword.length < 4) {
    return res.status(400).json({ error: "รหัสผ่านใหม่ต้องมีอย่างน้อย 4 ตัวอักษร" });
  }

  const user = users.find((item) => item.username === username);
  if (!user) {
    return res.status(404).json({ error: "ไม่พบชื่อผู้ใช้นี้" });
  }

  user.salt = randomUUID();
  user.passwordHash = hashPassword(newPassword, user.salt);
  for (const [token, name] of sessions) {
    if (name === user.username) sessions.delete(token);
  }
  res.json({ message: "ตั้งรหัสผ่านใหม่เรียบร้อยแล้ว" });
});

// ---- ข้อมูลส่วนตัว ----

app.get("/api/me", (req, res) => {
  const user = getCurrentUser(req);
  if (!user) return res.status(401).json({ error: "กรุณาเข้าสู่ระบบก่อน" });
  res.json(publicUser(user));
});

app.put("/api/me", (req, res) => {
  const user = getCurrentUser(req);
  if (!user) return res.status(401).json({ error: "กรุณาเข้าสู่ระบบก่อน" });
  const body = req.body || {};

  if (body.name !== undefined) {
    const name = String(body.name).trim();
    if (name === "") return res.status(400).json({ error: "กรุณากรอกชื่อ" });
    user.name = name.slice(0, 80);
  }

  if (body.birthDate !== undefined) {
    const birthDate = String(body.birthDate).trim();
    if (birthDate !== "" && !/^\d{4}-\d{2}-\d{2}$/.test(birthDate)) {
      return res.status(400).json({ error: "กรุณากรอกวันเกิดในรูปแบบ ปี-เดือน-วัน" });
    }
    user.birthDate = birthDate;
  }

  if (body.weight !== undefined) {
    const weight =
      body.weight === "" || body.weight === null ? null : Number(body.weight);
    if (weight !== null && (!Number.isFinite(weight) || weight <= 0 || weight > 500)) {
      return res.status(400).json({ error: "น้ำหนักต้องอยู่ระหว่าง 1-500 กิโลกรัม" });
    }
    user.weight = weight;
  }

  if (body.height !== undefined) {
    const height =
      body.height === "" || body.height === null ? null : Number(body.height);
    if (height !== null && (!Number.isFinite(height) || height < 30 || height > 300)) {
      return res.status(400).json({ error: "ส่วนสูงต้องอยู่ระหว่าง 30-300 เซนติเมตร" });
    }
    user.height = height;
  }

  if (body.goal !== undefined) {
    user.goal = String(body.goal).trim().slice(0, 120);
  }

  res.json(publicUser(user));
});

// ---- ประวัติการออกกำลังกาย ----

app.get("/api/exercises", (req, res) => {
  const user = getCurrentUser(req);
  if (!user) return res.status(401).json({ error: "กรุณาเข้าสู่ระบบก่อน" });

  const type = String(req.query.type ?? "").trim();
  const list = exercises
    .filter((exercise) => exercise.username === user.username)
    .filter((exercise) => type === "" || exercise.type === type)
    .sort((a, b) => (b.date + b.createdAt).localeCompare(a.date + a.createdAt))
    .map(publicExercise);

  res.json(list);
});

app.post("/api/exercises", (req, res) => {
  const user = getCurrentUser(req);
  if (!user) return res.status(401).json({ error: "กรุณาเข้าสู่ระบบก่อน" });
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

  const exercise = {
    id: randomUUID(),
    username: user.username,
    type,
    date,
    minutes: Math.round(minutes),
    distanceKm,
    steps,
    note: String(body.note ?? "").trim().slice(0, 200),
    createdAt: new Date().toISOString(),
  };
  exercises.push(exercise);
  res.status(201).json(publicExercise(exercise));
});

// ---- เริ่มเซิร์ฟเวอร์ ----

createServer(app).listen(8080);
export default httpServerHandler({ port: 8080 });
