// JavaScript: สิ่งที่เกิดขึ้นตอนกด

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
