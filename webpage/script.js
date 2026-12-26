// JavaScript: สิ่งที่เกิดขึ้นตอนกด

const AUTH_TOKEN_KEY = "yala_active_token";
const AUTH_REFRESH_KEY = "yala_active_refresh";
const AUTH_EXPIRES_KEY = "yala_active_expires";

// ---- ตัวช่วยเรียก API และจัดการเซสชันผู้ใช้ (ไม่เก็บรหัสลับใด ๆ ในไฟล์ฝั่งผู้ใช้) ----

function setAuthMessage(element, text, isError) {
  element.textContent = text;
  element.classList.toggle("error", isError === true);
  element.classList.toggle("success", isError !== true);
}

function authTokens() {
  return {
    token: localStorage.getItem(AUTH_TOKEN_KEY) || "",
    refreshToken: localStorage.getItem(AUTH_REFRESH_KEY) || "",
    expiresAt: Number(localStorage.getItem(AUTH_EXPIRES_KEY) || 0),
  };
}

function storeAuthSession(data) {
  if (data.token) localStorage.setItem(AUTH_TOKEN_KEY, data.token);
  if (data.refreshToken) localStorage.setItem(AUTH_REFRESH_KEY, data.refreshToken);
  if (data.expiresAt) localStorage.setItem(AUTH_EXPIRES_KEY, String(data.expiresAt));
}

function clearAuthSession() {
  localStorage.removeItem(AUTH_TOKEN_KEY);
  localStorage.removeItem(AUTH_REFRESH_KEY);
  localStorage.removeItem(AUTH_EXPIRES_KEY);
}

let refreshInFlight = null;

async function tryRefreshToken() {
  if (refreshInFlight) return refreshInFlight;
  const { refreshToken } = authTokens();
  if (!refreshToken) return false;

  refreshInFlight = fetch("/api/refresh", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ refreshToken }),
  })
    .then(async (response) => {
      if (!response.ok) return false;
      const data = await response.json();
      if (!data || !data.token) return false;
      storeAuthSession(data);
      return true;
    })
    .catch(() => false)
    .finally(() => {
      refreshInFlight = null;
    });

  return refreshInFlight;
}

async function apiRequest(path, options = {}) {
  const useStoredAuth = options.auth !== false;
  const explicitToken = options.token || "";

  async function requestOnce() {
    const headers = { "Content-Type": "application/json" };
    const token = explicitToken || (useStoredAuth ? authTokens().token : "");
    if (token) headers.Authorization = "Bearer " + token;

    const response = await fetch("/api/" + path, {
      method: options.method || "GET",
      headers,
      body: options.body !== undefined ? JSON.stringify(options.body) : undefined,
    });

    let data = null;
    if (response.status !== 204) {
      try {
        data = await response.json();
      } catch {
        data = null;
      }
    }

    return { response, data };
  }

  if (useStoredAuth) {
    const tokens = authTokens();
    if (tokens.refreshToken && tokens.expiresAt && Date.now() > tokens.expiresAt - 30000) {
      await tryRefreshToken();
    }
  }

  let result = await requestOnce();

  if (result.response.status === 401 && useStoredAuth && !explicitToken) {
    const refreshed = await tryRefreshToken();
    if (refreshed) result = await requestOnce();
  }

  if (!result.response.ok) {
    const error = new Error(
      result.data && result.data.error
        ? result.data.error
        : "เกิดข้อผิดพลาด ลองใหม่อีกครั้ง"
    );
    error.status = result.response.status;
    throw error;
  }

  return result.data;
}

// ---- หน้าแรก: เพิ่มกิจกรรม ----

const input = document.querySelector("#activity-input");
const addButton = document.querySelector("#add-button");
const list = document.querySelector("#activity-list");
const emptyMessage = document.querySelector("#empty-message");

let count = 0;

if (addButton) {
  addButton.addEventListener("click", () => {
    const title = input.value.trim();
    if (title === "") return;

    count = count + 1;

    const li = document.createElement("li");
    li.textContent = count + ". " + title;

    const deleteButton = document.createElement("button");
    deleteButton.className = "delete-button";
    deleteButton.textContent = "✕ ลบ";
    deleteButton.addEventListener("click", () => {
      li.remove();
      if (list.children.length === 0) emptyMessage.hidden = false;
    });

    li.appendChild(deleteButton);
    list.appendChild(li);

    input.value = "";
    input.focus();
    emptyMessage.hidden = true;
  });
}

// ---- หน้าสถานที่: ค้นหาและตัวกรอง ----

const searchInput = document.querySelector("#search-input");
const chips = document.querySelectorAll(".chip");
const sections = document.querySelectorAll(".category");
const noResult = document.querySelector("#no-result");

let activeFilter = "all";

function applyFilters() {
  const keyword = searchInput.value.trim();
  let found = 0;

  sections.forEach((section) => {
    const categoryMatch =
      activeFilter === "all" || section.dataset.category === activeFilter;

    let visibleInSection = 0;

    const title = section.querySelector(".category-title");
    const titleText = title ? title.textContent.toLowerCase() : "";
    const titleMatch = keyword !== "" && titleText.includes(keyword.toLowerCase());

    section.querySelectorAll(".card").forEach((card) => {
      const cardText = card.textContent.toLowerCase();
      const cardMatch = keyword === "" || cardText.includes(keyword.toLowerCase());
      const show = categoryMatch && (cardMatch || titleMatch);
      card.hidden = !show;
      if (show) visibleInSection = visibleInSection + 1;
    });

    section.hidden = visibleInSection === 0;
    found = found + visibleInSection;
  });

  noResult.hidden = found !== 0;
}

if (searchInput) {
  searchInput.addEventListener("input", applyFilters);

  chips.forEach((chip) => {
    chip.addEventListener("click", () => {
      chips.forEach((chipInLoop) => chipInLoop.classList.remove("active"));
      chip.classList.add("active");
      activeFilter = chip.dataset.filter;
      applyFilters();
    });
  });
}

// ---- ทุกหน้า: ปุ่มกลับขึ้นด้านบน ----

const topButton = document.querySelector("#top-button");

if (topButton) {
  topButton.addEventListener("click", () => {
    window.scrollTo({ top: 0, behavior: "smooth" });
  });
}

// ---- หน้าแรก: ข้อความสร้างแรงบันดาลใจสลับหมุน ----

const quote = document.querySelector("#quote");

if (quote) {
  const quotes = [
    "ร่างกายที่แข็งแรง เริ่มต้นจากการตัดสินใจของวันนี้",
    "ก้าวเล็กๆ ทุกวัน คือกำลังใหญ่ในอนาคต",
    "เหงื่อของวันนี้ คือรอยยิ้มของวันพรุ่งนี้",
    "อย่ารอให้มีเวลา จงทำให้มันมีเวลา",
    "สุขภาพดีไม่มีทางลัด แต่มีทางของคุณอยู่ที่นี่",
  ];

  let quoteIndex = 0;

  setInterval(() => {
    quote.classList.add("fade");
    setTimeout(() => {
      quoteIndex = (quoteIndex + 1) % quotes.length;
      quote.textContent = '"' + quotes[quoteIndex] + '"';
      quote.classList.remove("fade");
    }, 400);
  }, 5000);
}

// ---- หน้าบัญชี: เข้าสู่ระบบ ตรวจสอบสถานะ และประวัติการออกกำลังกาย ----

const loginForm = document.querySelector("#login-form");

if (loginForm) {
  const SPORT_LABELS = {
    walk: "🚶 เดิน",
    run: "🏃 วิ่ง",
    cycle: "🚴 ปั่นจักรยาน",
    fitness: "🏋️ ฟิตเนส",
    swim: "🏊 ว่ายน้ำ",
    aerobics: "💃 เต้นแอโรบิก",
    other: "🤸 อื่น ๆ",
  };

  const authSection = document.querySelector("#auth-section");
  const accountSection = document.querySelector("#account-section");
  const loginMessage = document.querySelector("#login-message");
  const profileForm = document.querySelector("#profile-form");
  const profileMessage = document.querySelector("#profile-message");
  const exerciseForm = document.querySelector("#exercise-form");
  const exerciseMessage = document.querySelector("#exercise-message");
  const welcomeName = document.querySelector("#welcome-name");
  const accountEmail = document.querySelector("#account-email");
  const logoutButton = document.querySelector("#logout-button");
  const profileName = document.querySelector("#profile-name");
  const profileBirthdate = document.querySelector("#profile-birthdate");
  const profileWeight = document.querySelector("#profile-weight");
  const profileHeight = document.querySelector("#profile-height");
  const profileGoal = document.querySelector("#profile-goal");
  const exerciseType = document.querySelector("#exercise-type");
  const exerciseDate = document.querySelector("#exercise-date");
  const exerciseMinutes = document.querySelector("#exercise-minutes");
  const exerciseDistance = document.querySelector("#exercise-distance");
  const exerciseSteps = document.querySelector("#exercise-steps");
  const exerciseNote = document.querySelector("#exercise-note");
  const walkTotalSessions = document.querySelector("#walk-total-sessions");
  const walkTotalSteps = document.querySelector("#walk-total-steps");
  const walkTotalKm = document.querySelector("#walk-total-km");
  const walkTotalMinutes = document.querySelector("#walk-total-minutes");
  const walkHistory = document.querySelector("#walk-history");
  const walkEmpty = document.querySelector("#walk-empty");
  const exerciseHistory = document.querySelector("#exercise-history");
  const exerciseEmpty = document.querySelector("#exercise-empty");

  function showAuthSection() {
    authSection.hidden = false;
    accountSection.hidden = true;
  }

  function handleAuthError(error, messageElement) {
    if (error.status === 401) {
      clearAuthSession();
      showAuthSection();
      setAuthMessage(loginMessage, "เซสชันหมดอายุ กรุณาเข้าสู่ระบบอีกครั้ง", true);
    } else {
      setAuthMessage(messageElement, error.message, true);
    }
  }

  function formatDate(dateText) {
    const date = new Date(dateText + "T00:00:00");
    if (Number.isNaN(date.getTime())) return dateText;
    return date.toLocaleDateString("th-TH", {
      day: "numeric",
      month: "long",
      year: "numeric",
    });
  }

  function formatNumber(value, fractionDigits) {
    return Number(value || 0).toLocaleString("th-TH", {
      maximumFractionDigits: fractionDigits || 0,
    });
  }

  function fillProfile(user) {
    welcomeName.textContent = user.name || user.email;
    accountEmail.textContent = user.email || "";
    profileName.value = user.name || "";
    profileBirthdate.value = user.birthDate || "";
    profileWeight.value =
      user.weight === null || user.weight === undefined ? "" : user.weight;
    profileHeight.value =
      user.height === null || user.height === undefined ? "" : user.height;
    profileGoal.value = user.goal || "";
  }

  function renderWalkStats(allExercises) {
    const walks = allExercises.filter((exercise) => exercise.type === "walk");
    let totalSteps = 0;
    let totalKm = 0;
    let totalMinutes = 0;
    const byDate = new Map();

    walks.forEach((walk) => {
      const walkSteps = walk.steps || 0;
      const walkKm = walk.distanceKm || 0;
      totalSteps += walkSteps;
      totalKm += walkKm;
      totalMinutes += walk.minutes || 0;

      const day = byDate.get(walk.date) || {
        date: walk.date,
        sessions: 0,
        steps: 0,
        km: 0,
        minutes: 0,
      };
      day.sessions += 1;
      day.steps += walkSteps;
      day.km += walkKm;
      day.minutes += walk.minutes || 0;
      byDate.set(walk.date, day);
    });

    walkTotalSessions.textContent = formatNumber(walks.length);
    walkTotalSteps.textContent = formatNumber(totalSteps);
    walkTotalKm.textContent = formatNumber(totalKm, 2);
    walkTotalMinutes.textContent = formatNumber(totalMinutes);

    const days = [...byDate.values()].sort((a, b) => b.date.localeCompare(a.date));
    walkHistory.innerHTML = "";

    days.forEach((day) => {
      const item = document.createElement("li");

      const date = document.createElement("span");
      date.className = "history-date";
      date.textContent = "📅 " + formatDate(day.date);

      const sessions = document.createElement("span");
      sessions.className = "history-meta";
      sessions.textContent = day.sessions + " ครั้ง";

      const steps = document.createElement("span");
      steps.className = "history-meta";
      steps.textContent = "👣 " + formatNumber(day.steps) + " ก้าว";

      const km = document.createElement("span");
      km.className = "history-meta";
      km.textContent = "📏 " + formatNumber(day.km, 2) + " กม.";

      const minutes = document.createElement("span");
      minutes.className = "history-meta";
      minutes.textContent = "⏱️ " + formatNumber(day.minutes) + " นาที";

      item.append(date, sessions, steps, km, minutes);
      walkHistory.appendChild(item);
    });

    walkEmpty.hidden = days.length > 0;
  }

  function renderExerciseHistory(allExercises) {
    exerciseHistory.innerHTML = "";

    allExercises.forEach((exercise) => {
      const item = document.createElement("li");

      const date = document.createElement("span");
      date.className = "history-date";
      date.textContent = "📅 " + formatDate(exercise.date);

      const type = document.createElement("span");
      type.className = "history-meta";
      type.textContent = SPORT_LABELS[exercise.type] || exercise.type;

      const minutes = document.createElement("span");
      minutes.className = "history-meta";
      minutes.textContent = "⏱️ " + formatNumber(exercise.minutes) + " นาที";

      item.append(date, type, minutes);

      if (exercise.distanceKm !== null && exercise.distanceKm !== undefined) {
        const distance = document.createElement("span");
        distance.className = "history-meta";
        distance.textContent = "📏 " + formatNumber(exercise.distanceKm, 2) + " กม.";
        item.appendChild(distance);
      }

      if (exercise.steps !== null && exercise.steps !== undefined) {
        const steps = document.createElement("span");
        steps.className = "history-meta";
        steps.textContent = "👣 " + formatNumber(exercise.steps) + " ก้าว";
        item.appendChild(steps);
      }

      if (exercise.note) {
        const note = document.createElement("span");
        note.className = "history-note";
        note.textContent = "📝 " + exercise.note;
        item.appendChild(note);
      }

      exerciseHistory.appendChild(item);
    });

    exerciseEmpty.hidden = allExercises.length > 0;
  }

  async function loadAccount() {
    try {
      const [user, exercises] = await Promise.all([
        apiRequest("me"),
        apiRequest("exercises"),
      ]);
      fillProfile(user);
      renderWalkStats(exercises);
      renderExerciseHistory(exercises);
      authSection.hidden = true;
      accountSection.hidden = false;
    } catch (error) {
      showAuthSection();
      if (error.status === 401) {
        clearAuthSession();
        setAuthMessage(loginMessage, "กรุณาเข้าสู่ระบบอีกครั้ง", true);
      } else {
        setAuthMessage(loginMessage, error.message, true);
      }
    }
  }

  loginForm.addEventListener("submit", async (event) => {
    event.preventDefault();
    const email = document.querySelector("#login-email").value.trim();
    const password = document.querySelector("#login-password").value;

    try {
      const data = await apiRequest("login", {
        method: "POST",
        auth: false,
        body: { email, password },
      });
      storeAuthSession(data);
      loginForm.reset();
      setAuthMessage(loginMessage, "", false);
      await loadAccount();
    } catch (error) {
      setAuthMessage(loginMessage, error.message, true);
    }
  });

  profileForm.addEventListener("submit", async (event) => {
    event.preventDefault();

    try {
      const user = await apiRequest("me", {
        method: "PUT",
        body: {
          name: profileName.value.trim(),
          birthDate: profileBirthdate.value,
          weight: profileWeight.value,
          height: profileHeight.value,
          goal: profileGoal.value.trim(),
        },
      });
      fillProfile(user);
      setAuthMessage(profileMessage, "บันทึกข้อมูลส่วนตัวเรียบร้อยแล้ว", false);
    } catch (error) {
      handleAuthError(error, profileMessage);
    }
  });

  exerciseForm.addEventListener("submit", async (event) => {
    event.preventDefault();

    try {
      await apiRequest("exercises", {
        method: "POST",
        body: {
          type: exerciseType.value,
          date: exerciseDate.value,
          minutes: exerciseMinutes.value,
          distanceKm: exerciseDistance.value,
          steps: exerciseSteps.value,
          note: exerciseNote.value.trim(),
        },
      });
      exerciseMinutes.value = "";
      exerciseDistance.value = "";
      exerciseSteps.value = "";
      exerciseNote.value = "";
      setAuthMessage(exerciseMessage, "บันทึกประวัติการออกกำลังกายเรียบร้อยแล้ว", false);
      const exercises = await apiRequest("exercises");
      renderWalkStats(exercises);
      renderExerciseHistory(exercises);
    } catch (error) {
      handleAuthError(error, exerciseMessage);
    }
  });

  logoutButton.addEventListener("click", async () => {
    try {
      await apiRequest("logout", { method: "POST" });
    } catch {}
    clearAuthSession();
    profileForm.reset();
    setAuthMessage(profileMessage, "", false);
    setAuthMessage(exerciseMessage, "", false);
    showAuthSection();
    setAuthMessage(loginMessage, "ออกจากระบบเรียบร้อยแล้ว", false);
  });

  const today = new Date();
  exerciseDate.value =
    today.getFullYear() +
    "-" +
    String(today.getMonth() + 1).padStart(2, "0") +
    "-" +
    String(today.getDate()).padStart(2, "0");

  const savedTokens = authTokens();
  if (savedTokens.token || savedTokens.refreshToken) {
    setAuthMessage(loginMessage, "กำลังตรวจสอบสถานะการเข้าสู่ระบบ...", false);
    loadAccount();
  } else {
    showAuthSection();
  }
}

// ---- หน้าสมัครสมาชิก ----

const registerForm = document.querySelector("#register-form");

if (registerForm) {
  const registerMessage = document.querySelector("#register-message");

  registerForm.addEventListener("submit", async (event) => {
    event.preventDefault();
    const email = document.querySelector("#register-email").value.trim();
    const name = document.querySelector("#register-name").value.trim();
    const password = document.querySelector("#register-password").value;
    const confirmPassword = document.querySelector("#register-confirm").value;

    if (password !== confirmPassword) {
      setAuthMessage(registerMessage, "รหัสผ่านทั้งสองช่องไม่ตรงกัน", true);
      return;
    }

    const submitButton = registerForm.querySelector("button[type='submit']");
    submitButton.disabled = true;

    try {
      const data = await apiRequest("register", {
        method: "POST",
        auth: false,
        body: { email, name, password },
      });
      registerForm.reset();
      setAuthMessage(registerMessage, data.message || "สมัครสมาชิกสำเร็จ", false);
    } catch (error) {
      setAuthMessage(registerMessage, error.message, true);
    } finally {
      submitButton.disabled = false;
    }
  });
}

// ---- หน้าลืมรหัสผ่าน ----

const forgotForm = document.querySelector("#forgot-form");

if (forgotForm) {
  const forgotMessage = document.querySelector("#forgot-message");
  const resetForm = document.querySelector("#reset-form");
  const resetMessage = document.querySelector("#reset-message");
  let recoveryToken = "";

  const hashParams = new URLSearchParams(window.location.hash.replace(/^#/, ""));
  const hashError = hashParams.get("error_description");
  if (hashError) {
    setAuthMessage(forgotMessage, hashError, true);
  }
  if (hashParams.get("type") === "recovery" && hashParams.get("access_token")) {
    recoveryToken = hashParams.get("access_token");
    forgotForm.hidden = true;
    resetForm.hidden = false;
    setAuthMessage(resetMessage, "กรุณาตั้งรหัสผ่านใหม่ (อย่างน้อย 6 ตัวอักษร)", false);
  }

  forgotForm.addEventListener("submit", async (event) => {
    event.preventDefault();
    const email = document.querySelector("#forgot-email").value.trim();

    try {
      const data = await apiRequest("forgot-password", {
        method: "POST",
        auth: false,
        body: { email },
      });
      setAuthMessage(
        forgotMessage,
        data.message || "ถ้าอีเมลนี้มีบัญชีอยู่ ระบบได้ส่งลิงก์สำหรับตั้งรหัสผ่านใหม่ไปให้แล้ว",
        false
      );
    } catch (error) {
      setAuthMessage(forgotMessage, error.message, true);
    }
  });

  resetForm.addEventListener("submit", async (event) => {
    event.preventDefault();
    const password = document.querySelector("#reset-password").value;
    const confirmPassword = document.querySelector("#reset-confirm").value;

    if (password !== confirmPassword) {
      setAuthMessage(resetMessage, "รหัสผ่านทั้งสองช่องไม่ตรงกัน", true);
      return;
    }

    try {
      const data = await apiRequest("reset-password", {
        method: "POST",
        auth: false,
        token: recoveryToken,
        body: { password },
      });
      window.history.replaceState(null, "", window.location.pathname);
      resetForm.reset();
      resetForm.hidden = true;
      forgotForm.hidden = false;
      setAuthMessage(
        forgotMessage,
        data.message || "ตั้งรหัสผ่านใหม่เรียบร้อยแล้ว กรุณาเข้าสู่ระบบ",
        false
      );
    } catch (error) {
      setAuthMessage(resetMessage, error.message, true);
    }
  });
}

// ---- หน้าเดิน: ติดตามเส้นทางด้วย GPS ----

const walkStartButton = document.querySelector("#walk-start-button");

if (walkStartButton) {
  const MAP_TILE_SIZE = 256;
  const MIN_ZOOM = 15;
  const MAX_ZOOM = 19;
  const MOVE_THRESHOLD_M = 2;
  const MAX_ACCURACY_M = 80;
  const SVG_NS = "http://www.w3.org/2000/svg";

  const walkPauseButton = document.querySelector("#walk-pause-button");
  const walkStopButton = document.querySelector("#walk-stop-button");
  const walkMessage = document.querySelector("#walk-message");
  const walkDistanceEl = document.querySelector("#walk-distance");
  const walkStepsEl = document.querySelector("#walk-steps");
  const walkStepsLabel = document.querySelector("#walk-steps-label");
  const walkTimeEl = document.querySelector("#walk-time");
  const walkStatusEl = document.querySelector("#walk-status");
  const walkMap = document.querySelector("#walk-map");
  const walkTiles = document.querySelector("#walk-tiles");
  const walkOverlay = document.querySelector("#walk-overlay");
  const walkMapHint = document.querySelector("#walk-map-hint");
  const walkZoomIn = document.querySelector("#walk-zoom-in");
  const walkZoomOut = document.querySelector("#walk-zoom-out");
  const walkSavePanel = document.querySelector("#walk-save-panel");
  const walkSaveSummary = document.querySelector("#walk-save-summary");
  const walkConsent = document.querySelector("#walk-consent");
  const walkSaveButton = document.querySelector("#walk-save-button");
  const walkDiscardButton = document.querySelector("#walk-discard-button");
  const walkSaveLoginTip = document.querySelector("#walk-save-login-tip");
  const walkSaveMessage = document.querySelector("#walk-save-message");

  let walkState = "idle";
  let walkWatchId = null;
  let walkTimerId = null;
  let walkActiveSince = 0;
  let walkElapsedMs = 0;
  let walkDistanceM = 0;
  let walkSteps = 0;
  let walkSegments = [[]];
  let walkLastPoint = null;
  let walkMapCenter = null;
  let walkZoom = 17;
  let walkStartedDate = "";
  let stepSensorActive = false;
  let stepSensorSupported = false;
  let stepPhase = 0;
  let lastStepAt = 0;
  const tileElements = new Map();

  function updateWalkMessage(text, isError) {
    walkMessage.textContent = text;
    walkMessage.classList.toggle("error", isError === true);
    walkMessage.classList.toggle("success", isError !== true);
  }

  function updateSaveMessage(text, isError) {
    walkSaveMessage.textContent = text;
    walkSaveMessage.classList.toggle("error", isError === true);
    walkSaveMessage.classList.toggle("success", isError !== true);
  }

  function todayIso() {
    const date = new Date();
    return (
      date.getFullYear() +
      "-" +
      String(date.getMonth() + 1).padStart(2, "0") +
      "-" +
      String(date.getDate()).padStart(2, "0")
    );
  }

  function formatDuration(ms) {
    const totalSeconds = Math.max(0, Math.floor(ms / 1000));
    const hours = Math.floor(totalSeconds / 3600);
    const minutes = Math.floor((totalSeconds % 3600) / 60);
    const seconds = totalSeconds % 60;
    const mm = String(minutes).padStart(2, "0");
    const ss = String(seconds).padStart(2, "0");
    return hours > 0 ? hours + ":" + mm + ":" + ss : mm + ":" + ss;
  }

  function formatDistance(meters) {
    if (meters >= 1000) {
      return (
        (meters / 1000).toLocaleString("th-TH", { maximumFractionDigits: 2 }) + " กม."
      );
    }
    return Math.round(meters).toLocaleString("th-TH") + " ม.";
  }

  function currentElapsedMs() {
    return (
      walkElapsedMs + (walkState === "walking" ? Date.now() - walkActiveSince : 0)
    );
  }

  function updateWalkUi() {
    walkDistanceEl.textContent = formatDistance(walkDistanceM);
    walkStepsEl.textContent = walkSteps.toLocaleString("th-TH");
    walkTimeEl.textContent = formatDuration(currentElapsedMs());

    const statusLabels = {
      idle: "ยังไม่เริ่ม",
      walking: "กำลังเดิน",
      paused: "หยุดชั่วคราว",
      finished: "สิ้นสุดการเดิน",
    };
    walkStatusEl.textContent = statusLabels[walkState] || walkState;
  }

  function updateStepLabel(reason) {
    if (reason) {
      walkStepsLabel.textContent = "จำนวนก้าว (" + reason + ")";
    } else if (stepSensorSupported) {
      walkStepsLabel.textContent = "จำนวนก้าว (เซนเซอร์)";
    } else {
      walkStepsLabel.textContent = "จำนวนก้าว (อุปกรณ์ไม่รองรับ)";
    }
  }

  function haversineMeters(a, b) {
    const earthRadius = 6371000;
    const toRad = (degrees) => (degrees * Math.PI) / 180;
    const dLat = toRad(b.lat - a.lat);
    const dLon = toRad(b.lon - a.lon);
    const lat1 = toRad(a.lat);
    const lat2 = toRad(b.lat);
    const h =
      Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos(lat1) * Math.cos(lat2) * Math.sin(dLon / 2) * Math.sin(dLon / 2);
    return 2 * earthRadius * Math.asin(Math.sqrt(h));
  }

  function project(lat, lon, zoom) {
    const scale = MAP_TILE_SIZE * Math.pow(2, zoom);
    const siny = Math.min(
      Math.max(Math.sin((lat * Math.PI) / 180), -0.9999),
      0.9999
    );
    return {
      x: ((lon + 180) / 360) * scale,
      y: (0.5 - Math.log((1 + siny) / (1 - siny)) / (4 * Math.PI)) * scale,
    };
  }

  function renderMap() {
    const width = walkMap.clientWidth;
    const height = walkMap.clientHeight;
    if (width === 0 || height === 0) return;

    if (!walkMapCenter) {
      walkMapHint.hidden = false;
      walkTiles.innerHTML = "";
      tileElements.clear();
      walkOverlay.innerHTML = "";
      return;
    }

    walkMapHint.hidden = true;

    const zoom = walkZoom;
    const centerPx = project(walkMapCenter.lat, walkMapCenter.lon, zoom);
    const left = centerPx.x - width / 2;
    const top = centerPx.y - height / 2;

    const maxTile = Math.pow(2, zoom);
    const minTileX = Math.floor(left / MAP_TILE_SIZE);
    const maxTileX = Math.floor((left + width) / MAP_TILE_SIZE);
    const minTileY = Math.floor(top / MAP_TILE_SIZE);
    const maxTileY = Math.floor((top + height) / MAP_TILE_SIZE);
    const wanted = new Set();

    for (let tileX = minTileX; tileX <= maxTileX; tileX++) {
      for (let tileY = minTileY; tileY <= maxTileY; tileY++) {
        if (tileY < 0 || tileY >= maxTile) continue;
        const wrappedX = ((tileX % maxTile) + maxTile) % maxTile;
        const key = zoom + "/" + wrappedX + "/" + tileY;
        if (wanted.has(key)) continue;
        wanted.add(key);

        let img = tileElements.get(key);
        if (!img) {
          img = document.createElement("img");
          img.alt = "";
          img.draggable = false;
          img.src =
            "https://tile.openstreetmap.org/" +
            zoom +
            "/" +
            wrappedX +
            "/" +
            tileY +
            ".png";
          img.addEventListener("error", () => {
            if (img.parentNode) img.remove();
            tileElements.delete(key);
          });
          walkTiles.appendChild(img);
          tileElements.set(key, img);
        }
        img.style.left = tileX * MAP_TILE_SIZE - left + "px";
        img.style.top = tileY * MAP_TILE_SIZE - top + "px";
      }
    }

    for (const [key, img] of tileElements) {
      if (!wanted.has(key)) {
        img.remove();
        tileElements.delete(key);
      }
    }

    walkOverlay.setAttribute("viewBox", "0 0 " + width + " " + height);
    walkOverlay.innerHTML = "";

    walkSegments.forEach((segment) => {
      if (segment.length < 2) return;
      const polyline = document.createElementNS(SVG_NS, "polyline");
      polyline.setAttribute(
        "points",
        segment
          .map((point) => {
            const px = project(point.lat, point.lon, zoom);
            return (px.x - left).toFixed(1) + "," + (px.y - top).toFixed(1);
          })
          .join(" ")
      );
      polyline.setAttribute("class", "walk-line");
      walkOverlay.appendChild(polyline);
    });

    const markerPx = project(walkMapCenter.lat, walkMapCenter.lon, zoom);
    const markerX = markerPx.x - left;
    const markerY = markerPx.y - top;

    const ring = document.createElementNS(SVG_NS, "circle");
    ring.setAttribute("cx", markerX);
    ring.setAttribute("cy", markerY);
    ring.setAttribute("r", "14");
    ring.setAttribute("class", "walk-marker-ring");
    walkOverlay.appendChild(ring);

    const marker = document.createElementNS(SVG_NS, "circle");
    marker.setAttribute("cx", markerX);
    marker.setAttribute("cy", markerY);
    marker.setAttribute("r", "7");
    marker.setAttribute("class", "walk-marker");
    walkOverlay.appendChild(marker);
  }

  function stopGeolocation() {
    if (walkWatchId !== null) {
      navigator.geolocation.clearWatch(walkWatchId);
      walkWatchId = null;
    }
  }

  function startGeolocationWatch() {
    stopGeolocation();
    walkWatchId = navigator.geolocation.watchPosition(
      handlePosition,
      handlePositionError,
      { enableHighAccuracy: true, maximumAge: 1000, timeout: 20000 }
    );
  }

  function handlePosition(position) {
    if (walkState !== "walking") return;

    const point = {
      lat: position.coords.latitude,
      lon: position.coords.longitude,
    };
    const accuracy = position.coords.accuracy || 0;

    if (accuracy > MAX_ACCURACY_M) {
      if (!walkMapCenter) {
        walkMapCenter = point;
        renderMap();
      }
      return;
    }

    walkMapCenter = point;

    if (walkLastPoint) {
      const moved = haversineMeters(walkLastPoint, point);
      if (moved < MOVE_THRESHOLD_M) {
        renderMap();
        return;
      }
      walkDistanceM += moved;
    } else {
      updateWalkMessage("📍 กำลังแสดงตำแหน่งและวาดเส้นทางที่คุณเดินอยู่", false);
    }

    walkSegments[walkSegments.length - 1].push(point);
    walkLastPoint = point;
    renderMap();
    updateWalkUi();
  }

  function handlePositionError(error) {
    if (error.code === 1) {
      resetWalkToIdle();
      updateWalkMessage(
        "คุณไม่ได้อนุญาตให้เข้าถึงตำแหน่ง (GPS) จึงไม่สามารถเริ่มเดินได้",
        true
      );
      return;
    }

    updateWalkMessage(
      "ยังค้นหาตำแหน่งไม่สำเร็จ ลองขยับไปที่โล่งแล้วรอสักครู่",
      true
    );
  }

  function handleDeviceMotion(event) {
    if (walkState !== "walking") return;
    const acc = event.accelerationIncludingGravity;
    if (!acc || acc.x === null || acc.x === undefined) return;

    const magnitude = Math.sqrt(acc.x * acc.x + acc.y * acc.y + acc.z * acc.z);
    const now = Date.now();

    if (magnitude > 12 && stepPhase === 0) {
      stepPhase = 1;
    } else if (magnitude < 10 && stepPhase === 1) {
      stepPhase = 0;
      if (now - lastStepAt >= 280) {
        lastStepAt = now;
        walkSteps += 1;
        updateWalkUi();
      }
    }
  }

  function stopStepSensor() {
    if (stepSensorActive) {
      window.removeEventListener("devicemotion", handleDeviceMotion);
      stepSensorActive = false;
    }
  }

  function requestStepSensor() {
    stopStepSensor();
    stepSensorSupported = false;
    stepPhase = 0;
    lastStepAt = 0;

    if (!("DeviceMotionEvent" in window)) {
      updateStepLabel();
      return;
    }

    const enable = () => {
      window.addEventListener("devicemotion", handleDeviceMotion);
      stepSensorActive = true;
      stepSensorSupported = true;
      updateStepLabel();
    };

    if (typeof DeviceMotionEvent.requestPermission === "function") {
      DeviceMotionEvent.requestPermission()
        .then((result) => {
          if (result === "granted") enable();
          else updateStepLabel("ไม่ได้รับอนุญาต");
        })
        .catch(() => updateStepLabel("ไม่ได้รับอนุญาต"));
    } else {
      enable();
    }
  }

  function resetWalkToIdle() {
    window.clearInterval(walkTimerId);
    walkTimerId = null;
    stopGeolocation();
    stopStepSensor();
    walkState = "idle";
    walkPauseButton.hidden = true;
    walkStopButton.hidden = true;
    walkStartButton.hidden = false;
    walkStartButton.textContent = "🚶 เริ่มเดิน";
    walkPauseButton.textContent = "⏸️ หยุดชั่วคราว";
    updateWalkUi();
  }

  function startWalk() {
    if (!("geolocation" in navigator)) {
      updateWalkMessage("เบราว์เซอร์นี้ไม่รองรับการเข้าถึงตำแหน่ง (GPS)", true);
      return;
    }

    walkState = "walking";
    walkElapsedMs = 0;
    walkDistanceM = 0;
    walkSteps = 0;
    walkSegments = [[]];
    walkLastPoint = null;
    walkMapCenter = null;
    walkStartedDate = todayIso();
    walkActiveSince = Date.now();

    walkSavePanel.hidden = true;
    walkConsent.checked = false;
    walkConsent.disabled = false;
    walkSaveButton.disabled = true;
    updateSaveMessage("", false);

    walkStartButton.hidden = true;
    walkPauseButton.hidden = false;
    walkPauseButton.textContent = "⏸️ หยุดชั่วคราว";
    walkStopButton.hidden = false;

    renderMap();
    updateWalkUi();
    updateWalkMessage("กำลังค้นหาตำแหน่งของคุณ...", false);

    window.clearInterval(walkTimerId);
    walkTimerId = window.setInterval(updateWalkUi, 500);

    requestStepSensor();
    startGeolocationWatch();
  }

  function pauseWalk() {
    if (walkState !== "walking") return;
    walkElapsedMs += Date.now() - walkActiveSince;
    walkState = "paused";
    window.clearInterval(walkTimerId);
    walkTimerId = null;
    stopGeolocation();
    stepPhase = 0;
    walkPauseButton.textContent = "▶️ เดินต่อ";
    updateWalkUi();
    updateWalkMessage("หยุดพักอยู่ กด \"เดินต่อ\" เพื่อดูตำแหน่งและเดินต่อ", false);
  }

  function resumeWalk() {
    if (walkState !== "paused") return;
    walkState = "walking";
    walkActiveSince = Date.now();
    walkSegments.push([]);
    walkLastPoint = null;
    stepPhase = 0;
    walkPauseButton.textContent = "⏸️ หยุดชั่วคราว";
    walkTimerId = window.setInterval(updateWalkUi, 500);
    updateWalkUi();
    updateWalkMessage("กำลังเดินต่อ...", false);
    startGeolocationWatch();
  }

  function stopWalk() {
    if (walkState !== "walking" && walkState !== "paused") return;

    if (walkState === "walking") {
      walkElapsedMs += Date.now() - walkActiveSince;
    }
    walkState = "finished";
    window.clearInterval(walkTimerId);
    walkTimerId = null;
    stopGeolocation();
    stopStepSensor();

    walkPauseButton.hidden = true;
    walkStopButton.hidden = true;
    walkStartButton.hidden = false;
    walkStartButton.textContent = "🚶 เริ่มเดินใหม่";
    updateWalkUi();
    updateWalkMessage("สิ้นสุดการเดินแล้ว", false);

    walkSaveSummary.textContent =
      "🚶 เดิน " +
      formatDuration(walkElapsedMs) +
      " · " +
      formatDistance(walkDistanceM) +
      " · " +
      walkSteps.toLocaleString("th-TH") +
      " ก้าว";
    walkConsent.checked = false;
    walkConsent.disabled = false;
    walkSaveButton.disabled = true;
    updateSaveMessage("", false);
    const tokens = authTokens();
    walkSaveLoginTip.hidden = Boolean(tokens.token || tokens.refreshToken);
    walkSavePanel.hidden = false;
    walkSavePanel.scrollIntoView({ behavior: "smooth", block: "nearest" });
  }

  walkStartButton.addEventListener("click", startWalk);

  walkPauseButton.addEventListener("click", () => {
    if (walkState === "walking") pauseWalk();
    else if (walkState === "paused") resumeWalk();
  });

  walkStopButton.addEventListener("click", stopWalk);

  walkZoomIn.addEventListener("click", () => {
    if (walkZoom < MAX_ZOOM) {
      walkZoom += 1;
      renderMap();
    }
  });

  walkZoomOut.addEventListener("click", () => {
    if (walkZoom > MIN_ZOOM) {
      walkZoom -= 1;
      renderMap();
    }
  });

  walkConsent.addEventListener("change", () => {
    walkSaveButton.disabled = !walkConsent.checked;
  });

  walkDiscardButton.addEventListener("click", () => {
    walkSavePanel.hidden = true;
    updateWalkMessage("ไม่บันทึกประวัติการเดินครั้งนี้", false);
  });

  walkSaveButton.addEventListener("click", async () => {
    if (!walkConsent.checked) {
      updateSaveMessage("กรุณาติ๊กยินยอมก่อนบันทึกประวัติ", true);
      return;
    }

    const tokens = authTokens();
    if (!tokens.token && !tokens.refreshToken) {
      walkSaveLoginTip.hidden = false;
      updateSaveMessage("กรุณาเข้าสู่ระบบก่อนบันทึกประวัติการเดิน", true);
      return;
    }

    const seconds = Math.round(walkElapsedMs / 1000);
    const minutes = Math.min(1440, Math.max(1, Math.round(seconds / 60)));
    const distanceKm = Math.round((walkDistanceM / 1000) * 100) / 100;

    try {
      await apiRequest("exercises", {
        method: "POST",
        body: {
          type: "walk",
          date: walkStartedDate || todayIso(),
          minutes,
          distanceKm,
          steps: walkSteps,
          note: "บันทึกจากหน้าเริ่มเดิน (GPS)",
        },
      });
      updateSaveMessage(
        "บันทึกประวัติการเดินเรียบร้อยแล้ว ดูย้อนหลังได้ที่หน้าเข้าสู่ระบบ",
        false
      );
      walkSaveButton.disabled = true;
      walkConsent.disabled = true;
    } catch (error) {
      if (error.status === 401) {
        walkSaveLoginTip.hidden = false;
        updateSaveMessage("เซสชันหมดอายุ กรุณาเข้าสู่ระบบใหม่ก่อนบันทึก", true);
      } else {
        updateSaveMessage(error.message, true);
      }
    }
  });

  window.addEventListener("resize", renderMap);
  updateWalkUi();
}

// ---- หน้า walking: ติดตามการเดินด้วย GPS + Leaflet + OpenStreetMap ----

const walkingStartButton = document.querySelector("#walking-start-button");

if (walkingStartButton) {
  const LEAFLET = window.L;
  const MOVE_THRESHOLD_M = 2;
  const MAX_ACCURACY_M = 80;
  const MOTION_PROBE_MS = 3500;

  const walkingPauseButton = document.querySelector("#walking-pause-button");
  const walkingResumeButton = document.querySelector("#walking-resume-button");
  const walkingFinishButton = document.querySelector("#walking-finish-button");
  const walkingMessage = document.querySelector("#walking-message");
  const walkingMotionNotice = document.querySelector("#walking-motion-notice");
  const walkingDistanceEl = document.querySelector("#walking-distance");
  const walkingTimeEl = document.querySelector("#walking-time");
  const walkingStepsEl = document.querySelector("#walking-steps");
  const walkingStepsLabel = document.querySelector("#walking-steps-label");
  const walkingStatusEl = document.querySelector("#walking-status");
  const walkingSummary = document.querySelector("#walking-summary");
  const walkingSummaryContent = document.querySelector("#walking-summary-content");
  const walkingMapEl = document.querySelector("#walking-map");

  let walkingState = "idle";
  let walkingWatchId = null;
  let walkingTimerId = null;
  let activeSince = 0;
  let elapsedMs = 0;
  let distanceM = 0;
  let lastPoint = null;
  let steps = 0;
  let motionState = "idle";
  let motionEventSeen = false;
  let motionListenerAttached = false;
  let motionProbeTimer = null;
  let stepPhase = 0;
  let lastStepAt = 0;

  let map = null;
  let routeLines = [];
  let routeSegments = [[]];
  let currentMarker = null;
  let accuracyCircle = null;
  let mapCentered = false;

  if (LEAFLET && typeof LEAFLET.map === "function") {
    map = LEAFLET.map(walkingMapEl, { zoomControl: true }).setView([6.5418, 101.2833], 13);
    LEAFLET.tileLayer("https://tile.openstreetmap.org/{z}/{x}/{y}.png", {
      maxZoom: 19,
      attribution:
        '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors',
    }).addTo(map);
  } else {
    const errorText = document.createElement("p");
    errorText.className = "walking-map-error";
    errorText.textContent = "โหลดแผนที่ Leaflet ไม่สำเร็จ";
    walkingMapEl.appendChild(errorText);
  }

  function setWalkMessage(text, isError) {
    walkingMessage.textContent = text;
    walkingMessage.classList.toggle("error", isError === true);
    walkingMessage.classList.toggle("success", isError !== true);
  }

  function setStatus(text) {
    walkingStatusEl.textContent = text;
  }

  function currentElapsedMs() {
    return elapsedMs + (walkingState === "walking" ? Date.now() - activeSince : 0);
  }

  function formatDuration(ms) {
    const totalSeconds = Math.max(0, Math.floor(ms / 1000));
    const hours = Math.floor(totalSeconds / 3600);
    const minutes = Math.floor((totalSeconds % 3600) / 60);
    const seconds = totalSeconds % 60;
    const mm = String(minutes).padStart(2, "0");
    const ss = String(seconds).padStart(2, "0");
    return hours > 0 ? hours + ":" + mm + ":" + ss : mm + ":" + ss;
  }

  function formatDistance(meters) {
    if (meters >= 1000) {
      return (
        (meters / 1000).toLocaleString("th-TH", { maximumFractionDigits: 2 }) + " กม."
      );
    }
    return Math.round(meters).toLocaleString("th-TH") + " ม.";
  }

  function formatSpeed(meters, ms) {
    if (!ms || ms <= 0 || meters <= 0) return "0.00 กม./ชม.";
    const speedKmh = meters / 1000 / (ms / 3600000);
    return speedKmh.toLocaleString("th-TH", { maximumFractionDigits: 2 }) + " กม./ชม.";
  }

  function haversineMeters(a, b) {
    const earthRadius = 6371000;
    const toRad = (degrees) => (degrees * Math.PI) / 180;
    const dLat = toRad(b.lat - a.lat);
    const dLon = toRad(b.lon - a.lon);
    const lat1 = toRad(a.lat);
    const lat2 = toRad(b.lat);
    const h =
      Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos(lat1) * Math.cos(lat2) * Math.sin(dLon / 2) * Math.sin(dLon / 2);
    return 2 * earthRadius * Math.asin(Math.sqrt(h));
  }

  function updateWalkingUi() {
    walkingDistanceEl.textContent = formatDistance(distanceM);
    walkingTimeEl.textContent = formatDuration(currentElapsedMs());

    if (motionState === "supported") {
      walkingStepsEl.textContent = steps.toLocaleString("th-TH");
      walkingStepsLabel.textContent = "จำนวนก้าว (เซนเซอร์)";
    } else if (motionState === "checking") {
      walkingStepsEl.textContent = "—";
      walkingStepsLabel.textContent = "กำลังตรวจสอบเซนเซอร์...";
    } else if (motionState === "unsupported") {
      walkingStepsEl.textContent = "—";
      walkingStepsLabel.textContent = "ไม่รองรับการนับก้าว";
    } else {
      walkingStepsEl.textContent = "—";
      walkingStepsLabel.textContent = "จำนวนก้าว";
    }
  }

  function updateWalkingButtons() {
    walkingStartButton.hidden =
      walkingState !== "idle" && walkingState !== "finished";
    walkingPauseButton.hidden = walkingState !== "walking";
    walkingResumeButton.hidden = walkingState !== "paused";
    walkingFinishButton.hidden =
      walkingState !== "walking" && walkingState !== "paused";
  }

  function setMotionState(next) {
    motionState = next;
    walkingMotionNotice.hidden = next !== "unsupported";
    updateWalkingUi();
  }

  function stopWatching() {
    if (walkingWatchId !== null) {
      navigator.geolocation.clearWatch(walkingWatchId);
      walkingWatchId = null;
    }
  }

  function startWatching() {
    stopWatching();
    walkingWatchId = navigator.geolocation.watchPosition(
      handlePositionUpdate,
      handleWatchError,
      { enableHighAccuracy: true, maximumAge: 1000, timeout: 20000 }
    );
  }

  function startTimer() {
    if (walkingTimerId) window.clearInterval(walkingTimerId);
    walkingTimerId = window.setInterval(updateWalkingUi, 500);
  }

  function stopMotionListener() {
    if (motionListenerAttached) {
      window.removeEventListener("devicemotion", handleDeviceMotion);
      motionListenerAttached = false;
    }
    if (motionProbeTimer) {
      window.clearTimeout(motionProbeTimer);
      motionProbeTimer = null;
    }
  }

  function handleDeviceMotion(event) {
    const acc = event.accelerationIncludingGravity;
    if (
      !acc ||
      typeof acc.x !== "number" ||
      typeof acc.y !== "number" ||
      typeof acc.z !== "number"
    ) {
      return;
    }

    motionEventSeen = true;

    if (motionState !== "supported") {
      if (motionProbeTimer) {
        window.clearTimeout(motionProbeTimer);
        motionProbeTimer = null;
      }
      setMotionState("supported");
    }

    if (walkingState !== "walking") return;

    const magnitude = Math.sqrt(acc.x * acc.x + acc.y * acc.y + acc.z * acc.z);
    const now = Date.now();

    if (magnitude > 12 && stepPhase === 0) {
      stepPhase = 1;
    } else if (magnitude < 10 && stepPhase === 1) {
      stepPhase = 0;
      if (now - lastStepAt >= 280) {
        lastStepAt = now;
        steps += 1;
        updateWalkingUi();
      }
    }
  }

  function setupMotionSensor() {
    stopMotionListener();
    steps = 0;
    stepPhase = 0;
    lastStepAt = 0;
    motionEventSeen = false;

    if (!("DeviceMotionEvent" in window)) {
      setMotionState("unsupported");
      return;
    }

    setMotionState("checking");

    const attach = () => {
      window.addEventListener("devicemotion", handleDeviceMotion);
      motionListenerAttached = true;
      motionProbeTimer = window.setTimeout(() => {
        if (!motionEventSeen) {
          setMotionState("unsupported");
        }
      }, MOTION_PROBE_MS);
    };

    if (typeof DeviceMotionEvent.requestPermission === "function") {
      DeviceMotionEvent.requestPermission()
        .then((result) => {
          if (result === "granted") attach();
          else setMotionState("unsupported");
        })
        .catch(() => setMotionState("unsupported"));
    } else {
      attach();
    }
  }

  function clearMapRoute() {
    if (map) {
      routeLines.forEach((line) => map.removeLayer(line));
      if (currentMarker) map.removeLayer(currentMarker);
      if (accuracyCircle) map.removeLayer(accuracyCircle);
    }
    routeLines = [];
    routeSegments = [[]];
    currentMarker = null;
    accuracyCircle = null;
    mapCentered = false;
  }

  function updateMapPosition(lat, lon, accuracy) {
    if (!map) return;

    const latlng = [lat, lon];
    if (!currentMarker) {
      currentMarker = LEAFLET.circleMarker(latlng, {
        radius: 9,
        color: "#ffffff",
        weight: 3,
        fillColor: "#0f8fe8",
        fillOpacity: 1,
      }).addTo(map);
    } else {
      currentMarker.setLatLng(latlng);
    }

    const circleRadius = Math.min(Math.max(accuracy || 0, 0), 300);
    if (!accuracyCircle) {
      accuracyCircle = LEAFLET.circle(latlng, {
        radius: circleRadius,
        color: "#35c4f5",
        weight: 1,
        fillOpacity: 0.08,
      }).addTo(map);
    } else {
      accuracyCircle.setLatLng(latlng);
      accuracyCircle.setRadius(circleRadius);
    }

    if (!mapCentered) {
      map.setView(latlng, 17);
      mapCentered = true;
    } else {
      map.panTo(latlng);
    }
  }

  function updateRouteLine() {
    if (!map) return;
    const index = routeSegments.length - 1;
    const points = routeSegments[index];
    if (points.length < 2) return;

    if (!routeLines[index]) {
      routeLines[index] = LEAFLET.polyline(points, {
        color: "#f97316",
        weight: 5,
        lineJoin: "round",
        lineCap: "round",
      }).addTo(map);
    } else {
      routeLines[index].setLatLngs(points);
    }
  }

  function addPosition(position) {
    const coords = position && position.coords;
    if (!coords) return;

    const point = { lat: coords.latitude, lon: coords.longitude };
    const accuracy = coords.accuracy || 0;

    updateMapPosition(point.lat, point.lon, accuracy);

    if (accuracy > MAX_ACCURACY_M) return;

    if (lastPoint) {
      const moved = haversineMeters(lastPoint, point);
      if (moved < MOVE_THRESHOLD_M) return;
      distanceM += moved;
    }

    routeSegments[routeSegments.length - 1].push([point.lat, point.lon]);
    lastPoint = point;
    updateRouteLine();
    updateWalkingUi();
  }

  function handlePositionUpdate(position) {
    if (walkingState !== "walking") return;
    addPosition(position);
    setWalkMessage("📍 กำลังติดตามตำแหน่งและวาดเส้นทางที่คุณเดินอยู่", false);
  }

  function handleWatchError(error) {
    if (!error) return;
    if (error.code === 1) {
      setWalkMessage("ไม่ได้รับอนุญาตให้เข้าถึงตำแหน่ง GPS", true);
    } else {
      setWalkMessage("สัญญาณ GPS ขาดช่วง กำลังรอตำแหน่งอีกครั้ง...", true);
    }
  }

  function geolocationErrorMessage(error) {
    const code = error && typeof error.code === "number" ? error.code : 0;
    if (code === 1) {
      return "คุณไม่ได้อนุญาตให้เข้าถึงตำแหน่ง (GPS) จึงไม่สามารถเริ่มติดตามการเดินได้";
    }
    if (code === 2) {
      return "ไม่สามารถระบุตำแหน่งได้ในขณะนี้ ลองตรวจสอบว่าอุปกรณ์เปิด GPS อยู่";
    }
    if (code === 3) {
      return "ค้นหาตำแหน่งไม่ทันเวลา ลองขยับไปที่โล่งแล้วกดเริ่มอีกครั้ง";
    }
    return "ขออนุญาตตำแหน่งไม่สำเร็จ ลองใหม่อีกครั้ง";
  }

  function requestCurrentPosition() {
    return new Promise((resolve, reject) => {
      navigator.geolocation.getCurrentPosition(resolve, reject, {
        enableHighAccuracy: true,
        timeout: 20000,
        maximumAge: 0,
      });
    });
  }

  function resetSession() {
    stopWatching();
    if (walkingTimerId) {
      window.clearInterval(walkingTimerId);
      walkingTimerId = null;
    }
    stopMotionListener();
    elapsedMs = 0;
    activeSince = 0;
    distanceM = 0;
    lastPoint = null;
    steps = 0;
    stepPhase = 0;
    lastStepAt = 0;
    motionEventSeen = false;
    motionState = "idle";
    walkingMotionNotice.hidden = true;
    clearMapRoute();
    walkingSummary.hidden = true;
    walkingSummaryContent.innerHTML = "";
    setWalkMessage("", false);
    updateWalkingUi();
  }

  async function startWalking() {
    if (
      walkingState === "requesting" ||
      walkingState === "walking" ||
      walkingState === "paused"
    ) {
      return;
    }

    if (!("geolocation" in navigator)) {
      setWalkMessage(
        "เบราว์เซอร์นี้ไม่รองรับ Geolocation API จึงไม่สามารถติดตามการเดินได้",
        true
      );
      return;
    }

    resetSession();

    walkingState = "requesting";
    walkingStartButton.textContent = "▶ เริ่มเดิน (Start walking)";
    updateWalkingButtons();
    setStatus("กำลังขออนุญาต GPS...");
    setWalkMessage(
      "กรุณากด \"อนุญาต\" เมื่อเบราว์เซอร์ขอเข้าถึงตำแหน่งของคุณ",
      false
    );

    setupMotionSensor();

    let position;
    try {
      position = await requestCurrentPosition();
    } catch (error) {
      walkingState = "idle";
      setStatus("ยังไม่เริ่ม");
      setWalkMessage(geolocationErrorMessage(error), true);
      stopMotionListener();
      if (motionState === "checking") setMotionState("unsupported");
      updateWalkingButtons();
      return;
    }

    if (walkingState !== "requesting") return;

    walkingState = "walking";
    elapsedMs = 0;
    distanceM = 0;
    lastPoint = null;
    activeSince = Date.now();
    updateWalkingButtons();
    setStatus("กำลังเดิน");
    setWalkMessage("📍 กำลังติดตามตำแหน่งและวาดเส้นทางที่คุณเดินอยู่", false);

    addPosition(position);
    startTimer();
    startWatching();
    updateWalkingUi();
  }

  function pauseWalking() {
    if (walkingState !== "walking") return;
    elapsedMs += Date.now() - activeSince;
    walkingState = "paused";
    stopWatching();
    if (walkingTimerId) {
      window.clearInterval(walkingTimerId);
      walkingTimerId = null;
    }
    stepPhase = 0;
    updateWalkingButtons();
    setStatus("หยุดชั่วคราว");
    updateWalkingUi();
    setWalkMessage("หยุดชั่วคราวอยู่ กด \"เดินต่อ\" เพื่อติดตามต่อ", false);
  }

  function resumeWalking() {
    if (walkingState !== "paused") return;
    walkingState = "walking";
    activeSince = Date.now();
    routeSegments.push([]);
    lastPoint = null;
    stepPhase = 0;
    updateWalkingButtons();
    setStatus("กำลังเดิน");
    setWalkMessage("กำลังติดตามตำแหน่งต่อ...", false);
    startTimer();
    startWatching();
    updateWalkingUi();
  }

  function finishWalking() {
    if (walkingState !== "walking" && walkingState !== "paused") return;

    if (walkingState === "walking") {
      elapsedMs += Date.now() - activeSince;
    }
    walkingState = "finished";
    stopWatching();
    if (walkingTimerId) {
      window.clearInterval(walkingTimerId);
      walkingTimerId = null;
    }
    stopMotionListener();
    if (motionState === "checking" && !motionEventSeen) {
      setMotionState("unsupported");
    }
    stepPhase = 0;

    walkingStartButton.textContent = "▶ เริ่มเดินใหม่ (Start walking)";
    updateWalkingButtons();
    setStatus("สิ้นสุดการเดิน");
    updateWalkingUi();
    setWalkMessage("สิ้นสุดการเดินแล้ว", false);
    showSummary();
  }

  function appendSummaryRow(label, value) {
    const row = document.createElement("div");
    row.className = "summary-row";

    const name = document.createElement("span");
    name.className = "summary-label";
    name.textContent = label;

    const valueEl = document.createElement("strong");
    valueEl.className = "summary-value";
    valueEl.textContent = value;

    row.append(name, valueEl);
    walkingSummaryContent.appendChild(row);
  }

  function showSummary() {
    walkingSummaryContent.innerHTML = "";

    appendSummaryRow("ระยะทางรวม", formatDistance(distanceM));
    appendSummaryRow("เวลาที่ใช้เดิน", formatDuration(elapsedMs));

    if (motionState === "supported") {
      appendSummaryRow(
        "จำนวนก้าว (จากเซนเซอร์)",
        steps.toLocaleString("th-TH") + " ก้าว"
      );
      appendSummaryRow("ความเร็วเฉลี่ย", formatSpeed(distanceM, elapsedMs));
    } else {
      appendSummaryRow("จำนวนก้าว", "อุปกรณ์ไม่รองรับการนับก้าว จึงไม่แสดงจำนวนก้าว");
    }

    walkingSummary.hidden = false;
    walkingSummary.scrollIntoView({ behavior: "smooth", block: "nearest" });
  }

  walkingStartButton.addEventListener("click", startWalking);
  walkingPauseButton.addEventListener("click", pauseWalking);
  walkingResumeButton.addEventListener("click", resumeWalking);
  walkingFinishButton.addEventListener("click", finishWalking);

  if (!("DeviceMotionEvent" in window)) {
    setMotionState("unsupported");
  } else {
    updateWalkingUi();
  }
  updateWalkingButtons();
}
