-- Copy of the current website pages/assets stored in Supabase (run once in SQL Editor)
-- Website pages/API stay unchanged; this only stores a read-only copy in the database.

create table if not exists public.site_files (
  path text primary key,
  kind text not null check (kind in ('page', 'asset')),
  title text not null default '',
  content text not null,
  content_type text not null default '',
  synced_at timestamptz not null default now()
);

alter table public.site_files enable row level security;

drop policy if exists "site_files_read_all" on public.site_files;
create policy "site_files_read_all" on public.site_files
  for select to anon, authenticated using (true);

insert into public.site_files (path, kind, title, content, content_type, synced_at) values ('index.html', 'page', 'YALA ACTIVE - สุขภาพดี เริ่มต้นได้ที่ตัวคุณ', '<!doctype html>
<html lang="th">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>YALA ACTIVE - สุขภาพดี เริ่มต้นได้ที่ตัวคุณ</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <a class="skip-link" href="#main">ข้ามไปเนื้อหาหลัก</a>
  <nav aria-label="เมนูหลัก">
    <a class="brand" href="#">🏃 YALA <span>ACTIVE</span></a>
    <div class="menu">
      <a href="#" aria-current="page">หน้าแรก</a>
      <a href="#activities">กิจกรรม</a>
      <a href="walking.html">เดิน</a>
      <a href="sports.html">กีฬา</a>
      <a href="locations.html">สถานที่ออกกำลังกาย</a>
      <a href="#stats">สถิติ</a>
      <a href="#about">เกี่ยวกับเรา</a>
      <a href="login.html">เข้าสู่ระบบ</a>
      <a class="cta" href="#join">เริ่มต้นเลย</a>
    </div>
  </nav>

  <main id="main">
    <section class="hero" id="join">
      <div class="hero-text">
        <p class="badge">💪 เมืองยะลา ขยับไม่หยุด</p>
        <h1>YALA<br><span>ACTIVE</span></h1>
        <div class="title-bar" aria-hidden="true"></div>
        <p class="tagline">สุขภาพดี เริ่มต้นได้ที่ตัวคุณ</p>
        <p class="description">แหล่งเรียนรู้เกี่ยวกับการออกกำลังกายและการดูแลสุขภาพ เพื่อส่งเสริมให้ทุกคนมีสุขภาพที่ดี</p>
        <p class="quote" id="quote">"ร่างกายที่แข็งแรง เริ่มต้นจากการตัดสินใจของวันนี้"</p>
        <div class="btn-row">
          <a class="btn-primary" href="#list">เริ่มต้นออกกำลังกาย</a>
          <a class="btn-ghost" href="#about">เรียนรู้เพิ่มเติม</a>
        </div>
      </div>
      <div class="hero-img">
        <img decoding="async" src="https://images.unsplash.com/photo-1476480862126-209bfaa8edc8?q=70&w=800&auto=format&fit=crop" alt="คนวิ่งออกกำลังกาย">
        <div class="hero-card">
          <strong>29</strong>
          <span>สถานที่จริงในจังหวัดยะลา</span>
        </div>
      </div>
    </section>

    <section class="stats" id="stats">
      <div><strong>0</strong><span>สมาชิก (เพิ่งเปิดใหม่)</span></div>
      <div><strong>0</strong><span>กิจกรรม</span></div>
      <div><strong>6+</strong><span>ผู้ฝึกสอนที่ตรวจสอบแล้ว</span></div>
      <div><strong>29</strong><span>สถานที่จริงในจังหวัดยะลา</span></div>
      <p class="stats-source">ข้อมูลผู้ฝึกสอนและสถานที่ตรวจสอบจากแหล่งสาธารณะ ธันวาคม 2569 · รายละเอียดดูหน้าสถานที่ออกกำลังกาย</p>
    </section>

    <section class="trainers" id="trainers">
      <h2>เทรนเนอร์และผู้ฝึกสอนจริงในยะลา</h2>
      <p class="subtitle">รวมผู้ฝึกสอนที่มีตัวตนจริง ตรวจสอบจากแหล่งสาธารณะ โปรดโทรสอบถามรายละเอียดก่อนเข้าอบรม</p>
      <div class="cards">
        <div class="card">
          <div class="icon">🏋️</div>
          <h3>KD Fitness &amp; Swimming Pool</h3>
          <p>ฟิตเนสกลางใจเมืองยะลา มีเทรนเนอร์เฉพาะด้านหลายท่าน และคลาสกลุ่มจริง เช่น ซุมบ้า แดนซ์ และพิลาทีส โดยครูผู้สอนมืออาชีพ</p>
          <p class="place-info">📍 42 ถ.คูหามุข ต.สะเตง · 📞 061-190-8979</p>
        </div>
        <div class="card">
          <div class="icon">🐉</div>
          <h3>Dragon 88 Fitness</h3>
          <p>ฟิตเนสครบวงจรกลางเมืองยะลา มีเทรนเนอร์เฉพาะด้านหลายท่าน พร้อมให้คำแนะนำตามเป้าหมายของผู้ฝึกแต่ละคน</p>
          <p class="place-info">📍 24 ถ.เทศบาล 9 ต.สะเตง · 📞 092-954-7608</p>
        </div>
        <div class="card">
          <div class="icon">🥋</div>
          <h3>N.C.B Taekwondo</h3>
          <p>สอนเทควันโดโดย "ครูไผ่" ผู้ฝึกสอนที่มีตัวตนจริง เปิดสอนทั้งเด็กและเยาวชน สอบถามได้ทางเพจ N.C.B tkd</p>
          <p class="place-info">📍 28 ถ.คชเสนีย์ 1 ต.สะเตง · 📞 080-693-0704</p>
        </div>
        <div class="card">
          <div class="icon">🥋</div>
          <h3>เทควันโดยิมยะลา</h3>
          <p>ยิมสอนเทควันโดสำหรับเด็กและเยาวชน โดยครูผู้สอนที่มีตัวตนจริง นักเรียนและผู้ปกครองรีวิวดี</p>
          <p class="place-info">📍 ต.สะเตง อ.เมืองยะลา · 📞 086-295-2331</p>
        </div>
        <div class="card">
          <div class="icon">🏋️</div>
          <h3>YRU Fitness And Sports Center</h3>
          <p>ฟิตเนสในโรงยิมมหาวิทยาลัยราชภัฏยะลา ให้บริการเครื่องออกกำลังกายพร้อมทีมเทรนเนอร์และทีมงานคอยแนะนำวิธีใช้อุปกรณ์และการสร้างกล้ามเฉพาะจุด</p>
          <p class="place-info">📍 โรงยิมมหาวิทยาลัยราชภัฏยะลา 133 ถ.เทศบาล 3 ต.สะเตง · 🕒 จ.-ศ. 05:30-08:00, 16:30-21:00</p>
        </div>
        <div class="card">
          <div class="icon">🏊</div>
          <h3>ยะลาบ้านสระว่ายน้ำ</h3>
          <p>สอนว่ายน้ำสำหรับทั้งเด็กและผู้ใหญ่ ผู้ไม่มีพื้นฐานมาก่อนก็เรียนได้ โดยมีครูผู้สอนคอยดูแลอย่างใกล้ชิด เปิดทุกวัน</p>
          <p class="place-info">📍 72 ถ.สันติสุข ต.สะเตง · 📞 093-772-3369</p>
        </div>
      </div>
    </section>

    <section class="my-list" id="list">
      <h2>รายการกิจกรรมของฉัน</h2>
      <p class="subtitle">พิมพ์ชื่อกิจกรรมแล้วกดเพิ่ม รายการจะปรากฏด้านล่างนี้</p>
      <div class="add-row">
        <input id="activity-input" type="text" placeholder="เช่น วิ่ง 30 นาที">
        <button id="add-button">เพิ่มกิจกรรม</button>
      </div>
      <ul id="activity-list"></ul>
      <p id="empty-message">ยังไม่มีกิจกรรม ลองเพิ่มกิจกรรมแรกของคุณได้เลย</p>
      <p id="activity-message" class="auth-message" role="status"></p>
    </section>

    <section class="activities" id="activities">
      <h2>กิจกรรมยอดนิยม</h2>
      <p class="subtitle">เลือกกิจกรรมที่เหมาะกับคุณ แล้วมาขยับร่างกายไปด้วยกัน</p>
      <div class="photos">
        <a class="activity-link" href="running.html">
          <figure>
            <img loading="lazy" decoding="async" src="https://images.unsplash.com/photo-1476480862126-209bfaa8edc8?q=70&w=600&auto=format&fit=crop" alt="คนวิ่งออกกำลังกาย">
            <figcaption>วิ่ง</figcaption>
            <p class="activity-hint">ดูวิธีการวิ่ง →</p>
          </figure>
        </a>
        <a class="activity-link" href="cycling.html">
          <figure>
            <img loading="lazy" decoding="async" src="https://images.unsplash.com/photo-1485965120184-e220f721d03e?q=70&w=600&auto=format&fit=crop" alt="คนปั่นจักรยาน">
            <figcaption>ปั่นจักรยาน</figcaption>
            <p class="activity-hint">ดูวิธีการปั่น →</p>
          </figure>
        </a>
        <a class="activity-link" href="fitness.html">
          <figure>
            <img loading="lazy" decoding="async" src="https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=70&w=600&auto=format&fit=crop" alt="คนออกกำลังกายในฟิตเนส">
            <figcaption>ฟิตเนส</figcaption>
            <p class="activity-hint">ดูวิธีออกกำลังกาย →</p>
          </figure>
        </a>
        <a class="activity-link" href="walking.html">
          <figure>
            <img loading="lazy" decoding="async" src="https://images.unsplash.com/photo-1612359130170-5c4e58922b70?q=70&w=600&auto=format&fit=crop" alt="คนเดินออกกำลังกาย">
            <figcaption>เดิน</figcaption>
            <p class="activity-hint">เริ่มเดินติดตามด้วย GPS →</p>
          </figure>
        </a>
      </div>
    </section>

    <section class="about" id="about">
      <h2>ทำไมต้อง YALA ACTIVE</h2>
      <p class="subtitle">เราสร้างชุมชนสุขภาพดี ให้คนยะลาทุกวัยเข้าถึงง่าย</p>
      <div class="cards">
        <div class="card">
          <div class="icon">🏃</div>
          <h3>ฟรีทุกกิจกรรม</h3>
          <p>เข้าร่วมกิจกรรมได้โดยไม่มีค่าใช้จ่าย เปิดกว้างสำหรับทุกคน</p>
        </div>
        <div class="card">
          <div class="icon">👟</div>
          <h3>เทรนเนอร์มืออาชีพ</h3>
          <p>มีผู้เชี่ยวชาญคอยให้คำแนะนำถูกวิธี ปลอดภัยทุกครั้ง</p>
        </div>
        <div class="card">
          <div class="icon">📈</div>
          <h3>บันทึกสถิติ</h3>
          <p>ติดตามความก้าวหน้าของคุณ เห็นผลลัพธ์อย่างชัดเจน</p>
        </div>
      </div>
    </section>

    <section class="cta-banner">
      <h2>พร้อมออกไปขยับแล้วหรือยัง?</h2>
      <p class="subtitle">ค้นหาสถานที่ออกกำลังกายใกล้บ้านคุณ ครบ 6 ประเภท พร้อมรูป ที่อยู่ และแผนที่</p>
      <a class="btn-primary" href="locations.html">🗺️ ค้นหาสถานที่ออกกำลังกาย</a>
    </section>
  </main>

  <footer>
    <p class="footer-brand">🏃 YALA ACTIVE</p>
    <p>สุขภาพดี เริ่มต้นได้ที่ตัวคุณ</p>
    <div class="footer-links">
      <a href="index.html">หน้าแรก</a>
      <a href="index.html#activities">กิจกรรม</a>
      <a href="sports.html">กีฬา</a>
      <a href="locations.html">สถานที่ออกกำลังกาย</a>
      <a href="index.html#about">เกี่ยวกับเรา</a>
    </div>
    <p class="copyright">© 2026 YALA ACTIVE · จัดทำโดยนักเรียนค่ายสร้างเว็บ จังหวัดยะลา</p>
  </footer>

  <button id="top-button" aria-label="กลับขึ้นด้านบน">↑</button>
  <script src="script.js"></script>
</body>
</html>
', 'text/html; charset=utf-8', now())
on conflict (path) do update set kind = excluded.kind, title = excluded.title, content = excluded.content, content_type = excluded.content_type, synced_at = excluded.synced_at;

insert into public.site_files (path, kind, title, content, content_type, synced_at) values ('sports.html', 'page', 'รายละเอียดกีฬา - YALA ACTIVE', '<!doctype html>
<html lang="th">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>รายละเอียดกีฬา - YALA ACTIVE</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <a class="skip-link" href="#main">ข้ามไปเนื้อหาหลัก</a>
  <nav aria-label="เมนูหลัก">
    <a class="brand" href="index.html">🏃 YALA <span>ACTIVE</span></a>
    <div class="menu">
      <a href="index.html">หน้าแรก</a>
      <a href="index.html#activities">กิจกรรม</a>
      <a href="walking.html">เดิน</a>
      <a href="sports.html" aria-current="page">กีฬา</a>
      <a href="locations.html">สถานที่ออกกำลังกาย</a>
      <a href="index.html#stats">สถิติ</a>
      <a href="index.html#about">เกี่ยวกับเรา</a>
      <a href="login.html">เข้าสู่ระบบ</a>
      <a class="cta" href="index.html#join">เริ่มต้นเลย</a>
    </div>
  </nav>

  <main id="main">
    <section class="page-hero" id="sports">
      <h2>รายละเอียดกีฬา 12 ประเภท</h2>
      <p class="subtitle">เรียนรู้วิธีเล่น กติกา อุปกรณ์ ประโยชน์ และข้อควรระวังของแต่ละกีฬา ค้นหาได้ทั้งชื่อไทยและอังกฤษ</p>
      <div class="filter-bar">
        <input id="search-input" type="text" aria-label="ช่องค้นหากีฬา" placeholder="🔍 ค้นหากีฬา เช่น ฟุตซอล หรือ Futsal">
        <div class="filter-chips">
          <button class="chip active" data-filter="all">ทั้งหมด</button>
          <button class="chip" data-filter="team">🤝 กีฬาเล่นเป็นทีม</button>
          <button class="chip" data-filter="racket">🏸 กีฬาใช้ไม้</button>
          <button class="chip" data-filter="combat">🥋 ศิลปะการต่อสู้</button>
          <button class="chip" data-filter="fitness">💃 ฟิตเนสและการเต้น</button>
          <button class="chip" data-filter="water">🏊 กีฬาในน้ำ</button>
        </div>
      </div>
      <p id="no-result" hidden>😕 ไม่พบกีฬาที่ค้นหา ลองพิมพ์เป็นภาษาไทยหรืออังกฤษ หรือเลือกหมวดอื่นดูนะ</p>
      <a class="btn-ghost back-home" href="index.html">🏠 กลับหน้าหลัก</a>
    </section>

    <section class="category" data-category="team">
      <h2 class="category-title">🤝 กีฬาเล่นเป็นทีม</h2>
      <div class="cards">
        <div class="card">
          <img class="place-img" loading="lazy" decoding="async" src="https://images.unsplash.com/photo-1579952363873-27f3bade9f55?q=70&w=600&auto=format&fit=crop" alt="ฟุตบอล (ภาพประกอบ)">
          <h3>ฟุตบอล<span class="sport-name-en">Football</span></h3>
          <p class="sport-field"><strong>🎯 วิธีเล่นเบื้องต้น:</strong> แบ่งเป็น 2 ทีม ๆ ละ 11 คน ใช้เท้าส่งและเลี้ยงบอล (ห้ามใช้มือ ยกเว้นผู้รักษาประตู) โดยมุ่งยิงบอลเข้าประตูคู่แข่ง ทำประตูได้มากกว่าเป็นผู้ชนะ</p>
          <p class="sport-field"><strong>📋 กติกาพื้นฐาน:</strong> เวลา 90 นาที แบ่งเป็น 2 ไทม์ ๆ ละ 45 นาที ทำประตู 1 ลูกได้ 1 แต้ม ห้ามดึงผู้เล่น ใช้มือ หรือเล่นอันตราย ฝ่าฝืนจะโดนใบเหลือง-ใบแดง</p>
          <p class="sport-field"><strong>🎒 อุปกรณ์ที่ใช้:</strong> ลูกฟุตบอล รองเท้าฟุตบอล ปกแข้ง เสื้อชุดกีฬา และประตู 2 ข้าง</p>
          <p class="sport-field"><strong>💪 ประโยชน์ของกีฬา:</strong> เสริมความแข็งแรงขา ระบบหัวใจและหลอดเลือด ความอดทน และการทำงานเป็นทีม</p>
          <p class="sport-field"><strong>⚠️ ข้อควรระวังและความปลอดภัย:</strong> อบอุ่นร่างกายก่อนเล่น สวมปกแข้งทุกครั้ง ดื่มน้ำเพียงพอ และหยุดพักเมื่อเหนื่อยหอบ</p>
        </div>

        <div class="card">
          <img class="place-img" loading="lazy" decoding="async" src="https://images.unsplash.com/photo-1763775594018-4a84eeadd83d?q=70&w=600&auto=format&fit=crop" alt="ฟุตซอล (ภาพประกอบ)">
          <h3>ฟุตซอล<span class="sport-name-en">Futsal</span></h3>
          <p class="sport-field"><strong>🎯 วิธีเล่นเบื้องต้น:</strong> 5 คนต่อทีม (รวมผู้รักษาประตู) เล่นในสนามเล็กแบบในร่ม เน้นการส่งบอลระยะสั้น ความเร็ว และการยิงประตูขนาดเล็ก</p>
          <p class="sport-field"><strong>📋 กติกาพื้นฐาน:</strong> เวลา 2 ช่วง ช่วงละ 20 นาที เปลี่ยนผู้เล่นสำรองได้ไม่จำกัด บอลออกนอกสนามใช้การเตะเข้าเล่น (kick-in) ห้ามผู้รักษาประตูรับบอลกลับด้วยมือจากเพื่อน</p>
          <p class="sport-field"><strong>🎒 อุปกรณ์ที่ใช้:</strong> ลูกฟุตซอล (เด้งต่ำกว่าฟุตบอล) รองเท้าพื้นเรียบ เสื้อชุดกีฬา ปกแข้ง และประตูฟุตซอล</p>
          <p class="sport-field"><strong>💪 ประโยชน์ของกีฬา:</strong> พัฒนาความคล่องตัว ไอคิวสนาม ทักษะความแม่นยำระยะสั้น และเผาผลาญพลังงานสูง</p>
          <p class="sport-field"><strong>⚠️ ข้อควรระวังและความปลอดภัย:</strong> พื้นสนามในร่มอาจลื่น ควรสวมรองเท้าพื้นยาง อบอุ่นข้อเท้าและหัวเข่าก่อนเล่นทุกครั้ง</p>
        </div>

        <div class="card">
          <img class="place-img" loading="lazy" decoding="async" src="https://images.unsplash.com/photo-1546519638-68e109498ffc?q=70&w=600&auto=format&fit=crop" alt="บาสเกตบอล (ภาพประกอบ)">
          <h3>บาสเกตบอล<span class="sport-name-en">Basketball</span></h3>
          <p class="sport-field"><strong>🎯 วิธีเล่นเบื้องต้น:</strong> 5 คนต่อทีม เลี้ยงบอล (dribble) ส่งบอล และยิงลงห่วงของคู่แข่ง ทำแต้มได้มากกว่าภายในเวลาการแข่งขันเป็นผู้ชนะ</p>
          <p class="sport-field"><strong>📋 กติกาพื้นฐาน:</strong> ห้ามเดินถือบอลโดยไม่เลี้ยง (traveling) ห้ามเลี้ยงบอลด้วยสองมือแล้วเลี้ยงซ้ำ (double dribble) ยิงในเส้นได้ 2 แต้ม นอกเส้นสามแต้ม ฟาวล์ครบ 5 ครั้งต้องออกจากเกม</p>
          <p class="sport-field"><strong>🎒 อุปกรณ์ที่ใช้:</strong> ลูกบาสเกตบอล ห่วงและแป้น รองเท้าบาสเกตบอล และเสื้อชุดกีฬา</p>
          <p class="sport-field"><strong>💪 ประโยชน์ของกีฬา:</strong> ช่วยการเจริญเติบโตด้านความสูง พลังกระโดด ความแข็งแรง และการวางแผนเกมเป็นทีม</p>
          <p class="sport-field"><strong>⚠️ ข้อควรระวังและความปลอดภัย:</strong> อบอุ่นข้อเท้าและหัวเข่าก่อนเล่น ระวังข้อเท้าพลิกและการชนกันใต้แป้น ดื่มน้ำระหว่างพัก</p>
        </div>

        <div class="card">
          <img class="place-img" loading="lazy" decoding="async" src="https://images.unsplash.com/photo-1612872087720-bb876e2e67d1?q=70&w=600&auto=format&fit=crop" alt="วอลเลย์บอล (ภาพประกอบ)">
          <h3>วอลเลย์บอล<span class="sport-name-en">Volleyball</span></h3>
          <p class="sport-field"><strong>🎯 วิธีเล่นเบื้องต้น:</strong> 6 คนต่อทีม ตีบอลข้ามเน็ตด้วยมือ โดยแตะบอลได้สูงสุด 3 ครั้งต่อการส่งข้ามหนึ่งครั้ง ให้บอลตกพื้นฝั่งคู่แข่ง</p>
          <p class="sport-field"><strong>📋 กติกาพื้นฐาน:</strong> แตะเกิน 3 ครั้งหรือผู้เล่นคนเดียวแตะ 2 ครั้งติดเป็นการเสียแต้ม เกมนับ 25 แต้ม ชนะ 3 เซ็ตจาก 5 เซ็ต เสิร์ฟเหยียบเส้นท้ายสนามเป็นการเสีย</p>
          <p class="sport-field"><strong>🎒 อุปกรณ์ที่ใช้:</strong> ลูกวอลเลย์บอล เน็ตและเสา รองเท้ากีฬา และผ้าป้องกันเข่า</p>
          <p class="sport-field"><strong>💪 ประโยชน์ของกีฬา:</strong> ฝึกการตอบสนองเร็ว พลังกระโดด การทรงตัว และความสามัคคีของทีม</p>
          <p class="sport-field"><strong>⚠️ ข้อควรระวังและความปลอดภัย:</strong> อบอุ่นไหล่ ข้อนิ้ว และเข่าก่อนเล่น ระวังนิ้วชี้จากการตีบอลผิดจุด และอย่าดำน้ำโดยไม่มีพื้นที่เพียงพอ</p>
        </div>

        <div class="card">
          <img class="place-img" loading="lazy" decoding="async" src="https://images.unsplash.com/photo-1762341582309-9904f4ad7007?q=70&w=600&auto=format&fit=crop" alt="เซปักตะกร้อ (ภาพประกอบ)">
          <h3>เซปักตะกร้อ<span class="sport-name-en">Sepak Takraw</span></h3>
          <p class="sport-field"><strong>🎯 วิธีเล่นเบื้องต้น:</strong> 3 คนต่อทีม (แบบเรกู) ใช้เท้า เข่า หัว และไหล่ ส่งลูกตะกร้อข้ามเน็ต โดยห้ามใช้มือ กีฬาประจำชาติที่คนไทยถนัดมาก</p>
          <p class="sport-field"><strong>📋 กติกาพื้นฐาน:</strong> แตะบอลได้สูงสุด 3 ครั้งต่อการส่งข้าม 1 ครั้ง เซ็ตนับ 21 แต้ม ชนะ 2 จาก 3 เซ็ต ห้ามแตะเน็ตหรือเหยียบเข้าไปในเขตคู่แข่ง</p>
          <p class="sport-field"><strong>🎒 อุปกรณ์ที่ใช้:</strong> ลูกตะกร้อ เน็ตและเสา สนาม และรองเท้ากีฬา</p>
          <p class="sport-field"><strong>💪 ประโยชน์ของกีฬา:</strong> พัฒนาความยืดหยุ่น พลังกระโดด ความคล่องตัว และทักษะการควบคุมเท้า</p>
          <p class="sport-field"><strong>⚠️ ข้อควรระวังและความปลอดภัย:</strong> ยืดเหยียดร่างกายให้พร้อมทุกครั้ง ระวังเอ็นข้อเท้าพลิกและการกระโดดโหม่ง ควรเล่นในพื้นที่พื้นไม่แข็งเกินไป</p>
        </div>

        <div class="card">
          <img class="place-img" loading="lazy" decoding="async" src="https://images.unsplash.com/photo-1584196825674-e6f64590b914?q=70&w=600&auto=format&fit=crop" alt="แฮนด์บอล (ภาพประกอบ)">
          <h3>แฮนด์บอล<span class="sport-name-en">Handball</span></h3>
          <p class="sport-field"><strong>🎯 วิธีเล่นเบื้องต้น:</strong> 7 คนต่อทีม (รวมผู้รักษาประตู) ใช้มือส่งและเลี้ยงบอล แล้วยิงเข้าประตูคู่แข่ง เป็นกีฬาที่ผสมความเร็วของฟุตซอลกับการยิงของบาสเกตบอล</p>
          <p class="sport-field"><strong>📋 กติกาพื้นฐาน:</strong> ถือบอลนิ่งได้ไม่เกิน 3 วินาที เดินได้สูงสุด 3 ก้าวก่อนเลี้ยงบอล เวลาแข่ง 2 ช่วง ช่วงละ 30 นาที ห้ามเข้าเขตผู้รักษาประตู</p>
          <p class="sport-field"><strong>🎒 อุปกรณ์ที่ใช้:</strong> ลูกแฮนด์บอล ประตู สนามในร่ม รองเท้าพื้นเรียบ และเสื้อชุดกีฬา</p>
          <p class="sport-field"><strong>💪 ประโยชน์ของกีฬา:</strong> พัฒนาความเร็ว ความแข็งแรง ประสาทสัมผัส และการเผาผลาญพลังงานสูงเพราะวิ่งตลอดเกม</p>
          <p class="sport-field"><strong>⚠️ ข้อควรระวังและความปลอดภัย:</strong> เป็นกีฬาที่มีการปะทะสูง ต้องอบอุ่นร่างกายมากเป็นพิเศษ ระวังการบาดเจ็บที่ไหล่และข้อเท้า และเรียนรู้กติกาเพื่อลดการฟาวล์</p>
        </div>
      </div>
    </section>

    <section class="category" data-category="racket">
      <h2 class="category-title">🏸 กีฬาใช้ไม้</h2>
      <div class="cards">
        <div class="card">
          <img class="place-img" loading="lazy" decoding="async" src="images/sport-badminton.jpg" alt="แบดมินตัน (ภาพประกอบ)">
          <h3>แบดมินตัน<span class="sport-name-en">Badminton</span></h3>
          <p class="sport-field"><strong>🎯 วิธีเล่นเบื้องต้น:</strong> เล่นแบบเดี่ยวหรือคู่ ใช้ไม้แบดตีลูกขนไก่ข้ามเน็ตให้ลงในกรอบสนามฝ่ายตรงข้าม โดยคู่แข่งตีตอบกลับไม่ให้ลูกตกพื้น</p>
          <p class="sport-field"><strong>📋 กติกาพื้นฐาน:</strong> นับแต้มแบบ rally point เกมละ 21 แต้ม ชนะ 2 เกมจาก 3 เกม การเสิร์ฟต้องตีลูกต่ำกว่าระดับเอว และห้ามตีลูกขึ้นโดนเน็ตหรือตัวผู้เล่น</p>
          <p class="sport-field"><strong>🎒 อุปกรณ์ที่ใช้:</strong> ไม้แบดมินตัน ลูกขนไก่ เน็ต รองเท้าพื้นยาง และเสื้อชุดกีฬา</p>
          <p class="sport-field"><strong>💪 ประโยชน์ของกีฬา:</strong> เพิ่มความคล่องตัว ระบบหายใจ ประสาทสัมผัสตา-มือ และเป็นการออกกำลังกายทั้งร่างกาย</p>
          <p class="sport-field"><strong>⚠️ ข้อควรระวังและความปลอดภัย:</strong> อบอุ่นข้อมือ ไหล่ และข้อเท้าก่อนเล่น สวมรองเท้าที่รองรับการเปลี่ยนทิศทางเร็ว ๆ เพื่อป้องกันการลื่นล้ม</p>
        </div>

        <div class="card">
          <img class="place-img" loading="lazy" decoding="async" src="https://images.unsplash.com/photo-1534158914592-062992fbe900?q=70&w=600&auto=format&fit=crop" alt="ปิงปอง (ภาพประกอบ)">
          <h3>ปิงปอง<span class="sport-name-en">Table Tennis</span></h3>
          <p class="sport-field"><strong>🎯 วิธีเล่นเบื้องต้น:</strong> เล่นแบบเดี่ยวหรือคู่ ใช้ไม้ตีลูกข้ามเน็ตบนโต๊ะ ให้ลูกเด้งในฝั่งคู่แข่ง 1 ครั้ง โดยคู่แข่งต้องตีตอบกลับก่อนลูกเด้ง 2 ครั้ง</p>
          <p class="sport-field"><strong>📋 กติกาพื้นฐาน:</strong> เกมนับ 11 แต้ม ชนะ 3-4 เกมตามรูปแบบการแข่ง เสิร์ฟสลับกันทุก 2 แต้ม เสิร์ฟต้องโยนลูกขึ้นจากฝ่ามือเปล่า และห้ามแตะโต๊ะด้วยมือที่ไม่ถือไม้</p>
          <p class="sport-field"><strong>🎒 อุปกรณ์ที่ใช้:</strong> ไม้ปิงปอง ลูกปิงปอง โต๊ะพร้อมเน็ต และรองเท้ากีฬา</p>
          <p class="sport-field"><strong>💪 ประโยชน์ของกีฬา:</strong> ฝึกสมาธิ สายตา ประสาทสัมผัส ความคล่องตัวของข้อมือ เหมาะกับทุกวัยและใช้พื้นที่น้อย</p>
          <p class="sport-field"><strong>⚠️ ข้อควรระวังและความปลอดภัย:</strong> เป็นกีฬาแรงกระแทกต่ำ แต่ควรอบอุ่นข้อมือ เอว และเข่า ระวังพื้นลื่น และเว้นที่ว่างรอบโต๊ะให้พอสำหรับการเคลื่อนไหว</p>
        </div>

        <div class="card">
          <img class="place-img" loading="lazy" decoding="async" src="https://images.unsplash.com/photo-1595435934249-5df7ed86e1c0?q=70&w=600&auto=format&fit=crop" alt="เทนนิส (ภาพประกอบ)">
          <h3>เทนนิส<span class="sport-name-en">Tennis</span></h3>
          <p class="sport-field"><strong>🎯 วิธีเล่นเบื้องต้น:</strong> เล่นแบบเดี่ยวหรือคู่ ใช้ไม้เทนนิสตีลูกข้ามเน็ตลงในกรอบสนามฝ่ายตรงข้าม เริ่มแต้มด้วยการเสิร์ฟจากหลังเส้น</p>
          <p class="sport-field"><strong>📋 กติกาพื้นฐาน:</strong> นับแต้ม 15-30-40 แล้วชนะเกม (game) เกมสะสมเป็นเซ็ต ลูกออกนอกเส้นเป็นการเสียแต้ม เสิร์ฟพลาด 2 ครั้งติด (double fault) เสียแต้มทันที</p>
          <p class="sport-field"><strong>🎒 อุปกรณ์ที่ใช้:</strong> ไม้เทนนิส ลูกเทนนิส เน็ต สนามเทนนิส และรองเท้ากีฬา</p>
          <p class="sport-field"><strong>💪 ประโยชน์ของกีฬา:</strong> เสริมความแข็งแรงทั้งร่างกาย ความอดทน การตัดสินใจเร็ว และการควบคุมร่างกาย</p>
          <p class="sport-field"><strong>⚠️ ข้อควรระวังและความปลอดภัย:</strong> อบอุ่นแขนและไหล่ก่อนเล่นเพื่อป้องกัน "เทนนิสศอก" เลือกไม้ที่เหมาะกับระดับ และดื่มน้ำบ่อย ๆ หากเล่นกลางแจ้ง</p>
        </div>
      </div>
    </section>

    <section class="category" data-category="combat">
      <h2 class="category-title">🥋 ศิลปะการต่อสู้</h2>
      <div class="cards">
        <div class="card">
          <img class="place-img" loading="lazy" decoding="async" src="https://images.unsplash.com/photo-1514050566906-8d077bae7046?q=70&w=600&auto=format&fit=crop" alt="เทควันโด (ภาพประกอบ)">
          <h3>เทควันโด<span class="sport-name-en">Taekwondo</span></h3>
          <p class="sport-field"><strong>🎯 วิธีเล่นเบื้องต้น:</strong> ศิลปะการต่อสู้ป้องกันตัวจากเกาหลี เน้นการเตะ การหมัด และท่ารำ (poomsae) สามารถฝึกเพื่อสุขภาพหรือแข่งขันแบบมีคู่ต่อสู้</p>
          <p class="sport-field"><strong>📋 กติกาพื้นฐาน:</strong> การแข่งแบบจับคู่แบ่ง 3 ยก ยกละ 2 นาที ได้แต้มจากการเตะหรือหมัดเข้าเป้า ห้ามโจมตีท้ายศีรษะหรือใต้เข็มขัด ฟาวล์จะถูกหักแต้ม</p>
          <p class="sport-field"><strong>🎒 อุปกรณ์ที่ใช้:</strong> ชุดฝึก (ด๊อบ๊อค) เข็มขัดระดับสี และชุดป้องกัน ได้แก่ สนับแข้ง สนับแขน เสื้อคลุมลำตัว และหมวกฟัน</p>
          <p class="sport-field"><strong>💪 ประโยชน์ของกีฬา:</strong> สร้างวินัย ความมั่นใจ สมาธิ ความยืดหยุ่น และทักษะการป้องกันตัว</p>
          <p class="sport-field"><strong>⚠️ ข้อควรระวังและความปลอดภัย:</strong> สวมชุดป้องกันครบทุกครั้งที่แข่งหรือซ้อมจับคู่ ฝึกกับครูที่มีใบรับรอง และยืดเหยียดร่างกายให้พร้อมเสมอ</p>
        </div>
      </div>
    </section>

    <section class="category" data-category="fitness">
      <h2 class="category-title">💃 ฟิตเนสและการเต้น</h2>
      <div class="cards">
        <div class="card">
          <img class="place-img" loading="lazy" decoding="async" src="https://images.unsplash.com/photo-1524594152303-9fd13543fe6e?q=70&w=600&auto=format&fit=crop" alt="เต้นแอโรบิก (ภาพประกอบ)">
          <h3>เต้นแอโรบิก<span class="sport-name-en">Aerobics Dance</span></h3>
          <p class="sport-field"><strong>🎯 วิธีเล่นเบื้องต้น:</strong> เต้นตามจังหวะเพลงพร้อมครูผู้สอนหน้าลาน ท่าเต้นเป็นลำดับง่ายไปยาก เล่นต่อเนื่องประมาณ 45-60 นาที</p>
          <p class="sport-field"><strong>📋 กติกาพื้นฐาน:</strong> ไม่มีกติกาแข่งขัน เลือกระดับความยากของท่าเต้นให้เหมาะกับสมรรถภาพของตัวเอง เต้นตามจังหวะที่ทำได้ ไม่ต้องแข่งกับคนอื่น</p>
          <p class="sport-field"><strong>🎒 อุปกรณ์ที่ใช้:</strong> รองเท้ากีฬา เสื้อผ้าระบายอากาศ ลำโพงเพลง ผ้าเช็ดเหงื่อ และน้ำดื่ม</p>
          <p class="sport-field"><strong>💪 ประโยชน์ของกีฬา:</strong> เสริมการทำงานของหัวใจและปอด เผาผลาญไขมัน ลดความเครียด สนุกเป็นกลุ่ม เหมาะสำหรับทุกวัย</p>
          <p class="sport-field"><strong>⚠️ ข้อควรระวังและความปลอดภัย:</strong> อย่าเต้นหักโหมในช่วงแรก ดื่มน้ำเป็นระยะ และหยุดพักทันทีหากรู้สึกเวียนหัว ใจสั่น หรือเหนื่อยผิดปกติ</p>
        </div>
      </div>
    </section>

    <section class="category" data-category="water">
      <h2 class="category-title">🏊 กีฬาในน้ำ</h2>
      <div class="cards">
        <div class="card">
          <img class="place-img" loading="lazy" decoding="async" src="https://images.unsplash.com/photo-1530549387789-4c1017266635?q=70&w=600&auto=format&fit=crop" alt="ว่ายน้ำ (ภาพประกอบ)">
          <h3>ว่ายน้ำ<span class="sport-name-en">Swimming</span></h3>
          <p class="sport-field"><strong>🎯 วิธีเล่นเบื้องต้น:</strong> เคลื่อนไหวร่างกายในน้ำด้วยท่าว่ายหลัก 4 ท่า ได้แก่ ฟรีสไตล์ กบ ผีเสื้อ และกรรเชียง พร้อมฝึกการหายใจและการลอยตัวให้ถูกวิธี</p>
          <p class="sport-field"><strong>📋 กติกาพื้นฐาน:</strong> ในการแข่ง นักว่ายต้องแตะผนังสระตามท่าที่กำหนด ห้ามเดินบนพื้นสระหรือดึงเชือกทาง ผู้ที่ว่ายถึงผนังก่อนเป็นผู้ชนะ</p>
          <p class="sport-field"><strong>🎒 อุปกรณ์ที่ใช้:</strong> ชุดว่ายน้ำ แว่นตาว่ายน้ำ หมวกว่ายน้ำ (บางสระกำหนดให้สวม) และผ้าขนหนู</p>
          <p class="sport-field"><strong>💪 ประโยชน์ของกีฬา:</strong> ออกกำลังทั้งร่างกายแบบไม่กระแทกข้อ เสริมหัวใจและปอด ความฟิตของกล้ามเนื้อทั้งตัว เหมาะทุกวัย</p>
          <p class="sport-field"><strong>⚠️ ข้อควรระวังและความปลอดภัย:</strong> ห้ามว่ายน้ำคนเดียวโดยไม่มีผู้ดูแล ไม่กินอาหารหนักก่อนว่ายอย่างน้อย 1 ชั่วโมง อยู่ในสระที่มีเจ้าหน้าที่ และอาบน้ำล้างคลอรีนหลังว่าย</p>
        </div>
      </div>
    </section>

    <p class="note">รูปภาพกีฬาเป็นภาพประกอบเพื่อการเรียนรู้ ไม่ใช่ภาพถ่ายสถานที่จริง · อยากไปเล่นจริง ดูสนามใกล้บ้านได้ที่ <a href="locations.html">หน้าสถานที่ออกกำลังกาย</a></p>
  </main>

  <footer>
    <p class="footer-brand">🏃 YALA ACTIVE</p>
    <p>สุขภาพดี เริ่มต้นได้ที่ตัวคุณ</p>
    <div class="footer-links">
      <a href="index.html">หน้าแรก</a>
      <a href="index.html#activities">กิจกรรม</a>
      <a href="sports.html">กีฬา</a>
      <a href="locations.html">สถานที่ออกกำลังกาย</a>
      <a href="index.html#about">เกี่ยวกับเรา</a>
    </div>
    <p class="copyright">© 2026 YALA ACTIVE · จัดทำโดยนักเรียนค่ายสร้างเว็บ จังหวัดยะลา</p>
  </footer>
  <button id="top-button" aria-label="กลับขึ้นด้านบน">↑</button>
  <script src="script.js"></script>
</body>
</html>
', 'text/html; charset=utf-8', now())
on conflict (path) do update set kind = excluded.kind, title = excluded.title, content = excluded.content, content_type = excluded.content_type, synced_at = excluded.synced_at;

insert into public.site_files (path, kind, title, content, content_type, synced_at) values ('locations.html', 'page', 'ค้นหาสถานที่ออกกำลังกายในจังหวัดยะลา - YALA ACTIVE', '<!doctype html>
<html lang="th">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>ค้นหาสถานที่ออกกำลังกายในจังหวัดยะลา - YALA ACTIVE</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <a class="skip-link" href="#main">ข้ามไปเนื้อหาหลัก</a>
  <nav aria-label="เมนูหลัก">
    <a class="brand" href="index.html">🏃 YALA <span>ACTIVE</span></a>
    <div class="menu">
      <a href="index.html">หน้าแรก</a>
      <a href="index.html#activities">กิจกรรม</a>
      <a href="walking.html">เดิน</a>
      <a href="sports.html">กีฬา</a>
      <a href="locations.html" aria-current="page">สถานที่ออกกำลังกาย</a>
      <a href="index.html#stats">สถิติ</a>
      <a href="index.html#about">เกี่ยวกับเรา</a>
      <a href="login.html">เข้าสู่ระบบ</a>
      <a class="cta" href="index.html#join">เริ่มต้นเลย</a>
    </div>
  </nav>

  <main id="main">
    <section class="page-hero" id="places">
      <h2>ค้นหาสถานที่ออกกำลังกายในจังหวัดยะลา</h2>
      <p class="subtitle">รวมสถานที่จริง 29 แห่งในจังหวัดยะลา แยกตาม 15 ประเภทกีฬา ข้อมูลจากเว็บไซต์ทางการและแหล่งอ้างอิง พร้อมแผนที่ตำแหน่งจริงทุกแห่ง</p>
      <div class="filter-bar">
        <input id="search-input" type="text" aria-label="ช่องค้นหาสถานที่" placeholder="🔍 ค้นหาชื่อสถานที่ เช่น สวนขวัญเมือง เบตง สวนน้ำ">
        <div class="filter-chips">
          <button class="chip active" data-filter="all">ทั้งหมด</button>
          <button class="chip" data-filter="park">🌳 สวนสาธารณะ (Public Park)</button>
          <button class="chip" data-filter="stadium">🏟️ สนามกีฬา (Stadium)</button>
          <button class="chip" data-filter="football">⚽ สนามฟุตบอล (Football Field)</button>
          <button class="chip" data-filter="badminton">🏸 สนามแบตมินตัน (Badminton)</button>
          <button class="chip" data-filter="outdoor">💪 กลางแจ้ง</button>
          <button class="chip" data-filter="pool">🏊 สระว่ายน้ำ (Swimming Pool)</button>
          <button class="chip" data-filter="futsal">🥅 ฟุตซอล (Futsal)</button>
          <button class="chip" data-filter="basketball">🏀 บาสเกตบอล (Basketball)</button>
          <button class="chip" data-filter="volleyball">🏐 วอลเลย์บอล (Volleyball)</button>
          <button class="chip" data-filter="pingpong">🏓 ปิงปอง</button>
          <button class="chip" data-filter="tennis">🎾 เทนนิส (Tennis)</button>
          <button class="chip" data-filter="takraw">🤸 เซปักตะกร้อ (Sepak Takraw)</button>
          <button class="chip" data-filter="handball">🤾 แฮนด์บอล (Handball)</button>
          <button class="chip" data-filter="taekwondo">🥋 เทควันโด (Taekwondo)</button>
          <button class="chip" data-filter="aerobics">💃 เต้นแอโรบิก (Aerobics)</button>
        </div>
      </div>
      <p id="no-result" hidden>😕 ไม่พบสถานที่ที่ค้นหา ลองพิมพ์คำอื่น หรือเลือกประเภทอื่นดูนะ</p>
      <a class="btn-ghost back-home" href="index.html">🏠 กลับหน้าหลัก</a>
    </section>

    <section class="category" data-category="park">
      <h2 class="category-title">🌳 สวนสาธารณะ (Public Park)</h2>
      <div class="cards">
        <div class="card">
          <img class="place-img" src="images/suan-kwan-mueang.jpg" alt="ภาพถ่ายจริง: สวนขวัญเมือง (พรุบาโกย)" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🌳</div>
          <h3>สวนขวัญเมือง (พรุบาโกย)</h3>
          <p class="place-address">📍 ที่อยู่: เขตเทศบาล 1 ใกล้ศาลหลักเมืองยะลา อำเภอเมืองยะลา จังหวัดยะลา</p>
          <p>สวนสาธารณะขนาดใหญ่ของเทศบาลนครยะลา ประมาณ 207 ไร่ มีทะเลสาบกลางสวน ทางเดินร่มรื่นสำหรับวิ่ง เดินเล่น รอบสวนราว 2.5 กิโลเมตร มีสวนกีฬา สนามแข่งขันนกเขาชวาเสียง และสนามเด็กเล่น</p>
          <p class="place-info">🕒 เปิดทุกวัน 05:00-21:00 · ไม่มีค่าเข้าชม</p>
          <iframe class="place-map" loading="lazy" title="แผนที่สวนขวัญเมืองยะลา" src="https://maps.google.com/maps?q=สวนขวัญเมือง+ยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=สวนขวัญเมือง+ยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
        <div class="card">
          <img class="place-img" src="images/suan-chang-phueak.jpg" alt="ภาพถ่ายจริง: สวนสนามช้างเผือก (สนามโรงพิธีช้างเผือก)" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🌳</div>
          <h3>สวนสนามช้างเผือก (สนามโรงพิธีช้างเผือก)</h3>
          <p class="place-address">📍 ที่อยู่: ถนนพิพิธภักดี ตำบลสะเตง อำเภอเมืองยะลา จังหวัดยะลา</p>
          <p>สวนสาธารณะที่เป็นที่ประดิษฐานพระบรมรูปรัชกาลที่ 5 ภายในมีศาลากลางน้ำ สนามเทนนิส สนามแบดมินตัน สระว่ายน้ำสำหรับเด็ก และสนามเด็กเล่น เหมาะสำหรับพักผ่อนและออกกำลังกาย</p>
          <p class="place-info">🕒 เปิดทุกวัน 06:00-20:00 · ฟรี</p>
          <iframe class="place-map" loading="lazy" title="แผนที่สวนสนามช้างเผือก" src="https://maps.google.com/maps?q=สวนสนามช้างเผือก+ยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=สวนสนามช้างเผือก+ยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
      </div>
    </section>

    <section class="category" data-category="stadium">
      <h2 class="category-title">🏟️ สนามกีฬา (Stadium)</h2>
      <div class="cards">
        <div class="card">
          <img class="place-img" src="images/sanam-jangwat-yala.jpg" alt="ภาพถ่ายจริง: สนามกีฬาจังหวัดยะลา (สนามกีฬากลางยะลา)" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🏟️</div>
          <h3>สนามกีฬาจังหวัดยะลา (สนามกีฬากลางยะลา)</h3>
          <p class="place-address">📍 ที่อยู่: ตัวเมืองยะลา อำเภอเมืองยะลา จังหวัดยะลา</p>
          <p>สนามกีฬากลางจังหวัด มีลู่วิ่งและสนามฟุตบอล เคยใช้เป็นรังเหย้าของสโมสรฟุตบอลยะลา ซิตี้ ในไทยลีก 3</p>
          <p class="place-info">🕒 เปิดทุกวัน 05:00-21:00 · ฟรี</p>
          <iframe class="place-map" loading="lazy" title="แผนที่สนามกีฬาจังหวัดยะลา" src="https://maps.google.com/maps?q=สนามกีฬาจังหวัดยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=สนามกีฬาจังหวัดยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
        <div class="card">
          <img class="place-img" src="images/sanam-betong.jpg" alt="ภาพถ่ายจริง: สนามกีฬาเทศบาลเมืองเบตง (สนามกีฬากลางหุบเขา)" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🏟️</div>
          <h3>สนามกีฬาเทศบาลเมืองเบตง (สนามกีฬากลางหุบเขา)</h3>
          <p class="place-address">📍 ที่อยู่: 335 ถนนสุขยางค์ ตำบลเบตง อำเภอเบตง จังหวัดยะลา 95110</p>
          <p>สนามกีฬากลางหุบเขา พื้นที่ประมาณ 120 ไร่ ล้อมรอบด้วยธรรมชาติ อากาศเย็นทั้งเช้าและเย็น ชาวเบตงนิยมไปเดินเล่น ปั่นจักรยาน วิ่งรอบสนาม และเตะบอล โทร 0-7323-1214</p>
          <p class="place-info">🕒 ⚠️ เวลาเปิด-ปิดโปรดตรวจสอบ · ฟรี</p>
          <iframe class="place-map" loading="lazy" title="แผนที่สนามกีฬาเทศบาลเมืองเบตง" src="https://maps.google.com/maps?q=สนามกีฬาเทศบาลเมืองเบตง&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=สนามกีฬาเทศบาลเมืองเบตง">🗺️ เปิดใน Google Maps</a>
        </div>
        <div class="card">
          <img class="place-img" src="images/tnsu-yala.jpg" alt="ภาพถ่ายจริง: มหาวิทยาลัยการกีฬาแห่งชาติ วิทยาเขตยะลา" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🏟️</div>
          <h3>มหาวิทยาลัยการกีฬาแห่งชาติ วิทยาเขตยะลา</h3>
          <p class="place-address">📍 ที่อยู่: 129 ถนนเทศบาล 3 ตำบลสะเตง อำเภอเมืองยะลา จังหวัดยะลา</p>
          <p>วิทยาเขตด้านการกีฬาของมหาวิทยาลัยการกีฬาแห่งชาติ มีสนามและสิ่งอำนวยความสะดวกด้านกีฬา โทร 073-212899</p>
          <p class="place-info">🕒 ⚠️ เวลาใช้สนามโปรดติดต่อล่วงหน้า · ⚠️ ค่าใช้จ่ายโปรดตรวจสอบ</p>
          <iframe class="place-map" loading="lazy" title="แผนที่มหาวิทยาลัยการกีฬาแห่งชาติ วิทยาเขตยะลา" src="https://maps.google.com/maps?q=มหาวิทยาลัยการกีฬาแห่งชาติ+วิทยาเขตยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=มหาวิทยาลัยการกีฬาแห่งชาติ+วิทยาเขตยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
      </div>
    </section>

    <section class="category" data-category="football">
      <h2 class="category-title">⚽ สนามฟุตบอล (Football Field)</h2>
      <div class="cards">
        <div class="card">
          <img class="place-img" src="images/sanam-ban-charu.jpg" alt="ภาพถ่ายจริง: สนามกีฬาเทศบาลนครยะลา (บ้านจารู)" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">⚽</div>
          <h3>สนามกีฬาเทศบาลนครยะลา (บ้านจารู)</h3>
          <p class="place-address">📍 ที่อยู่: บ้านจารู อำเภอเมืองยะลา จังหวัดยะลา</p>
          <p>สนามกีฬาอเนกประสงค์ของเทศบาลนครยะลา มีลู่วิ่งและสนามหญ้า ความจุ 3,000 ที่นั่ง ปัจจุบันใช้แข่งขันฟุตบอลเป็นส่วนใหญ่ เคยเป็นรังเหย้าของสโมสรฟุตบอลจังหวัดยะลา</p>
          <p class="place-info">🕒 ⚠️ เวลาเปิด-ปิดโปรดตรวจสอบกับเทศบาลนครยะลา 073-223666</p>
          <iframe class="place-map" loading="lazy" title="แผนที่สนามกีฬาเทศบาลนครยะลา บ้านจารู" src="https://maps.google.com/maps?q=สนามกีฬาเทศบาลนครยะลา+บ้านจารู&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=สนามกีฬาเทศบาลนครยะลา+บ้านจารู">🗺️ เปิดใน Google Maps</a>
        </div>
      </div>
    </section>

    <section class="category" data-category="badminton">
      <h2 class="category-title">🏸 สนามแบตมินตัน (Badminton)</h2>
      <div class="cards">
        <div class="card">
          <img class="place-img" src="images/badminton-chang-phueak.jpg" alt="ภาพประกอบ: สนามแบดมินตัน สวนสนามช้างเผือก" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🏸</div>
          <h3>สนามแบดมินตัน สวนสนามช้างเผือก</h3>
          <p class="place-address">📍 ที่อยู่: ถนนพิพิธภักดี ตำบลสะเตง อำเภอเมืองยะลา จังหวัดยะลา</p>
          <p>สนามแบดมินตันภายในสวนสาธารณะสนามช้างเผือก ใกล้ศาลากลางน้ำและสนามเทนนิส เล่นได้ทุกวันตามเวลาเปิดของสวน</p>
          <p class="place-info">🕒 เปิดทุกวัน 06:00-20:00 · ⚠️ ค่าจองสนามโปรดตรวจสอบ</p>
          <iframe class="place-map" loading="lazy" title="แผนที่สวนสนามช้างเผือก" src="https://maps.google.com/maps?q=สวนสนามช้างเผือก+ยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=สวนสนามช้างเผือก+ยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
        <div class="card">
          <img class="place-img" src="images/badminton-thetsaban.jpg" alt="ภาพประกอบ: สนามแบดมินตันเทศบาลนครยะลา" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🏸</div>
          <h3>สนามแบดมินตันเทศบาลนครยะลา</h3>
          <p class="place-address">📍 ที่อยู่: เขตเทศบาลนครยะลา จังหวัดยะลา 95000</p>
          <p>สนามแบดมินตันของเทศบาลนครยะลา ได้รับคะแนนรีวิวเฉลี่ย 5 ดาว ตำแหน่งที่ตั้งแน่นอนโปรดดูจากแผนที่ประกอบ</p>
          <p class="place-info">🕒 ⚠️ เวลาเปิด-ปิดโปรดตรวจสอบ · ⚠️ ค่าใช้จ่ายโปรดตรวจสอบ</p>
          <iframe class="place-map" loading="lazy" title="แผนที่สนามแบดมินตันเทศบาลนครยะลา" src="https://maps.google.com/maps?q=สนามแบดมินตันเทศบาลนครยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=สนามแบดมินตันเทศบาลนครยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
      </div>
    </section>

    <section class="category" data-category="outdoor">
      <h2 class="category-title">💪 สถานที่ออกกำลังกายกลางแจ้ง (Outdoor Fitness)</h2>
      <div class="cards">
        <div class="card">
          <img class="place-img" src="images/sun-yot-chon.jpg" alt="ภาพถ่ายจริง: ศูนย์เยาวชนเทศบาลนครยะลา" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">💪</div>
          <h3>ศูนย์เยาวชนเทศบาลนครยะลา</h3>
          <p class="place-address">📍 ที่อยู่: 160 ถนนสิริราช ตำบลสะเตง อำเภอเมืองยะลา จังหวัดยะลา 95000</p>
          <p>สวนสาธารณะและศูนย์กิจกรรมเยาวชนของเทศบาลนครยะลา พื้นที่เปิดโล่งสำหรับออกกำลังกายตอนเช้า วิ่ง เดิน และแอโรบิกตอนเย็น โทร 073-211686</p>
          <p class="place-info">🕒 เปิดทุกวันตลอด 24 ชั่วโมง · ฟรี</p>
          <iframe class="place-map" loading="lazy" title="แผนที่ศูนย์เยาวชนเทศบาลนครยะลา" src="https://maps.google.com/maps?q=ศูนย์เยาวชนเทศบาลนครยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=ศูนย์เยาวชนเทศบาลนครยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
        <div class="card">
          <img class="place-img" src="images/suan-ming-mueang.jpg" alt="ภาพถ่ายจริง: สวนมิ่งเมือง 1-4 (บาโร๊ะบารู)" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">💪</div>
          <h3>สวนมิ่งเมือง 1-4 (บาโร๊ะบารู)</h3>
          <p class="place-address">📍 ที่อยู่: ริมถนนเลี่ยงเมือง (แบเมาะพัฒนา) เขตเทศบาลนครยะลา อำเภอเมืองยะลา</p>
          <p>แนวสวนสาธารณะยาวประมาณ 2.5 กิโลเมตร ประกอบด้วยสวนมิ่งเมือง 1-4 เหมาะสำหรับเดินเล่น วิ่ง และปั่นจักรยานริมทาง</p>
          <p class="place-info">🕒 ใช้พื้นที่ได้ทุกวัน · ฟรี</p>
          <iframe class="place-map" loading="lazy" title="แผนที่สวนมิ่งเมืองยะลา" src="https://maps.google.com/maps?q=สวนมิ่งเมือง+ยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=สวนมิ่งเมือง+ยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
      </div>
    </section>

    <section class="category" data-category="pool">
      <h2 class="category-title">🏊 สระว่ายน้ำ (Swimming Pool)</h2>
      <div class="cards">
        <div class="card">
          <img class="place-img" src="images/suan-nam.jpg" alt="ภาพถ่ายจริง: สวนน้ำเทศบาลนครยะลา" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🏊</div>
          <h3>สวนน้ำเทศบาลนครยะลา</h3>
          <p class="place-address">📍 ที่อยู่: ถนนสุขยางค์ ตำบลสะเตง อำเภอเมืองยะลา จังหวัดยะลา (แถวสวนสนามช้างเผือก)</p>
          <p>สระว่ายน้ำสำหรับเด็กและเยาวชนของเทศบาลนครยะลา แบ่งสระตามระดับความลึก มีเจ้าหน้าที่ดูแล เปิด 2 รอบ วันอังคาร-อาทิตย์ หยุดวันจันทร์ โทร 073-223666</p>
          <p class="place-info">🕒 อ.-อา. 10:30-12:00 และ 14:00-18:00 หยุดจันทร์ · ⚠️ สถานะการเปิดบริการโปรดตรวจสอบก่อนไป</p>
          <iframe class="place-map" loading="lazy" title="แผนที่สวนน้ำเทศบาลนครยะลา" src="https://maps.google.com/maps?q=สวนน้ำเทศบาลนครยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=สวนน้ำเทศบาลนครยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
        <div class="card">
          <img class="place-img" src="images/sorn-dek-chang-phueak.jpg" alt="ภาพถ่ายจริง: สระว่ายน้ำเด็ก สนามช้างเผือก" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🏊</div>
          <h3>สระว่ายน้ำเด็ก สนามช้างเผือก</h3>
          <p class="place-address">📍 ที่อยู่: ในสวนสนามช้างเผือก ถนนพิพิธภักดี ตำบลสะเตง อำเภอเมืองยะลา</p>
          <p>สระว่ายน้ำสำหรับเด็กภายในสวนสนามช้างเผือก ผู้ปกครองนิยมพาเด็กมาเล่นน้ำและหัดว่ายน้ำ</p>
          <p class="place-info">🕒 ตามเวลาเปิดของสวน 06:00-20:00 · ⚠️ รอบบริการโปรดตรวจสอบก่อนไป</p>
          <iframe class="place-map" loading="lazy" title="แผนที่สระว่ายน้ำเด็กสนามช้างเผือก" src="https://maps.google.com/maps?q=สระว่ายน้ำเด็ก+สนามช้างเผือก+ยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=สระว่ายน้ำเด็ก+สนามช้างเผือก+ยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
        <div class="card">
          <img class="place-img" src="images/kd-fitness.jpg" alt="ภาพถ่ายจริง: KD Fitness &amp; Swimming Pool" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🏊</div>
          <h3>KD Fitness &amp; Swimming Pool</h3>
          <p class="place-address">📍 ที่อยู่: 42 ถนนคูหามุข ตำบลสะเตง อำเภอเมืองยะลา จังหวัดยะลา</p>
          <p>ฟิตเนสครบวงจรกลางใจเมืองยะลา มีสระว่ายน้ำระบบน้ำเกลือ คลาสออกกำลังกาย ซาวน่า และจากุซซี่ เปิดทุกวัน 06:00-22:00 โทร 061-190-8979</p>
          <p class="place-info">🕒 ทุกวัน 06:00-22:00 · มีค่าใช้จ่าย (รายวัน/รายเดือน)</p>
          <iframe class="place-map" loading="lazy" title="แผนที่ KD Fitness ยะลา" src="https://maps.google.com/maps?q=KD+Fitness+ยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=KD+Fitness+ยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
      </div>
    </section>

    <section class="category" data-category="futsal">
      <h2 class="category-title">🥅 ฟุตซอล (Futsal)</h2>
      <div class="cards">
        <div class="card">
          <img class="place-img" src="images/greenfield.jpg" alt="ภาพถ่ายจริง: สนามฟุตซอลหญ้าเทียม กรีนฟิลด์ มลายูบางกอก" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🥅</div>
          <h3>สนามฟุตซอลหญ้าเทียม กรีนฟิลด์ มลายูบางกอก</h3>
          <p class="place-address">📍 ที่อยู่: บ้านมาลายูบางกอก ตำบลสะเตงนอก อำเภอเมืองยะลา จังหวัดยะลา (ตำแหน่งแน่นอนโปรดดูแผนที่)</p>
          <p>สนามฟุตซอลหญ้าเทียม คะแนนรีวิวเฉลี่ย 4.2 จาก 124 รีวิว มีห้องละหมาดบริการ โทร 086-460-0649</p>
          <p class="place-info">🕒 ⚠️ เวลาเปิด-ปิดโปรดตรวจสอบ · มีค่าจองสนาม</p>
          <iframe class="place-map" loading="lazy" title="แผนที่สนามฟุตซอล มลายูบางกอก" src="https://maps.google.com/maps?q=สนามฟุตซอล+มลายูบางกอก+ยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=สนามฟุตซอล+มลายูบางกอก+ยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
        <div class="card">
          <img class="place-img" src="images/cn-yala-stadium.jpg" alt="ภาพถ่ายจริง: CN Yala Stadium" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🥅</div>
          <h3>CN Yala Stadium</h3>
          <p class="place-address">📍 ที่อยู่: 107/14 หมู่ 12 ซอยบาเฆ็ง ตำบลสะเตงนอก อำเภอเมือง จังหวัดยะลา 95000</p>
          <p>สนามฟุตซอลในตัวเมืองยะลา เปิดให้บริการและรับจองสนาม โทร 098-079-2964</p>
          <p class="place-info">🕒 ⚠️ เวลาเปิด-ปิดโปรดตรวจสอบ · มีค่าจองสนาม</p>
          <iframe class="place-map" loading="lazy" title="แผนที่ CN Yala Stadium" src="https://maps.google.com/maps?q=CN+Yala+Stadium&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=CN+Yala+Stadium+ยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
        <div class="card">
          <img class="place-img" src="images/futsal-betong.jpg" alt="ภาพถ่ายจริง: สนามฟุตซอลในร่ม เทศบาลเมืองเบตง" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🥅</div>
          <h3>สนามฟุตซอลในร่ม เทศบาลเมืองเบตง</h3>
          <p class="place-address">📍 ที่อยู่: สวนสาธารณะเทศบาลเมืองเบตง (ใกล้สนามยิงปืน) 335 ถนนสุขยางค์ ตำบลเบตง อำเภอเบตง 95110</p>
          <p>สนามฟุตซอลในร่มแห่งแรกของเบตง เปิดปี 2569 พื้นที่ออกกำลังกายแห่งใหม่ของชาวเบตง โทร 0-7323-1214</p>
          <p class="place-info">🕒 ⚠️ เพิ่งเปิดใหม่ เวลาโปรดตรวจสอบก่อนไป · ⚠️ ค่าใช้จ่ายโปรดตรวจสอบ</p>
          <iframe class="place-map" loading="lazy" title="แผนที่สนามฟุตซอลในร่มเบตง" src="https://maps.google.com/maps?q=สนามฟุตซอล+เบตง&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=สนามฟุตซอล+เบตง">🗺️ เปิดใน Google Maps</a>
        </div>
      </div>
    </section>

    <section class="category" data-category="basketball">
      <h2 class="category-title">🏀 บาสเกตบอล (Basketball)</h2>
      <div class="cards">
        <div class="card">
          <img class="place-img" src="images/basketball-suan-kwan.jpg" alt="ภาพถ่ายจริง: อาคารอเนกประสงค์ สวนขวัญเมือง" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🏀</div>
          <h3>อาคารอเนกประสงค์ สวนขวัญเมือง</h3>
          <p class="place-address">📍 ที่อยู่: สวนขวัญเมือง เขตเทศบาล 1 ใกล้ศาลหลักเมืองยะลา อำเภอเมืองยะลา จังหวัดยะลา</p>
          <p>อาคารอเนกประสงค์ของเทศบาลนครยะลา เคยใช้จัดการแข่งขันบาสเกตบอลอาวุโสแห่งชาติ "นิบงเกมส์" และบาสเกตบอลเยาวชน "ยะลาเกมส์" โทร 073-223666</p>
          <p class="place-info">🕒 ⚠️ เวลาและค่าจองสนามโปรดตรวจสอบกับเทศบาล</p>
          <iframe class="place-map" loading="lazy" title="แผนที่สวนขวัญเมืองยะลา" src="https://maps.google.com/maps?q=สวนขวัญเมือง+ยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=สวนขวัญเมือง+ยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
        <div class="card">
          <img class="place-img" src="images/basketball-tnsu.jpg" alt="ภาพถ่ายจริง: โรงยิมเอนกประสงค์ (บาสเกตบอล) มหาวิทยาลัยการกีฬาแห่งชาติ วิทยาเขตยะลา" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🏀</div>
          <h3>โรงยิมเอนกประสงค์ (บาสเกตบอล) มหาวิทยาลัยการกีฬาแห่งชาติ วิทยาเขตยะลา</h3>
          <p class="place-address">📍 ที่อยู่: 129 ถนนเทศบาล 3 ตำบลสะเตง อำเภอเมืองยะลา จังหวัดยะลา</p>
          <p>โรงยิมบาสเกตบอลในรั้วมหาวิทยาลัยการกีฬาแห่งชาติ วิทยาเขตยะลา โทร 073-212899</p>
          <p class="place-info">🕒 ⚠️ การใช้สนามโปรดติดต่อล่วงหน้า</p>
          <iframe class="place-map" loading="lazy" title="แผนที่มหาวิทยาลัยการกีฬาแห่งชาติ วิทยาเขตยะลา" src="https://maps.google.com/maps?q=มหาวิทยาลัยการกีฬาแห่งชาติ+วิทยาเขตยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=มหาวิทยาลัยการกีฬาแห่งชาติ+วิทยาเขตยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
      </div>
    </section>

    <section class="category" data-category="volleyball">
      <h2 class="category-title">🏐 วอลเลย์บอล (Volleyball)</h2>
      <div class="cards">
        <div class="card">
          <img class="place-img" src="images/volleyball-chang-phueak.jpg" alt="ภาพถ่ายจริง: อาคารพระเศวตฯ สนามโรงพิธีช้างเผือก" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🏐</div>
          <h3>อาคารพระเศวตฯ สนามโรงพิธีช้างเผือก</h3>
          <p class="place-address">📍 ที่อยู่: สวนสนามช้างเผือก ถนนพิพิธภักดี ตำบลสะเตง อำเภอเมืองยะลา จังหวัดยะลา</p>
          <p>ใช้เป็นสนามแข่งขันวอลเลย์บอล "ยะลาเกมส์" กีฬาเยาวชนแห่งชาติ รอบคัดเลือกภาค 4 พื้นที่สวนยังมีสนามวอลเลย์บอลกลางแจ้ง โทร 073-223666</p>
          <p class="place-info">🕒 สวนเปิด 06:00-20:00 · ⚠️ การใช้ในร่มโปรดตรวจสอบ</p>
          <iframe class="place-map" loading="lazy" title="แผนที่สวนสนามช้างเผือก" src="https://maps.google.com/maps?q=สวนสนามช้างเผือก+ยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=สวนสนามช้างเผือก+ยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
        <div class="card">
          <img class="place-img" src="images/volleyball-tnsu.jpg" alt="ภาพถ่ายจริง: โรงยิมเอนกประสงค์ (วอลเลย์บอล) มหาวิทยาลัยการกีฬาแห่งชาติ วิทยาเขตยะลา" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🏐</div>
          <h3>โรงยิมเอนกประสงค์ (วอลเลย์บอล) มหาวิทยาลัยการกีฬาแห่งชาติ วิทยาเขตยะลา</h3>
          <p class="place-address">📍 ที่อยู่: 129 ถนนเทศบาล 3 ตำบลสะเตง อำเภอเมืองยะลา จังหวัดยะลา</p>
          <p>โรงยิมวอลเลย์บอลในรั้วมหาวิทยาลัยการกีฬาแห่งชาติ วิทยาเขตยะลา โทร 073-212899</p>
          <p class="place-info">🕒 ⚠️ การใช้สนามโปรดติดต่อล่วงหน้า</p>
          <iframe class="place-map" loading="lazy" title="แผนที่มหาวิทยาลัยการกีฬาแห่งชาติ วิทยาเขตยะลา" src="https://maps.google.com/maps?q=มหาวิทยาลัยการกีฬาแห่งชาติ+วิทยาเขตยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=มหาวิทยาลัยการกีฬาแห่งชาติ+วิทยาเขตยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
      </div>
    </section>

    <section class="category" data-category="pingpong">
      <h2 class="category-title">🏓 ปิงปอง (Table Tennis)</h2>
      <div class="cards">
        <div class="card">
          <img class="place-img" src="images/pingpong-tnsu.jpg" alt="ภาพถ่ายจริง: ห้องเรียนเทเบิลเทนนิส มหาวิทยาลัยการกีฬาแห่งชาติ วิทยาเขตยะลา" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🏓</div>
          <h3>ห้องเรียนเทเบิลเทนนิส มหาวิทยาลัยการกีฬาแห่งชาติ วิทยาเขตยะลา</h3>
          <p class="place-address">📍 ที่อยู่: 129 ถนนเทศบาล 3 ตำบลสะเตง อำเภอเมืองยะลา จังหวัดยะลา</p>
          <p>ห้องเรียนเทเบิลเทนนิส (ปิงปอง) ในรั้วมหาวิทยาลัยการกีฬาแห่งชาติ วิทยาเขตยะลา โทร 073-212899</p>
          <p class="place-info">🕒 ⚠️ การใช้บริการโปรดติดต่อล่วงหน้า</p>
          <iframe class="place-map" loading="lazy" title="แผนที่มหาวิทยาลัยการกีฬาแห่งชาติ วิทยาเขตยะลา" src="https://maps.google.com/maps?q=มหาวิทยาลัยการกีฬาแห่งชาติ+วิทยาเขตยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=มหาวิทยาลัยการกีฬาแห่งชาติ+วิทยาเขตยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
      </div>
    </section>

    <section class="category" data-category="tennis">
      <h2 class="category-title">🎾 เทนนิส (Tennis)</h2>
      <div class="cards">
        <div class="card">
          <img class="place-img" src="images/tennis-chang-phueak.jpg" alt="ภาพถ่ายจริง: สนามเทนนิส สวนสนามช้างเผือก" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🎾</div>
          <h3>สนามเทนนิส สวนสนามช้างเผือก</h3>
          <p class="place-address">📍 ที่อยู่: สวนสนามช้างเผือก ถนนพิพิธภักดี ตำบลสะเตง อำเภอเมืองยะลา จังหวัดยะลา</p>
          <p>สนามเทนนิสภายในสวนสาธารณะสนามช้างเผือก ดูแลโดยเทศบาลนครยะลา โทร 073-223666</p>
          <p class="place-info">🕒 เปิดทุกวัน 06:00-20:00 · ⚠️ ค่าจองสนามโปรดตรวจสอบ</p>
          <iframe class="place-map" loading="lazy" title="แผนที่สวนสนามช้างเผือก" src="https://maps.google.com/maps?q=สวนสนามช้างเผือก+ยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=สวนสนามช้างเผือก+ยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
        <div class="card">
          <img class="place-img" src="images/tennis-tnsu.jpg" alt="ภาพถ่ายจริง: สนามเทนนิส มหาวิทยาลัยการกีฬาแห่งชาติ วิทยาเขตยะลา" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🎾</div>
          <h3>สนามเทนนิส มหาวิทยาลัยการกีฬาแห่งชาติ วิทยาเขตยะลา</h3>
          <p class="place-address">📍 ที่อยู่: 129 ถนนเทศบาล 3 ตำบลสะเตง อำเภอเมืองยะลา จังหวัดยะลา</p>
          <p>สนามเทนนิสในรั้วมหาวิทยาลัยการกีฬาแห่งชาติ วิทยาเขตยะลา โทร 073-212899</p>
          <p class="place-info">🕒 ⚠️ การใช้สนามโปรดติดต่อล่วงหน้า</p>
          <iframe class="place-map" loading="lazy" title="แผนที่มหาวิทยาลัยการกีฬาแห่งชาติ วิทยาเขตยะลา" src="https://maps.google.com/maps?q=มหาวิทยาลัยการกีฬาแห่งชาติ+วิทยาเขตยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=มหาวิทยาลัยการกีฬาแห่งชาติ+วิทยาเขตยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
      </div>
    </section>

    <section class="category" data-category="takraw">
      <h2 class="category-title">🤸 เซปักตะกร้อ (Sepak Takraw)</h2>
      <div class="cards">
        <div class="card">
          <img class="place-img" src="images/lan-ban-boeseng.jpg" alt="ภาพถ่ายจริง: ลานกีฬาบ้านบือเส้ง (โรงเรียนบ้านบือเส้ง)" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🤸</div>
          <h3>ลานกีฬาบ้านบือเส้ง (โรงเรียนบ้านบือเส้ง)</h3>
          <p class="place-address">📍 ที่อยู่: หมู่ 1 ตำบลสะเตงนอก อำเภอเมืองยะลา จังหวัดยะลา</p>
          <p>ลานเอนกประสงค์ขนาด 25x35 เมตร ใช้แข่งขันตะกร้อ ฟุตซอล และวอลเลย์บอล (ข้อมูลสำรวจของเทศบาลเมืองสะเตงนอก ปี 2564)</p>
          <p class="place-info">🕒 08:00-18:00 · ⚠️ โปรดติดต่อโรงเรียนก่อนเข้าใช้</p>
          <iframe class="place-map" loading="lazy" title="แผนที่โรงเรียนบ้านบือเส้ง" src="https://maps.google.com/maps?q=โรงเรียนบ้านบือเส้ง+ยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=โรงเรียนบ้านบือเส้ง+ยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
      </div>
    </section>

    <section class="category" data-category="handball">
      <h2 class="category-title">🤾 แฮนด์บอล (Handball)</h2>
      <div class="cards">
        <div class="card">
          <img class="place-img" src="images/samakom-ki-la.jpg" alt="ภาพถ่ายจริง: สมาคมกีฬาแห่งจังหวัดยะลา (สอบถามสนามแฮนด์บอล)" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🤾</div>
          <h3>สมาคมกีฬาแห่งจังหวัดยะลา (สอบถามสนามแฮนด์บอล)</h3>
          <p class="place-address">📍 ที่อยู่: 129/2 ถนนเทศบาล 4 ตำบลสะเตง อำเภอเมือง จังหวัดยะลา 95000</p>
          <p>ยังไม่พบสนามแฮนด์บอลเฉพาะในจังหวัดยะลา ผู้สนใจเล่นหรือตั้งทีม โปรดติดต่อสมาคมกีฬาแห่งจังหวัดยะลา หน่วยงานดูแลกีฬาทุกประเภทในจังหวัด โทร 073-222-762</p>
          <p class="place-info">🕒 ช่วงเวลาทำการ ⚠️ โปรดโทรสอบถามก่อน</p>
          <iframe class="place-map" loading="lazy" title="แผนที่สมาคมกีฬาแห่งจังหวัดยะลา" src="https://maps.google.com/maps?q=สมาคมกีฬาแห่งจังหวัดยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=สมาคมกีฬาแห่งจังหวัดยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
      </div>
    </section>

    <section class="category" data-category="taekwondo">
      <h2 class="category-title">🥋 เทควันโด (Taekwondo)</h2>
      <div class="cards">
        <div class="card">
          <img class="place-img" src="images/taekwondo-gym.jpg" alt="ภาพถ่ายจริง: เทควันโดยิมยะลา (Taekwondo Gym Yala)" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🥋</div>
          <h3>เทควันโดยิมยะลา (Taekwondo Gym Yala)</h3>
          <p class="place-address">📍 ที่อยู่: ตำบลสะเตง อำเภอเมืองยะลา จังหวัดยะลา 95000 (ตำแหน่งแน่นอนโปรดดูแผนที่)</p>
          <p>ยิมสอนเทควันโดสำหรับเด็กและเยาวชน โทร 086-295-2331</p>
          <p class="place-info">🕒 จันทร์-พฤหัส 17:00-20:00, เสาร์-อาทิตย์ 13:00-20:00 หยุดศุกร์ · ⚠️ โปรดโทรตรวจสอบก่อน</p>
          <iframe class="place-map" loading="lazy" title="แผนที่เทควันโดยิมยะลา" src="https://maps.google.com/maps?q=เทควันโดยิมยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=เทควันโดยิมยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
        <div class="card">
          <img class="place-img" src="images/ncb-taekwondo.jpg" alt="ภาพถ่ายจริง: N.C.B Taekwondo" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">🥋</div>
          <h3>N.C.B Taekwondo</h3>
          <p class="place-address">📍 ที่อยู่: 28 ถนนคชเสนีย์ 1 ตำบลสะเตง อำเภอเมืองยะลา จังหวัดยะลา 95000</p>
          <p>สมาคมสอนเทควันโดในตัวเมืองยะลา ติดต่อครูไผ่ 080-693-0704</p>
          <p class="place-info">🕒 พุธ-ศุกร์ 17:30-19:00, เสาร์-อาทิตย์ 16:30-18:30 · ⚠️ โปรดโทรตรวจสอบก่อน</p>
          <iframe class="place-map" loading="lazy" title="แผนที่ N.C.B Taekwondo" src="https://maps.google.com/maps?q=N.C.B+Taekwondo+ยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=N.C.B+Taekwondo+ยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
      </div>
    </section>

    <section class="category" data-category="aerobics">
      <h2 class="category-title">💃 เต้นแอโรบิก (Aerobics)</h2>
      <div class="cards">
        <div class="card">
          <img class="place-img" src="images/sun-witya-ki-la.jpg" alt="ภาพถ่ายจริง: ศูนย์วิทยาศาสตร์การกีฬาและสุขภาพ เทศบาลเมืองสะเตงนอก" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">💃</div>
          <h3>ศูนย์วิทยาศาสตร์การกีฬาและสุขภาพ เทศบาลเมืองสะเตงนอก</h3>
          <p class="place-address">📍 ที่อยู่: ตลาดสดเฉลิมพระเกียรติ หมู่ 4 ตำบลสะเตงนอก อำเภอเมืองยะลา จังหวัดยะลา</p>
          <p>อาคาร 3 ชั้น พร้อมลานเอนกประสงค์ มีลานแอโรบิก ลานกิจกรรมกีฬาและนันทนาการ และศูนย์ฟิตเนสชั้น 3 โทร 073-202-200</p>
          <p class="place-info">🕒 06:00-21:00 · ⚠️ ค่าใช้จ่ายโปรดตรวจสอบ</p>
          <iframe class="place-map" loading="lazy" title="แผนที่ศูนย์วิทยาศาสตร์การกีฬาและสุขภาพ สะเตงนอก" src="https://maps.google.com/maps?q=ศูนย์วิทยาศาสตร์การกีฬาและสุขภาพ+สะเตงนอก&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=ศูนย์วิทยาศาสตร์การกีฬาและสุขภาพ+สะเตงนอก">🗺️ เปิดใน Google Maps</a>
        </div>
        <div class="card">
          <img class="place-img" src="images/sun-yot-chon.jpg" alt="ภาพถ่ายจริง: ศูนย์เยาวชนเทศบาลนครยะลา" loading="lazy" onerror="this.remove()" onload="if(this.nextElementSibling){this.nextElementSibling.remove()}">
          <div class="icon">💃</div>
          <h3>ศูนย์เยาวชนเทศบาลนครยะลา</h3>
          <p class="place-address">📍 ที่อยู่: 160 ถนนสิริราช ตำบลสะเตง อำเภอเมืองยะลา จังหวัดยะลา 95000</p>
          <p>ลานออกกำลังกายของเทศบาลนครยะลา มีกิจกรรมแอโรบิกในช่วงเย็น วิ่ง เดิน และเล่นยิม โทร 073-211686</p>
          <p class="place-info">🕒 เปิดทุกวันตลอด 24 ชั่วโมง · ฟรี</p>
          <iframe class="place-map" loading="lazy" title="แผนที่ศูนย์เยาวชนเทศบาลนครยะลา" src="https://maps.google.com/maps?q=ศูนย์เยาวชนเทศบาลนครยะลา&amp;output=embed"></iframe>
          <a class="map-link" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=ศูนย์เยาวชนเทศบาลนครยะลา">🗺️ เปิดใน Google Maps</a>
        </div>
      </div>
    </section>

    <p class="note">⚠️ ข้อมูลรวบรวมจากเว็บไซต์ทางการของเทศบาลนครยะลา เทศบาลเมืองเบตง และแหล่งอ้างอิงสาธารณะ (ธันวาคม 2569) · การ์ดจะแสดงภาพถ่ายจริงของสถานที่เมื่อมีการเพิ่มไฟล์ภาพ (รายชื่อไฟล์อยู่ที่โฟลเดอร์ webpage/images) · ตำแหน่งจริงดูได้จากแผนที่ในการ์ด · จุดที่ระบุ "โปรดตรวจสอบ" คือข้อมูลที่ยังไม่แน่ใจ โปรดติดต่อสถานที่ก่อนไปใช้บริการ</p>
  </main>

  <footer>
    <p class="footer-brand">🏃 YALA ACTIVE</p>
    <p>สุขภาพดี เริ่มต้นได้ที่ตัวคุณ</p>
    <div class="footer-links">
      <a href="index.html">หน้าแรก</a>
      <a href="index.html#activities">กิจกรรม</a>
      <a href="sports.html">กีฬา</a>
      <a href="locations.html">สถานที่ออกกำลังกาย</a>
      <a href="index.html#about">เกี่ยวกับเรา</a>
    </div>
    <p class="copyright">© 2026 YALA ACTIVE · จัดทำโดยนักเรียนค่ายสร้างเว็บ จังหวัดยะลา</p>
  </footer>
  <button id="top-button" aria-label="กลับขึ้นด้านบน">↑</button>
  <script src="script.js"></script>
</body>
</html>
', 'text/html; charset=utf-8', now())
on conflict (path) do update set kind = excluded.kind, title = excluded.title, content = excluded.content, content_type = excluded.content_type, synced_at = excluded.synced_at;

insert into public.site_files (path, kind, title, content, content_type, synced_at) values ('running.html', 'page', 'วิธีการวิ่งให้ถูกวิธี - YALA ACTIVE', '<!doctype html>
<html lang="th">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>วิธีการวิ่งให้ถูกวิธี - YALA ACTIVE</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <a class="skip-link" href="#main">ข้ามไปเนื้อหาหลัก</a>
  <nav aria-label="เมนูหลัก">
    <a class="brand" href="index.html">🏃 YALA <span>ACTIVE</span></a>
    <div class="menu">
      <a href="index.html">หน้าแรก</a>
      <a href="index.html#activities">กิจกรรม</a>
      <a href="walking.html">เดิน</a>
      <a href="sports.html">กีฬา</a>
      <a href="locations.html">สถานที่ออกกำลังกาย</a>
      <a href="index.html#stats">สถิติ</a>
      <a href="index.html#about">เกี่ยวกับเรา</a>
      <a href="login.html">เข้าสู่ระบบ</a>
      <a class="cta" href="index.html#join">เริ่มต้นเลย</a>
    </div>
  </nav>

  <main id="main">
    <section class="page-hero" id="running">
      <h2>วิธีการวิ่งให้ถูกวิธี</h2>
      <p class="subtitle">เลือกแบบการวิ่งที่เหมาะกับคุณ เริ่มต้นอย่างไรให้ปลอดภัย และท่าทางที่ถูกต้อง</p>
    </section>

    <section class="category">
      <h2 class="category-title">🏃 วิ่งแบบไหนดี เลือกให้เหมาะกับตัวเอง</h2>
      <div class="cards">
        <div class="card">
          <div class="icon">🐢</div>
          <h3>จ็อกกิ้ง (วิ่งเหยาะ)<span class="sport-name-en">Jogging</span></h3>
          <p class="sport-field">วิ่งช้าๆ สบายๆ ในจังหวะที่ยังพูดคุยได้ ไม่เหนื่อยหอบ วิ่งได้นาน 20-40 นาที</p>
          <p class="sport-field"><strong>เหมาะกับ:</strong> มือใหม่ ผู้ที่อยากลดน้ำหนัก และการวิ่งเพื่อสุขภาพทั่วไป</p>
        </div>
        <div class="card">
          <div class="icon">🛣️</div>
          <h3>วิ่งระยะไกล<span class="sport-name-en">Long Slow Distance</span></h3>
          <p class="sport-field">วิ่งระยะไกลในจังหวะคงที่ต่ำถึงปานกลาง เช่น 5-10 กิโลเมตร รักษาจังหวะหายใจสม่ำเสมอ</p>
          <p class="sport-field"><strong>เหมาะกับ:</strong> ผู้ที่วิ่งประจำแล้ว อยากสร้างความอดทนและทำสถิติที่ดีขึ้น</p>
        </div>
        <div class="card">
          <div class="icon">⚡</div>
          <h3>วิ่งอินเทอร์วัล<span class="sport-name-en">Interval Training</span></h3>
          <p class="sport-field">สลับวิ่งเร็ว 1-2 นาที กับเดินหรือวิ่งช้า 1-2 นาที ทำสลับกัน 6-10 รอบ</p>
          <p class="sport-field"><strong>เหมาะกับ:</strong> ผู้ที่อยากเผาผลาญพลังงานสูงและเพิ่มความเร็วในเวลาสั้น</p>
        </div>
        <div class="card">
          <div class="icon">💨</div>
          <h3>วิ่งสปรินต์<span class="sport-name-en">Sprint</span></h3>
          <p class="sport-field">วิ่งเต็มความสามารถในระยะสั้น 50-200 เมตร พักให้หายใจก่อนวิ่งชุดถัดไป</p>
          <p class="sport-field"><strong>เหมาะกับ:</strong> ผู้ที่อยากสร้างกำลังกล้ามเนื้อและความเร็วแบบระเบิด</p>
        </div>
        <div class="card">
          <div class="icon">⛰️</div>
          <h3>วิ่งเทรล<span class="sport-name-en">Trail Running</span></h3>
          <p class="sport-field">วิ่งในเส้นทางธรรมชาติ ดินลูกรัง หรือเชิงเขา สนุกเหมือนผจญภัย แต่ต้องระวังพื้นที่ลื่น</p>
          <p class="sport-field"><strong>เหมาะกับ:</strong> ผู้ที่อยากสัมผัสธรรมชาติและมีพื้นฐานวิ่งมาก่อน</p>
        </div>
        <div class="card">
          <div class="icon">🏋️</div>
          <h3>วิ่งบนลู่<span class="sport-name-en">Treadmill</span></h3>
          <p class="sport-field">วิ่งในร่มบนลู่วิ่ง ปรับความเร็วและความชันได้ตามต้องการ ฝนตกก็วิ่งได้</p>
          <p class="sport-field"><strong>เหมาะกับ:</strong> ผู้ที่เริ่มต้น อยากควบคุมจังหวะ หรือไม่มีเวลาออกไปข้างนอก</p>
        </div>
      </div>
    </section>

    <section class="category">
      <h2 class="category-title">🌱 มือใหม่เริ่มอย่างไร (แผนเดิน-วิ่งสลับ)</h2>
      <div class="cards">
        <div class="card">
          <div class="icon">1️⃣</div>
          <h3>สัปดาห์ที่ 1-2</h3>
          <p class="sport-field">เดิน 4 นาที แล้ววิ่งเหยาะ 1 นาที ทำสลับกัน 6-8 รอบ สัปดาห์ละ 3 ครั้ง</p>
        </div>
        <div class="card">
          <div class="icon">2️⃣</div>
          <h3>สัปดาห์ที่ 3-4</h3>
          <p class="sport-field">เดิน 2 นาที วิ่ง 2 นาที สลับกัน 6-8 รอบ ร่างกายจะเริ่มคุ้นกับการวิ่ง</p>
        </div>
        <div class="card">
          <div class="icon">3️⃣</div>
          <h3>สัปดาห์ที่ 5-6</h3>
          <p class="sport-field">เดิน 1 นาที วิ่ง 4 นาที หรือลองวิ่งต่อเนื่อง 15-20 นาทีไม่หยุด</p>
        </div>
        <div class="card">
          <div class="icon">4️⃣</div>
          <h3>หลังจากนั้น</h3>
          <p class="sport-field">วิ่งต่อเนื่อง 20-30 นาทีได้ แล้วค่อยๆ เพิ่มระยะหรือเวลาทีละน้อย ไม่เกินสัปดาห์ละ 10%</p>
        </div>
      </div>
    </section>

    <section class="category">
      <h2 class="category-title">🧍 ท่าทางวิ่งที่ถูกต้อง</h2>
      <div class="cards">
        <div class="card">
          <div class="icon">👀</div>
          <h3>สายตามองไปข้างหน้า</h3>
          <p class="sport-field">ไม่ก้มมองพื้น ไม่เงยจนเหยียดคอ คอและบ่าเป็นธรรมชาติ ผ่อนคลาย</p>
        </div>
        <div class="card">
          <div class="icon">💪</div>
          <h3>แขนแกว่งเป็นจังหวะ</h3>
          <p class="sport-field">งอศอกประมาณ 90 องศา แกว่งไปข้างหน้า-หลังตามจังหวะก้าว ไม่กางออกข้าง</p>
        </div>
        <div class="card">
          <div class="icon">🦶</div>
          <h3>ลงเท้ากลางเท้า</h3>
          <p class="sport-field">ลงน้ำหนักกลางเท้าแล้วผลักด้วยปลายเท้า ก้าวไม่ยาวเกินไป ให้เท้าอยู่ใต้ตัว</p>
        </div>
        <div class="card">
          <div class="icon">🫁</div>
          <h3>หายใจเป็นจังหวะ</h3>
          <p class="sport-field">หายใจเข้า-ออกสม่ำเสมอ เช่น เข้า 2 จังหวะ ออก 2 จังหวะ หายใจทั้งจมูกและปากได้</p>
        </div>
      </div>
    </section>

    <section class="category">
      <h2 class="category-title">⚠️ ข้อควรระวังก่อนออกวิ่ง</h2>
      <div class="cards">
        <div class="card">
          <div class="icon">🔥</div>
          <h3>อบอุ่นร่างกายก่อนเสมอ</h3>
          <p class="sport-field">เดินเร็วหรือยืดกล้ามเนื้อ 5-10 นาทีก่อนวิ่ง และยืดคลายอีกครั้งหลังวิ่ง</p>
        </div>
        <div class="card">
          <div class="icon">👟</div>
          <h3>รองเท้าพอดีกับเท้า</h3>
          <p class="sport-field">เลือกรองเท้าวิ่งที่รองรับแรงกระแทก สวมถุงเท้า ผูกเชือกให้แน่นพอดี</p>
        </div>
        <div class="card">
          <div class="icon">💧</div>
          <h3>ดื่มน้ำก่อน-หลังวิ่ง</h3>
          <p class="sport-field">ดื่มน้ำ 1-2 แก้วก่อนออกวิ่ง และเติมน้ำหลังวิ่ง หากวิ่งนานเกิน 1 ชั่วโมงควรจิบน้ำระหว่างทาง</p>
        </div>
        <div class="card">
          <div class="icon">🕐</div>
          <h3>เลือกเวลาที่อากาศดี</h3>
          <p class="sport-field">วิ่งเช้ามื้อหรือช่วงเย็น หลีกเลี่ยงแดดจัดตอนเที่ยง และฝนตกหนัก</p>
        </div>
        <div class="card">
          <div class="icon">🩹</div>
          <h3>เจ็บให้หยุดทันที</h3>
          <p class="sport-field">ถ้าเจ็บหน้าอก ปวดข้อเท้า หรือเวียนหัวผิดปกติ ให้หยุดพัก ถ้าไม่ดีขึ้นควรพบแพทย์</p>
        </div>
      </div>
    </section>

    <p class="note">พร้อมออกวิ่งแล้วใช่ไหม · ดูสนามและเส้นทางวิ่งใกล้บ้านได้ที่ <a href="locations.html">หน้าสถานที่ออกกำลังกาย</a> · กลับไป <a href="index.html">หน้าแรก</a></p>
  </main>

  <footer>
    <p class="footer-brand">🏃 YALA ACTIVE</p>
    <p>สุขภาพดี เริ่มต้นได้ที่ตัวคุณ</p>
    <div class="footer-links">
      <a href="index.html">หน้าแรก</a>
      <a href="index.html#activities">กิจกรรม</a>
      <a href="sports.html">กีฬา</a>
      <a href="locations.html">สถานที่ออกกำลังกาย</a>
      <a href="index.html#about">เกี่ยวกับเรา</a>
    </div>
    <p class="copyright">© 2026 YALA ACTIVE · จัดทำโดยนักเรียนค่ายสร้างเว็บ จังหวัดยะลา</p>
  </footer>
  <button id="top-button" aria-label="กลับขึ้นด้านบน">↑</button>
  <script src="script.js"></script>
</body>
</html>
', 'text/html; charset=utf-8', now())
on conflict (path) do update set kind = excluded.kind, title = excluded.title, content = excluded.content, content_type = excluded.content_type, synced_at = excluded.synced_at;

insert into public.site_files (path, kind, title, content, content_type, synced_at) values ('cycling.html', 'page', 'วิธีการปั่นจักรยานให้ถูกวิธี - YALA ACTIVE', '<!doctype html>
<html lang="th">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>วิธีการปั่นจักรยานให้ถูกวิธี - YALA ACTIVE</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <a class="skip-link" href="#main">ข้ามไปเนื้อหาหลัก</a>
  <nav aria-label="เมนูหลัก">
    <a class="brand" href="index.html">🏃 YALA <span>ACTIVE</span></a>
    <div class="menu">
      <a href="index.html">หน้าแรก</a>
      <a href="index.html#activities">กิจกรรม</a>
      <a href="walking.html">เดิน</a>
      <a href="sports.html">กีฬา</a>
      <a href="locations.html">สถานที่ออกกำลังกาย</a>
      <a href="index.html#stats">สถิติ</a>
      <a href="index.html#about">เกี่ยวกับเรา</a>
      <a href="login.html">เข้าสู่ระบบ</a>
      <a class="cta" href="index.html#join">เริ่มต้นเลย</a>
    </div>
  </nav>

  <main id="main">
    <section class="page-hero" id="cycling">
      <h2>วิธีการปั่นจักรยานให้ถูกวิธี</h2>
      <p class="subtitle">เลือกแบบการปั่นที่เหมาะกับคุณ ตั้งรถให้ถูกสรีระ และปั่นอย่างปลอดภัย</p>
    </section>

    <section class="category">
      <h2 class="category-title">🚴 ปั่นแบบไหนดี เลือกให้เหมาะกับตัวเอง</h2>
      <div class="cards">
        <div class="card">
          <div class="icon">🌳</div>
          <h3>ปั่นเหยาะเพื่อสุขภาพ<span class="sport-name-en">Recreational Cycling</span></h3>
          <p class="sport-field">ปั่นสบายๆ ในจังหวะที่ยังพูดคุยได้ 20-30 นาทีต่อครั้ง เหมาะกับทุกคน</p>
          <p class="sport-field"><strong>เหมาะกับ:</strong> มือใหม่ ครอบครัว และผู้ที่อยากขยับร่างกายแบบไม่กระแทกข้อ</p>
        </div>
        <div class="card">
          <div class="icon">🚴‍♂️</div>
          <h3>ปั่นถนน<span class="sport-name-en">Road Cycling</span></h3>
          <p class="sport-field">ใช้จักรยานถนนล้อเล็ก ปั่นด้วยความเร็วสม่ำเสมอบนทางเรียบ ระยะ 20-60 กิโลเมตร</p>
          <p class="sport-field"><strong>เหมาะกับ:</strong> ผู้ที่ชอบความเร็ว อยากสร้างความอดทนและขาที่แข็งแรง</p>
        </div>
        <div class="card">
          <div class="icon">⛰️</div>
          <h3>ปั่นภูเขา<span class="sport-name-en">Mountain Biking</span></h3>
          <p class="sport-field">ปั่นบนเส้นทางดินลูกรัง มีโคลงเล็กน้อย สนุกเหมือนผจญภัยกลางธรรมชาติ</p>
          <p class="sport-field"><strong>เหมาะกับ:</strong> ผู้ที่ชอบทางลงเขา-ขึ้นเขาและมีทักษะควบคุมรถขั้นพื้นฐาน</p>
        </div>
        <div class="card">
          <div class="icon">🏠</div>
          <h3>ปั่นจักรยานสถานี<span class="sport-name-en">Stationary Bike</span></h3>
          <p class="sport-field">ปั่นในร่มบนจักรยานสถานี ปรับระดับความหนักได้ ฝนตกก็ปั่นได้ทุกวัน</p>
          <p class="sport-field"><strong>เหมาะกับ:</strong> มือใหม่ ผู้ที่กลัวรถยนต์ หรือออกกำลังในฟิตเนส</p>
        </div>
        <div class="card">
          <div class="icon">⚡</div>
          <h3>ปั่นอินเทอร์วัล<span class="sport-name-en">Cycling Intervals</span></h3>
          <p class="sport-field">สลับปั่นเร็ว 1-2 นาที กับปั่นช้า 2-3 นาที ทำ 6-10 รอบ เผาผลาญพลังงานสูง</p>
          <p class="sport-field"><strong>เหมาะกับ:</strong> ผู้ที่มีเวลาน้อยแต่อยากได้ผลแบบเข้มข้น</p>
        </div>
        <div class="card">
          <div class="icon">🛣️</div>
          <h3>ปั่นทางไกล<span class="sport-name-en">Long Ride</span></h3>
          <p class="sport-field">ปั่นต่อเนื่อง 30 กิโลเมตรขึ้นไปในจังหวะสบาย เติมพลังด้วยน้ำและขนมระหว่างทาง</p>
          <p class="sport-field"><strong>เหมาะกับ:</strong> ผู้ที่ปั่นประจำแล้ว อยากท้าทายระยะไกลขึ้นเรื่อยๆ</p>
        </div>
      </div>
    </section>

    <section class="category">
      <h2 class="category-title">🌱 มือใหม่เริ่มอย่างไร</h2>
      <div class="cards">
        <div class="card">
          <div class="icon">1️⃣</div>
          <h3>สัปดาห์ที่ 1-2</h3>
          <p class="sport-field">ปั่นเหยาะระดับเบา 15-20 นาที สัปดาห์ละ 3 ครั้ง ให้ร่างกายคุ้นกับการนั่งโซ่</p>
        </div>
        <div class="card">
          <div class="icon">2️⃣</div>
          <h3>สัปดาห์ที่ 3-4</h3>
          <p class="sport-field">เพิ่มเวลาเป็น 25-30 นาที เกียร์หนักขึ้นหนึ่งระดับ รักษาจังหวะเหยียบสม่ำเสมอ</p>
        </div>
        <div class="card">
          <div class="icon">3️⃣</div>
          <h3>สัปดาห์ที่ 5-6</h3>
          <p class="sport-field">ปั่น 40 นาที ระดับกลาง (ยังพูดเป็นคำๆ ได้) เริ่มลองปั่นระยะ 8-10 กิโลเมตร</p>
        </div>
        <div class="card">
          <div class="icon">4️⃣</div>
          <h3>หลังจากนั้น</h3>
          <p class="sport-field">ลองปั่นไกล 15-20 กิโลเมตร แล้วค่อยๆ เพิ่มระยะทีละน้อย ไม่เกินสัปดาห์ละ 10%</p>
        </div>
      </div>
    </section>

    <section class="category">
      <h2 class="category-title">🧍 ตั้งรถและท่านั่งให้ถูกสรีระ</h2>
      <div class="cards">
        <div class="card">
          <div class="icon">🪑</div>
          <h3>ความสูงของเบาะ</h3>
          <p class="sport-field">นั่งบนเบาะแล้วเหยียบจานชิดล่างสุด ขาเหยียดเกือบตรงแต่ไม่ตึง เข่าไม่งอมาก</p>
        </div>
        <div class="card">
          <div class="icon">🧍</div>
          <h3>ท่านั่งสบาย</h3>
          <p class="sport-field">น้ำหนักกระจายทั้งเบาะและแฮนด์ ก้มตัวเล็กน้อย ไม่ห่อตัวจนหลังและคอเมื่อย</p>
        </div>
        <div class="card">
          <div class="icon">✋</div>
          <h3>มือและข้อศอก</h3>
          <p class="sport-field">จับแฮนด์หลวมๆ ไม่กำแน่น งอข้อศอกเล็กน้อยเพื่อดูดซับแรงสั่นจากถนน</p>
        </div>
        <div class="card">
          <div class="icon">🦶</div>
          <h3>การเหยียบจาน</h3>
          <p class="sport-field">เหยียบวนกลมๆ สม่ำเสมอ เหยียบเร็วครั้งละน้อย (คาเด้นซ์ 70-90 รอบ/นาที) ดีกว่าออกแรงดันหนักๆ</p>
        </div>
      </div>
    </section>

    <section class="category">
      <h2 class="category-title">⚠️ ข้อควรระวังก่อนออกปั่น</h2>
      <div class="cards">
        <div class="card">
          <div class="icon">🛡️</div>
          <h3>สวมหมวกกันน็อคทุกครั้ง</h3>
          <p class="sport-field">หมวกต้องรัดแน่นพอดี ปรับสายรัดใต้คาง ช่วยลดการบาดเจ็บที่ศีรษะได้มาก</p>
        </div>
        <div class="card">
          <div class="icon">🔧</div>
          <h3>เช็กรถก่อนออกเดินทาง</h3>
          <p class="sport-field">เช็กลมยาง เบรก และโซ่ทุกครั้ง และตั้งไฟหน้า-ไฟหลังหากปั่นช่วงมืด</p>
        </div>
        <div class="card">
          <div class="icon">🚨</div>
          <h3>ปฏิบัติตามกฎจราจร</h3>
          <p class="sport-field">ปั่นชิดขอบทาง ให้สัญญาณมือก่อนเลี้ยว สวมเสื้อสะท้อนแสงให้รถเห็นชัด</p>
        </div>
        <div class="card">
          <div class="icon">💧</div>
          <h3>ดื่มน้ำและอบอุ่นร่างกาย</h3>
          <p class="sport-field">ยืดขา 5-10 นาทีก่อนปั่น พกน้ำติดตัวเสมอ และพักยืดคลายหลังปั่นเสร็จ</p>
        </div>
        <div class="card">
          <div class="icon">🩹</div>
          <h3>เจ็บให้หยุดทันที</h3>
          <p class="sport-field">ถ้าเข่า ก้น หรือข้อมือเจ็บผิดปกติ ให้หยุดพักและปรับตำแหน่งรถ ถ้าไม่ดีขึ้นควรพบแพทย์</p>
        </div>
      </div>
    </section>

    <p class="note">พร้อมออกปั่นแล้วใช่ไหม · ดูเส้นทางและสถานที่ปั่นใกล้บ้านได้ที่ <a href="locations.html">หน้าสถานที่ออกกำลังกาย</a> · กลับไป <a href="index.html">หน้าแรก</a></p>
  </main>

  <footer>
    <p class="footer-brand">🏃 YALA ACTIVE</p>
    <p>สุขภาพดี เริ่มต้นได้ที่ตัวคุณ</p>
    <div class="footer-links">
      <a href="index.html">หน้าแรก</a>
      <a href="index.html#activities">กิจกรรม</a>
      <a href="sports.html">กีฬา</a>
      <a href="locations.html">สถานที่ออกกำลังกาย</a>
      <a href="index.html#about">เกี่ยวกับเรา</a>
    </div>
    <p class="copyright">© 2026 YALA ACTIVE · จัดทำโดยนักเรียนค่ายสร้างเว็บ จังหวัดยะลา</p>
  </footer>
  <button id="top-button" aria-label="กลับขึ้นด้านบน">↑</button>
  <script src="script.js"></script>
</body>
</html>
', 'text/html; charset=utf-8', now())
on conflict (path) do update set kind = excluded.kind, title = excluded.title, content = excluded.content, content_type = excluded.content_type, synced_at = excluded.synced_at;

insert into public.site_files (path, kind, title, content, content_type, synced_at) values ('fitness.html', 'page', 'วิธีการออกกำลังกายฟิตเนสให้ถูกวิธี - YALA ACTIVE', '<!doctype html>
<html lang="th">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>วิธีการออกกำลังกายฟิตเนสให้ถูกวิธี - YALA ACTIVE</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <a class="skip-link" href="#main">ข้ามไปเนื้อหาหลัก</a>
  <nav aria-label="เมนูหลัก">
    <a class="brand" href="index.html">🏃 YALA <span>ACTIVE</span></a>
    <div class="menu">
      <a href="index.html">หน้าแรก</a>
      <a href="index.html#activities">กิจกรรม</a>
      <a href="walking.html">เดิน</a>
      <a href="sports.html">กีฬา</a>
      <a href="locations.html">สถานที่ออกกำลังกาย</a>
      <a href="index.html#stats">สถิติ</a>
      <a href="index.html#about">เกี่ยวกับเรา</a>
      <a href="login.html">เข้าสู่ระบบ</a>
      <a class="cta" href="index.html#join">เริ่มต้นเลย</a>
    </div>
  </nav>

  <main id="main">
    <section class="page-hero" id="fitness">
      <h2>วิธีการออกกำลังกายฟิตเนสให้ถูกวิธี</h2>
      <p class="subtitle">เลือกแบบการฝึกที่เหมาะกับคุณ เริ่มต้นอย่างไรให้ปลอดภัย และทำท่าอย่างถูกต้อง</p>
    </section>

    <section class="category">
      <h2 class="category-title">💪 ออกกำลังแบบไหนดี เลือกให้เหมาะกับตัวเอง</h2>
      <div class="cards">
        <div class="card">
          <div class="icon">🏋️</div>
          <h3>เวทเทรนนิ่ง<span class="sport-name-en">Weight Training</span></h3>
          <p class="sport-field">ฝึกด้วยเครื่องยิมหรือดัมเบล ทีละกล้ามเนื้อกลุ่ม สร้างกำลังและกระดูกที่แข็งแรง</p>
          <p class="sport-field"><strong>เหมาะกับ:</strong> ทุกคน โดยเฉพาะวัยเรียนและผู้อยากมีกล้ามเนื้อที่ดี</p>
        </div>
        <div class="card">
          <div class="icon">💓</div>
          <h3>คาร์ดิโอเครื่อง<span class="sport-name-en">Cardio Machines</span></h3>
          <p class="sport-field">ลู่วิ่ง จักรยานสถานี หรืออีลิปติคอล 20-40 นาที เสริมหัวใจ ปอด และเผาผลาญไขมัน</p>
          <p class="sport-field"><strong>เหมาะกับ:</strong> ผู้ที่อยากลดน้ำหนักและเสริมสมรรถภาพหัวใจ</p>
        </div>
        <div class="card">
          <div class="icon">🤸</div>
          <h3>บอดี้เวท<span class="sport-name-en">Bodyweight Training</span></h3>
          <p class="sport-field">พุชอัพ สควอต ซิตอัพ แพลงก์ ใช้น้ำหนักตัวเอง ไม่ต้องมีอุปกรณ์ ทำได้ทุกที่</p>
          <p class="sport-field"><strong>เหมาะกับ:</strong> มือใหม่และผู้ที่ฝึกที่บ้านหรือลานกลางแจ้ง</p>
        </div>
        <div class="card">
          <div class="icon">💃</div>
          <h3>คลาสกลุ่ม<span class="sport-name-en">Group Classes</span></h3>
          <p class="sport-field">แอโรบิก ซุมบ้า หรือมวยจีนจีนชัง มีครูนำและเพื่อนฝึกด้วยกัน สนุกไม่น่าเบื่อ</p>
          <p class="sport-field"><strong>เหมาะกับ:</strong> ผู้ที่ชอบบรรยากาศกลุ่มและอยากมีกำลังใจจากเพื่อน</p>
        </div>
        <div class="card">
          <div class="icon">🧘</div>
          <h3>ยืดเหยียดและโยคะ<span class="sport-name-en">Stretching &amp; Yoga</span></h3>
          <p class="sport-field">คลายกล้ามเนื้อ เพิ่มความยืดหยุ่น ลดความเครียด เหมาะทั้งก่อนและหลังการฝึกหนัก</p>
          <p class="sport-field"><strong>เหมาะกับ:</strong> ทุกวัย โดยเฉพาะผู้ที่นั่งทำงาน-เรียนมาทั้งวัน</p>
        </div>
        <div class="card">
          <div class="icon">⚡</div>
          <h3>เฮียร์ท (HIIT)<span class="sport-name-en">High-Intensity Interval Training</span></h3>
          <p class="sport-field">ออกแรงหนัก 20-40 วินาที สลับพัก 10-20 วินาที รวม 15-20 นาที เผาผลาญสูง</p>
          <p class="sport-field"><strong>เหมาะกับ:</strong> ผู้ที่มีพื้นฐานแล้วและมีเวลาน้อย</p>
        </div>
      </div>
    </section>

    <section class="category">
      <h2 class="category-title">🌱 มือใหม่เริ่มอย่างไร</h2>
      <div class="cards">
        <div class="card">
          <div class="icon">1️⃣</div>
          <h3>สัปดาห์ที่ 1-2</h3>
          <p class="sport-field">เรียนรู้วิธีใช้เครื่อง ฝึกท่าพื้นฐานเบาๆ ทุกท่า 2-3 เซต ๆ ละ 12 ครั้ง</p>
        </div>
        <div class="card">
          <div class="icon">2️⃣</div>
          <h3>สัปดาห์ที่ 3-4</h3>
          <p class="sport-field">เน้นท่าหลัก 3 ท่า: สควอต (ขา) ดันอก (อก) ดึง (หลัง) เพิ่มน้ำหนักเล็กน้อย</p>
        </div>
        <div class="card">
          <div class="icon">3️⃣</div>
          <h3>สัปดาห์ที่ 5-6</h3>
          <p class="sport-field">ออกกำลัง 3 วันต่อสัปดาห์ สลับวันเวทกับวันคาร์ดิโอ 20-30 นาที</p>
        </div>
        <div class="card">
          <div class="icon">4️⃣</div>
          <h3>หลังจากนั้น</h3>
          <p class="sport-field">จดบันทึกการฝึกทุกครั้ง เมื่อทำได้ครบทุกเซต ค่อยเพิ่มน้ำหนักทีละน้อย</p>
        </div>
      </div>
    </section>

    <section class="category">
      <h2 class="category-title">🧍 หลักการทำท่าให้ถูกต้อง</h2>
      <div class="cards">
        <div class="card">
          <div class="icon">🔥</div>
          <h3>อบอุ่นร่างกายก่อนเสมอ</h3>
          <p class="sport-field">เดินเร็วหรือปั่นจักรยานเบาๆ 5-10 นาที ก่อนเริ่มฝึกท่าหนัก</p>
        </div>
        <div class="card">
          <div class="icon">🐢</div>
          <h3>ทำช้าๆ คุมท่าตลอด</h3>
          <p class="sport-field">ขยับช้าและควบคุมได้ทั้งขาขึ้น-ลง ไม่แกว่งตัวหรือเอาแรงหวด ดีกว่าทำเร็วแต่ผิดท่า</p>
        </div>
        <div class="card">
          <div class="icon">🫁</div>
          <h3>หายใจให้ถูกจังหวะ</h3>
          <p class="sport-field">หายใจออกตอนออกแรง (ยกขึ้น/ดันขึ้น) หายใจเข้าตอนคลายแรง ไม่กลั้นหายใจ</p>
        </div>
        <div class="card">
          <div class="icon">➕</div>
          <h3>เพิ่มน้ำหนักทีละน้อย</h3>
          <p class="sport-field">เริ่มจากเบาที่สุดที่ทำท่าถูกได้ครบเซต แล้วค่อยเพิ่มขีดละน้อยอย่างรอบคอบ</p>
        </div>
      </div>
    </section>

    <section class="category">
      <h2 class="category-title">⚠️ ข้อควรระวังในการฝึก</h2>
      <div class="cards">
        <div class="card">
          <div class="icon">🙋</div>
          <h3>ไม่แน่ใจให้ถามเทรนเนอร์</h3>
          <p class="sport-field">ก่อนใช้เครื่องยิมครั้งแรก ให้เทรนเนอร์แนะนำวิธีใช้และตั้งค่าให้เหมาะกับตัวเรา</p>
        </div>
        <div class="card">
          <div class="icon">🕐</div>
          <h3>พักกล้ามเนื้อให้พอ</h3>
          <p class="sport-field">กล้ามเนื้อกลุ่มเดิมควรพักประมาณ 48 ชั่วโมงก่อนฝึกซ้ำ สลับกลุ่มวันอื่นแทน</p>
        </div>
        <div class="card">
          <div class="icon">💧</div>
          <h3>ดื่มน้ำระหว่างฝึก</h3>
          <p class="sport-field">จิบน้ำทุก 15-20 นาที และเติมพลังด้วยอาหารที่มีโปรตีนหลังฝึกเสร็จ</p>
        </div>
        <div class="card">
          <div class="icon">🧹</div>
          <h3>มีมารยาทในฟิตเนส</h3>
          <p class="sport-field">เช็ดเครื่องหลังใช้ เก็บดัมเบลเข้าที่ และผ่อนปรอทให้ผู้อื่นใช้ระหว่างเซต</p>
        </div>
        <div class="card">
          <div class="icon">🩹</div>
          <h3>เจ็บผิดปกติให้หยุด</h3>
          <p class="sport-field">ปวดกล้ามเนื้อหลังฝึกเป็นเรื่องปกติ แต่ถ้าเจ็บข้อ เจ็บหน้าอก หรือเวียนหัว ให้หยุดทันที</p>
        </div>
      </div>
    </section>

    <p class="note">พร้อมเริ่มฝึกแล้วใช่ไหม · ดูฟิตเนสและลานออกกำลังกายใกล้บ้านได้ที่ <a href="locations.html">หน้าสถานที่ออกกำลังกาย</a> · กลับไป <a href="index.html">หน้าแรก</a></p>
  </main>

  <footer>
    <p class="footer-brand">🏃 YALA ACTIVE</p>
    <p>สุขภาพดี เริ่มต้นได้ที่ตัวคุณ</p>
    <div class="footer-links">
      <a href="index.html">หน้าแรก</a>
      <a href="index.html#activities">กิจกรรม</a>
      <a href="sports.html">กีฬา</a>
      <a href="locations.html">สถานที่ออกกำลังกาย</a>
      <a href="index.html#about">เกี่ยวกับเรา</a>
    </div>
    <p class="copyright">© 2026 YALA ACTIVE · จัดทำโดยนักเรียนค่ายสร้างเว็บ จังหวัดยะลา</p>
  </footer>
  <button id="top-button" aria-label="กลับขึ้นด้านบน">↑</button>
  <script src="script.js"></script>
</body>
</html>
', 'text/html; charset=utf-8', now())
on conflict (path) do update set kind = excluded.kind, title = excluded.title, content = excluded.content, content_type = excluded.content_type, synced_at = excluded.synced_at;

insert into public.site_files (path, kind, title, content, content_type, synced_at) values ('login.html', 'page', 'เข้าสู่ระบบและบัญชีของฉัน - YALA ACTIVE', '<!doctype html>
<html lang="th">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>เข้าสู่ระบบและบัญชีของฉัน - YALA ACTIVE</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <a class="skip-link" href="#main">ข้ามไปเนื้อหาหลัก</a>
  <nav aria-label="เมนูหลัก">
    <a class="brand" href="index.html">🏃 YALA <span>ACTIVE</span></a>
    <div class="menu">
      <a href="index.html">หน้าแรก</a>
      <a href="index.html#activities">กิจกรรม</a>
      <a href="walking.html">เดิน</a>
      <a href="sports.html">กีฬา</a>
      <a href="locations.html">สถานที่ออกกำลังกาย</a>
      <a href="index.html#stats">สถิติ</a>
      <a href="index.html#about">เกี่ยวกับเรา</a>
      <a href="login.html" aria-current="page">เข้าสู่ระบบ</a>
      <a class="cta" href="index.html#join">เริ่มต้นเลย</a>
    </div>
  </nav>

  <main id="main">
    <section class="page-hero" id="account">
      <h2>เข้าสู่ระบบและบัญชีของฉัน</h2>
      <p class="subtitle">เข้าสู่ระบบด้วย Supabase Auth เพื่อจัดการข้อมูลส่วนตัว บันทึกประวัติการออกกำลังกาย และดูสถิติการเดินย้อนหลัง</p>
    </section>

    <section id="auth-section" class="auth-box">
      <form id="login-form" class="auth-form">
        <h3>🔑 เข้าสู่ระบบ</h3>
        <label for="login-email">อีเมล</label>
        <input id="login-email" name="email" type="email" autocomplete="email" required>
        <label for="login-password">รหัสผ่าน</label>
        <input id="login-password" name="password" type="password" autocomplete="current-password" required>
        <button class="btn-primary" type="submit">เข้าสู่ระบบ</button>
        <p class="auth-message" id="login-message" role="status"></p>
        <p class="auth-links">
          <a href="register.html">📝 ยังไม่มีบัญชี? สมัครสมาชิก</a>
          <a href="forgot-password.html">❓ ลืมรหัสผ่าน</a>
        </p>
      </form>
    </section>

    <section id="account-section" hidden>
      <div class="account-head">
        <div>
          <p class="account-status">🔓 ตรวจสอบสถานะแล้ว: เข้าสู่ระบบอยู่</p>
          <h2>สวัสดี <span id="welcome-name"></span> 👋</h2>
          <p class="account-email" id="account-email"></p>
        </div>
        <button id="logout-button" type="button" class="btn-ghost">🚪 ออกจากระบบ</button>
      </div>

      <div class="account-grid">
        <form id="profile-form" class="auth-form card">
          <h3>✏️ แก้ไขข้อมูลส่วนตัว</h3>
          <label for="profile-name">ชื่อ-นามสกุล</label>
          <input id="profile-name" name="name" type="text" maxlength="80" required>
          <label for="profile-birthdate">วันเกิด</label>
          <input id="profile-birthdate" name="birthDate" type="date">
          <label for="profile-weight">น้ำหนัก (กิโลกรัม)</label>
          <input id="profile-weight" name="weight" type="number" min="1" max="500" step="0.1">
          <label for="profile-height">ส่วนสูง (เซนติเมตร)</label>
          <input id="profile-height" name="height" type="number" min="30" max="300" step="0.1">
          <label for="profile-goal">เป้าหมายการออกกำลังกาย</label>
          <input id="profile-goal" name="goal" type="text" maxlength="120" placeholder="เช่น วิ่งวันละ 30 นาที">
          <button type="submit" class="btn-primary">บันทึกข้อมูลส่วนตัว</button>
          <p class="auth-message" id="profile-message" role="status"></p>
        </form>

        <form id="exercise-form" class="auth-form card">
          <h3>🏃 บันทึกประวัติการออกกำลังกาย</h3>
          <label for="exercise-type">ประเภทกิจกรรม</label>
          <select id="exercise-type" name="type" required>
            <option value="walk">🚶 เดิน</option>
            <option value="run">🏃 วิ่ง</option>
            <option value="cycle">🚴 ปั่นจักรยาน</option>
            <option value="fitness">🏋️ ฟิตเนส</option>
            <option value="swim">🏊 ว่ายน้ำ</option>
            <option value="aerobics">💃 เต้นแอโรบิก</option>
            <option value="other">🤸 อื่น ๆ</option>
          </select>
          <label for="exercise-date">วันที่</label>
          <input id="exercise-date" name="date" type="date" required>
          <label for="exercise-minutes">เวลา (นาที)</label>
          <input id="exercise-minutes" name="minutes" type="number" min="1" max="1440" required>
          <label for="exercise-distance">ระยะทาง (กิโลเมตร)</label>
          <input id="exercise-distance" name="distanceKm" type="number" min="0" step="0.01">
          <label for="exercise-steps">จำนวนก้าว (สำหรับการเดิน)</label>
          <input id="exercise-steps" name="steps" type="number" min="0" step="1">
          <label for="exercise-note">บันทึกเพิ่มเติม</label>
          <input id="exercise-note" name="note" type="text" maxlength="200" placeholder="เช่น เดินรอบสวนขวัญเมือง 3 รอบ">
          <button type="submit" class="btn-primary">บันทึกการออกกำลังกาย</button>
          <p class="auth-message" id="exercise-message" role="status"></p>
        </form>
      </div>

      <div class="account-block">
        <h3>🚶 สถิติการเดินย้อนหลัง</h3>
        <p class="walk-cta"><a href="walking.html">🚶 เริ่มเดินติดตามด้วย GPS →</a></p>
        <div class="stats walk-stats">
          <div><strong id="walk-total-sessions">0</strong><span>ครั้งที่เดิน</span></div>
          <div><strong id="walk-total-steps">0</strong><span>ก้าวรวม</span></div>
          <div><strong id="walk-total-km">0</strong><span>กิโลเมตรรวม</span></div>
          <div><strong id="walk-total-minutes">0</strong><span>นาทีรวม</span></div>
        </div>
        <h4>แยกตามวัน</h4>
        <ul id="walk-history" class="history-list"></ul>
        <p id="walk-empty" class="note">ยังไม่มีประวัติการเดิน ลองบันทึกการเดินครั้งแรกของคุณก่อนนะ</p>
      </div>

      <div class="account-block">
        <h3>📋 ประวัติการออกกำลังกายทั้งหมด</h3>
        <ul id="exercise-history" class="history-list"></ul>
        <p id="exercise-empty" class="note">ยังไม่มีประวัติการออกกำลังกาย</p>
      </div>
    </section>
  </main>

  <footer>
    <p class="footer-brand">🏃 YALA ACTIVE</p>
    <p>สุขภาพดี เริ่มต้นได้ที่ตัวคุณ</p>
    <div class="footer-links">
      <a href="index.html">หน้าแรก</a>
      <a href="index.html#activities">กิจกรรม</a>
      <a href="sports.html">กีฬา</a>
      <a href="locations.html">สถานที่ออกกำลังกาย</a>
      <a href="index.html#about">เกี่ยวกับเรา</a>
    </div>
    <p class="copyright">© 2026 YALA ACTIVE · จัดทำโดยนักเรียนค่ายสร้างเว็บ จังหวัดยะลา</p>
  </footer>

  <button id="top-button" aria-label="กลับขึ้นด้านบน">↑</button>
  <script src="script.js"></script>
</body>
</html>
', 'text/html; charset=utf-8', now())
on conflict (path) do update set kind = excluded.kind, title = excluded.title, content = excluded.content, content_type = excluded.content_type, synced_at = excluded.synced_at;

insert into public.site_files (path, kind, title, content, content_type, synced_at) values ('register.html', 'page', 'สมัครสมาชิก - YALA ACTIVE', '<!doctype html>
<html lang="th">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>สมัครสมาชิก - YALA ACTIVE</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <a class="skip-link" href="#main">ข้ามไปเนื้อหาหลัก</a>
  <nav aria-label="เมนูหลัก">
    <a class="brand" href="index.html">🏃 YALA <span>ACTIVE</span></a>
    <div class="menu">
      <a href="index.html">หน้าแรก</a>
      <a href="index.html#activities">กิจกรรม</a>
      <a href="walking.html">เดิน</a>
      <a href="sports.html">กีฬา</a>
      <a href="locations.html">สถานที่ออกกำลังกาย</a>
      <a href="index.html#stats">สถิติ</a>
      <a href="index.html#about">เกี่ยวกับเรา</a>
      <a href="login.html">เข้าสู่ระบบ</a>
      <a class="cta" href="index.html#join">เริ่มต้นเลย</a>
    </div>
  </nav>

  <main id="main">
    <section class="page-hero" id="register">
      <h2>สมัครสมาชิก</h2>
      <p class="subtitle">สร้างบัญชี YALA ACTIVE เพื่อบันทึกประวัติการออกกำลังกายและดูสถิติการเดินย้อนหลังของตัวเอง</p>
    </section>

    <section class="auth-box">
      <form id="register-form" class="auth-form">
        <h3>📝 สมัครสมาชิก</h3>
        <label for="register-email">อีเมล</label>
        <input id="register-email" name="email" type="email" autocomplete="email" required>
        <label for="register-name">ชื่อที่ต้องการให้แสดง</label>
        <input id="register-name" name="name" type="text" maxlength="80" placeholder="เช่น สมหญิง ใจดี">
        <label for="register-password">รหัสผ่าน (อย่างน้อย 6 ตัวอักษร)</label>
        <input id="register-password" name="password" type="password" autocomplete="new-password" minlength="6" required>
        <label for="register-confirm">ยืนยันรหัสผ่าน</label>
        <input id="register-confirm" name="confirmPassword" type="password" autocomplete="new-password" minlength="6" required>
        <button class="btn-primary" type="submit">สมัครสมาชิก</button>
        <p class="auth-message" id="register-message" role="status"></p>
        <p class="auth-links">
          <a href="login.html">🔑 มีบัญชีแล้ว? เข้าสู่ระบบ</a>
          <a href="forgot-password.html">❓ ลืมรหัสผ่าน</a>
        </p>
      </form>
    </section>
  </main>

  <footer>
    <p class="footer-brand">🏃 YALA ACTIVE</p>
    <p>สุขภาพดี เริ่มต้นได้ที่ตัวคุณ</p>
    <div class="footer-links">
      <a href="index.html">หน้าแรก</a>
      <a href="index.html#activities">กิจกรรม</a>
      <a href="sports.html">กีฬา</a>
      <a href="locations.html">สถานที่ออกกำลังกาย</a>
      <a href="index.html#about">เกี่ยวกับเรา</a>
    </div>
    <p class="copyright">© 2026 YALA ACTIVE · จัดทำโดยนักเรียนค่ายสร้างเว็บ จังหวัดยะลา</p>
  </footer>

  <button id="top-button" aria-label="กลับขึ้นด้านบน">↑</button>
  <script src="script.js"></script>
</body>
</html>
', 'text/html; charset=utf-8', now())
on conflict (path) do update set kind = excluded.kind, title = excluded.title, content = excluded.content, content_type = excluded.content_type, synced_at = excluded.synced_at;

insert into public.site_files (path, kind, title, content, content_type, synced_at) values ('forgot-password.html', 'page', 'ลืมรหัสผ่าน - YALA ACTIVE', '<!doctype html>
<html lang="th">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>ลืมรหัสผ่าน - YALA ACTIVE</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <a class="skip-link" href="#main">ข้ามไปเนื้อหาหลัก</a>
  <nav aria-label="เมนูหลัก">
    <a class="brand" href="index.html">🏃 YALA <span>ACTIVE</span></a>
    <div class="menu">
      <a href="index.html">หน้าแรก</a>
      <a href="index.html#activities">กิจกรรม</a>
      <a href="walking.html">เดิน</a>
      <a href="sports.html">กีฬา</a>
      <a href="locations.html">สถานที่ออกกำลังกาย</a>
      <a href="index.html#stats">สถิติ</a>
      <a href="index.html#about">เกี่ยวกับเรา</a>
      <a href="login.html">เข้าสู่ระบบ</a>
      <a class="cta" href="index.html#join">เริ่มต้นเลย</a>
    </div>
  </nav>

  <main id="main">
    <section class="page-hero" id="forgot">
      <h2>ลืมรหัสผ่าน</h2>
      <p class="subtitle">กรอกอีเมลที่ใช้สมัครสมาชิก ระบบจะส่งลิงก์สำหรับตั้งรหัสผ่านใหม่ไปให้ทางอีเมล</p>
    </section>

    <section class="auth-box">
      <form id="forgot-form" class="auth-form">
        <h3>📧 ขอลิงก์ตั้งรหัสผ่านใหม่</h3>
        <label for="forgot-email">อีเมล</label>
        <input id="forgot-email" name="email" type="email" autocomplete="email" required>
        <button class="btn-primary" type="submit">ส่งลิงก์ตั้งรหัสผ่านใหม่</button>
        <p class="auth-message" id="forgot-message" role="status"></p>
        <p class="auth-hint">ลิงก์ในอีเมลจะพากลับมาหน้านี้เพื่อตั้งรหัสผ่านใหม่</p>
        <p class="auth-links">
          <a href="login.html">🔑 กลับไปหน้าเข้าสู่ระบบ</a>
          <a href="register.html">📝 สมัครสมาชิก</a>
        </p>
      </form>

      <form id="reset-form" class="auth-form" hidden>
        <h3>🔑 ตั้งรหัสผ่านใหม่</h3>
        <label for="reset-password">รหัสผ่านใหม่ (อย่างน้อย 6 ตัวอักษร)</label>
        <input id="reset-password" name="password" type="password" autocomplete="new-password" minlength="6" required>
        <label for="reset-confirm">ยืนยันรหัสผ่านใหม่</label>
        <input id="reset-confirm" name="confirmPassword" type="password" autocomplete="new-password" minlength="6" required>
        <button class="btn-primary" type="submit">ตั้งรหัสผ่านใหม่</button>
        <p class="auth-message" id="reset-message" role="status"></p>
        <p class="auth-links">
          <a href="login.html">🔑 กลับไปหน้าเข้าสู่ระบบ</a>
        </p>
      </form>
    </section>
  </main>

  <footer>
    <p class="footer-brand">🏃 YALA ACTIVE</p>
    <p>สุขภาพดี เริ่มต้นได้ที่ตัวคุณ</p>
    <div class="footer-links">
      <a href="index.html">หน้าแรก</a>
      <a href="index.html#activities">กิจกรรม</a>
      <a href="sports.html">กีฬา</a>
      <a href="locations.html">สถานที่ออกกำลังกาย</a>
      <a href="index.html#about">เกี่ยวกับเรา</a>
    </div>
    <p class="copyright">© 2026 YALA ACTIVE · จัดทำโดยนักเรียนค่ายสร้างเว็บ จังหวัดยะลา</p>
  </footer>

  <button id="top-button" aria-label="กลับขึ้นด้านบน">↑</button>
  <script src="script.js"></script>
</body>
</html>
', 'text/html; charset=utf-8', now())
on conflict (path) do update set kind = excluded.kind, title = excluded.title, content = excluded.content, content_type = excluded.content_type, synced_at = excluded.synced_at;

insert into public.site_files (path, kind, title, content, content_type, synced_at) values ('walking.html', 'page', 'Walking Tracker - เดินออกกำลังกายพร้อมติดตามเส้นทาง - YALA ACTIVE', '<!doctype html>
<html lang="th">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Walking Tracker - เดินออกกำลังกายพร้อมติดตามเส้นทาง - YALA ACTIVE</title>
  <link rel="stylesheet" href="vendor/leaflet.css">
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <a class="skip-link" href="#main">ข้ามไปเนื้อหาหลัก</a>
  <nav aria-label="เมนูหลัก">
    <a class="brand" href="index.html">🏃 YALA <span>ACTIVE</span></a>
    <div class="menu">
      <a href="index.html">หน้าแรก</a>
      <a href="index.html#activities">กิจกรรม</a>
      <a href="walking.html" aria-current="page">เดิน</a>
      <a href="sports.html">กีฬา</a>
      <a href="locations.html">สถานที่ออกกำลังกาย</a>
      <a href="index.html#stats">สถิติ</a>
      <a href="index.html#about">เกี่ยวกับเรา</a>
      <a href="login.html">เข้าสู่ระบบ</a>
      <a class="cta" href="index.html#join">เริ่มต้นเลย</a>
    </div>
  </nav>

  <main id="main">
    <section class="page-hero" id="walking">
      <h2>🚶 Walking Tracker - เดินออกกำลังกายพร้อมติดตามเส้นทาง</h2>
      <p class="subtitle">กดเริ่มเดิน เว็บไซต์จะขออนุญาตใช้ตำแหน่ง GPS ก่อนเริ่มติดตาม แสดงแผนที่ Leaflet + OpenStreetMap วาดเส้นทางที่คุณเดินจริง พร้อมระยะทาง เวลา และจำนวนก้าวจากเซนเซอร์การเคลื่อนไหว (เมื่ออุปกรณ์รองรับ)</p>
    </section>

    <section class="walk-panel">
      <div class="walk-live-stats">
        <div><strong id="walking-steps">—</strong><span id="walking-steps-label">จำนวนก้าว</span></div>
        <div><strong id="walking-distance">0 ม.</strong><span>ระยะทางที่เดิน</span></div>
        <div><strong id="walking-time">00:00</strong><span>เวลาที่ใช้เดิน</span></div>
        <div><strong id="walking-speed">0.00 กม./ชม.</strong><span>ความเร็วเฉลี่ย</span></div>
      </div>
      <p class="walking-status-line">สถานะ: <strong id="walking-status">ยังไม่เริ่ม</strong></p>

      <div id="walking-gps-consent" class="walking-summary" hidden>
        <h3>📍 ขออนุญาตใช้ตำแหน่ง GPS</h3>
        <p class="auth-hint">เว็บไซต์จะขอเข้าถึงตำแหน่ง GPS ของคุณเพื่อวาดเส้นทางระหว่างการเดินครั้งนี้เท่านั้น จะหยุดติดตามเมื่อกดหยุด ออกจากหน้านี้ หรือสิ้นสุดการเดิน และจะไม่แสดงตำแหน่งของคุณให้บุคคลอื่นหรือต่อสาธารณะ</p>
        <div class="walk-save-actions">
          <button id="walking-gps-allow" type="button" class="btn-primary">📍 อนุญาตและเริ่มเดิน</button>
          <button id="walking-gps-cancel" type="button" class="btn-ghost">ยกเลิก</button>
        </div>
        <p id="walking-permission-state" class="auth-hint"></p>
      </div>

      <div class="walk-actions">
        <button id="walking-start-button" type="button" class="btn-primary">▶ เริ่มเดิน (Start walking)</button>
        <button id="walking-pause-button" type="button" class="btn-ghost" hidden>⏸ หยุดชั่วคราว (Pause walking)</button>
        <button id="walking-resume-button" type="button" class="btn-ghost" hidden>▶ เดินต่อ (Resume walking)</button>
        <button id="walking-finish-button" type="button" class="btn-ghost" hidden>⏹ หยุดติดตามตำแหน่ง (Finish walking)</button>
      </div>

      <p id="walking-message" class="auth-message" role="status"></p>
      <p id="walking-motion-notice" class="auth-message error" role="status" hidden>⚠️ อุปกรณ์นี้ไม่รองรับการนับก้าวจากเซนเซอร์การเคลื่อนไหว (DeviceMotion) จึงไม่แสดงจำนวนก้าว</p>

      <div id="walking-map" class="walk-map" role="application" aria-label="แผนที่แสดงตำแหน่งและเส้นทางที่เดิน"></div>
      <p class="auth-hint">ตำแหน่งปัจจุบันและเส้นทางจะแสดงบนแผนที่เมื่อได้รับอนุญาต GPS · ข้อมูลแผนที่ © OpenStreetMap contributors</p>
      <p class="privacy-note">🔒 ความเป็นส่วนตัวและความปลอดภัย: ขออนุญาต GPS ก่อนเริ่มทุกครั้ง · หยุดติดตามทันทีเมื่อกดหยุด หยุดชั่วคราว หรือออกจากหน้านี้ · ตำแหน่งและเส้นทางประมวลผลในเบราว์เซอร์ของคุณ ไม่แสดงต่อบุคคลอื่นหรือต่อสาธารณะ · จะเก็บพิกัดเส้นทางในบัญชีของคุณก็ต่อเมื่อคุณเลือก "บันทึกเส้นทาง" เท่านั้น และคุณลบประวัติของตนเองได้ตลอดเวลา</p>

      <div id="walking-summary" class="walking-summary" hidden>
        <h3>📊 สรุปผลการเดิน</h3>
        <div id="walking-summary-content" class="summary-list"></div>
      </div>

      <div id="walking-save-panel" class="walking-summary" hidden>
        <h3>💾 บันทึกประวัติการเดิน</h3>
        <label class="walk-consent" for="walking-consent">
          <input id="walking-consent" type="checkbox">
          <span>ฉันยินยอมให้บันทึกประวัติการเดินครั้งนี้ลงบัญชีของฉัน</span>
        </label>
        <label class="walk-consent" for="walking-save-route">
          <input id="walking-save-route" type="checkbox" disabled>
          <span>บันทึกเส้นทาง (พิกัด GPS) ของครั้งนี้ไว้ดูย้อนหลังด้วย — ถ้าไม่เลือก ระบบจะเก็บเฉพาะสรุป (จำนวนก้าว ระยะทาง เวลา) โดยไม่เก็บพิกัด</span>
        </label>
        <div class="walk-save-actions">
          <button id="walking-save-button" type="button" class="btn-primary" disabled>บันทึกประวัติการเดิน</button>
          <button id="walking-discard-button" type="button" class="btn-ghost">ไม่บันทึก</button>
        </div>
        <p id="walking-save-login-tip" class="auth-hint" hidden>ต้องเข้าสู่ระบบก่อนจึงจะบันทึกประวัติได้ — <a href="login.html">ไปหน้าเข้าสู่ระบบ</a></p>
        <p id="walking-save-message" class="auth-message" role="status"></p>
      </div>

      <div class="account-block walking-history-block">
        <h3>📋 ประวัติการเดินย้อนหลัง</h3>
        <p id="walking-history-login-note" class="note" hidden>เข้าสู่ระบบก่อนเพื่อดูประวัติการเดินย้อนหลัง — <a href="login.html">ไปหน้าเข้าสู่ระบบ</a></p>
        <ul id="walking-history" class="history-list"></ul>
        <p id="walking-history-empty" class="note" hidden>ยังไม่มีประวัติการเดิน</p>
        <p id="walking-history-message" class="auth-message" role="status"></p>
      </div>
    </section>
  </main>

  <footer>
    <p class="footer-brand">🏃 YALA ACTIVE</p>
    <p>สุขภาพดี เริ่มต้นได้ที่ตัวคุณ</p>
    <div class="footer-links">
      <a href="index.html">หน้าแรก</a>
      <a href="index.html#activities">กิจกรรม</a>
      <a href="sports.html">กีฬา</a>
      <a href="locations.html">สถานที่ออกกำลังกาย</a>
      <a href="index.html#about">เกี่ยวกับเรา</a>
    </div>
    <p class="copyright">© 2026 YALA ACTIVE · จัดทำโดยนักเรียนค่ายสร้างเว็บ จังหวัดยะลา</p>
  </footer>

  <button id="top-button" aria-label="กลับขึ้นด้านบน">↑</button>
  <script src="vendor/leaflet.js"></script>
  <script src="script.js"></script>
</body>
</html>
', 'text/html; charset=utf-8', now())
on conflict (path) do update set kind = excluded.kind, title = excluded.title, content = excluded.content, content_type = excluded.content_type, synced_at = excluded.synced_at;

insert into public.site_files (path, kind, title, content, content_type, synced_at) values ('style.css', 'asset', '', '/* ---- ฟอนต์ไทย Sarabun (เก็บไว้ในเว็บเอง) ---- */

@font-face {
  font-family: "Sarabun";
  font-style: normal;
  font-weight: 400;
  font-display: swap;
  src: url("fonts/sarabun-thai-400.woff2") format("woff2");
  unicode-range: U+02D7, U+0303, U+0331, U+0E01-0E5B, U+200C-200D, U+25CC;
}
@font-face {
  font-family: "Sarabun";
  font-style: normal;
  font-weight: 400;
  font-display: swap;
  src: url("fonts/sarabun-latin-400.woff2") format("woff2");
  unicode-range: U+0000-00FF, U+0131, U+0152-0153, U+02BB-02BC, U+02C6, U+02DA, U+02DC, U+0304, U+0308, U+0329, U+2000-206F, U+20AC, U+2122, U+2191, U+2193, U+2212, U+2215, U+FEFF, U+FFFD;
}
@font-face {
  font-family: "Sarabun";
  font-style: normal;
  font-weight: 600;
  font-display: swap;
  src: url("fonts/sarabun-thai-600.woff2") format("woff2");
  unicode-range: U+02D7, U+0303, U+0331, U+0E01-0E5B, U+200C-200D, U+25CC;
}
@font-face {
  font-family: "Sarabun";
  font-style: normal;
  font-weight: 600;
  font-display: swap;
  src: url("fonts/sarabun-latin-600.woff2") format("woff2");
  unicode-range: U+0000-00FF, U+0131, U+0152-0153, U+02BB-02BC, U+02C6, U+02DA, U+02DC, U+0304, U+0308, U+0329, U+2000-206F, U+20AC, U+2122, U+2191, U+2193, U+2212, U+2215, U+FEFF, U+FFFD;
}
@font-face {
  font-family: "Sarabun";
  font-style: normal;
  font-weight: 700;
  font-display: swap;
  src: url("fonts/sarabun-thai-700.woff2") format("woff2");
  unicode-range: U+02D7, U+0303, U+0331, U+0E01-0E5B, U+200C-200D, U+25CC;
}
@font-face {
  font-family: "Sarabun";
  font-style: normal;
  font-weight: 700;
  font-display: swap;
  src: url("fonts/sarabun-latin-700.woff2") format("woff2");
  unicode-range: U+0000-00FF, U+0131, U+0152-0153, U+02BB-02BC, U+02C6, U+02DA, U+02DC, U+0304, U+0308, U+0329, U+2000-206F, U+20AC, U+2122, U+2191, U+2193, U+2212, U+2215, U+FEFF, U+FFFD;
}
@font-face {
  font-family: "Sarabun";
  font-style: normal;
  font-weight: 800;
  font-display: swap;
  src: url("fonts/sarabun-thai-800.woff2") format("woff2");
  unicode-range: U+02D7, U+0303, U+0331, U+0E01-0E5B, U+200C-200D, U+25CC;
}
@font-face {
  font-family: "Sarabun";
  font-style: normal;
  font-weight: 800;
  font-display: swap;
  src: url("fonts/sarabun-latin-800.woff2") format("woff2");
  unicode-range: U+0000-00FF, U+0131, U+0152-0153, U+02BB-02BC, U+02C6, U+02DA, U+02DC, U+0304, U+0308, U+0329, U+2000-206F, U+20AC, U+2122, U+2191, U+2193, U+2212, U+2215, U+FEFF, U+FFFD;
}

/* CSS: หน้าตา สี ขนาด ตำแหน่ง */

:root {
  --navy: #0b2447;
  --blue: #0f8fe8;
  --sky: #35c4f5;
  --orange: #f97316;
  --text: #4a658c;
  --line: rgba(15, 143, 232, 0.18);
}

* {
  box-sizing: border-box;
}

html {
  scroll-behavior: smooth;
}

body {
  font-family: "Sarabun", system-ui, sans-serif;
  margin: 0;
  font-size: 1.12rem;
  line-height: 1.6;
  color: #e9f2ff;
  background:
    radial-gradient(circle at 90% 5%, rgba(53, 196, 245, 0.18), transparent 38%),
    radial-gradient(circle at 5% 60%, rgba(249, 115, 22, 0.12), transparent 40%),
    #0b2447;
}

/* ---- เมนูบน ---- */

nav {
  position: sticky;
  top: 0;
  z-index: 10;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  padding: 12px 28px;
  background: rgba(8, 26, 57, 0.88);
  backdrop-filter: blur(10px);
  border-bottom: 1px solid rgba(159, 216, 255, 0.18);
}

.brand {
  font-size: 1.4rem;
  font-weight: 900;
  color: #ffffff;
  text-decoration: none;
  letter-spacing: 1px;
}

.brand span {
  color: var(--orange);
}

.menu {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  justify-content: center;
  gap: 6px;
}

.menu a {
  color: #e9f2ff;
  font-weight: 600;
  font-size: 1.1rem;
  line-height: 1.5;
  text-decoration: none;
  padding: 10px 20px;
  border-radius: 999px;
  transition: background 0.15s, color 0.15s;
}

.menu a:hover {
  background: rgba(53, 196, 245, 0.20);
}

.menu a[aria-current="page"] {
  background: rgba(53, 196, 245, 0.22);
  color: #ffffff;
  font-weight: 700;
}

.menu a.cta {
  background: #d95f0a;
  color: #ffffff;
  margin-left: 10px;
  box-shadow: 0 6px 16px rgba(249, 115, 22, 0.35);
}

.menu a.cta:hover {
  background: #c25200;
}

/* ---- ส่วนหลัก ---- */

main {
  max-width: 1100px;
  margin: 0 auto;
  padding: 0 24px;
}

section {
  padding: 80px 0;
}

h2 {
  margin: 0 0 12px;
  text-align: center;
  font-size: clamp(1.8rem, 4vw, 2.6rem);
  font-weight: 800;
}

.subtitle {
  margin: 0 auto 36px;
  text-align: center;
  color: #a9c3e8;
  font-size: 1.2rem;
  max-width: 34em;
}

/* ---- หน้าแรก (hero) ---- */

.hero {
  display: flex;
  align-items: center;
  gap: 48px;
  padding: 88px 0 64px;
}

.hero-text {
  flex: 1 1 480px;
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 24px;
}

.badge {
  margin: 0;
  font-weight: 700;
  font-size: 1.05rem;
  color: #c25200;
  background: #ffe9d8;
  padding: 8px 22px;
  border-radius: 999px;
}

h1 {
  margin: 0;
  font-size: clamp(4rem, 10vw, 7.6rem);
  line-height: 0.95;
  font-weight: 900;
  letter-spacing: -2px;
  text-transform: uppercase;
  text-shadow: 0 12px 32px rgba(0, 0, 0, 0.45);
}

h1 span {
  display: block;
  background: linear-gradient(90deg, var(--sky), var(--orange));
  -webkit-background-clip: text;
  background-clip: text;
  color: transparent;
  filter: drop-shadow(0 10px 28px rgba(53, 196, 245, 0.35));
}

.title-bar {
  width: 96px;
  height: 6px;
  border-radius: 999px;
  background: linear-gradient(90deg, var(--sky), var(--orange));
  box-shadow: 0 4px 14px rgba(53, 196, 245, 0.45);
}

.tagline {
  margin: 0;
  font-size: clamp(1.4rem, 3.2vw, 2rem);
  font-weight: 700;
  line-height: 1.5;
}

.description {
  margin: 0;
  font-size: 1.2rem;
  color: #a9c3e8;
  line-height: 1.8;
  max-width: 32em;
}

.quote {
  margin: 0;
  font-size: 1.25rem;
  font-weight: 600;
  font-style: italic;
  color: #ffd9b3;
  border-left: 4px solid var(--orange);
  padding-left: 16px;
  transition: opacity 0.4s;
}

.quote.fade {
  opacity: 0;
}

.hero-img {
  position: relative;
  flex: 1 1 400px;
}

.hero-img img {
  width: 100%;
  height: 420px;
  object-fit: cover;
  border-radius: 28px;
  box-shadow: 0 20px 50px rgba(0, 0, 0, 0.45);
}

.hero-card {
  position: absolute;
  left: -18px;
  bottom: -18px;
  background: #ffffff;
  border-radius: 18px;
  padding: 16px 26px;
  box-shadow: 0 12px 30px rgba(0, 0, 0, 0.35);
  display: flex;
  flex-direction: column;
}

.hero-card strong {
  font-size: 1.8rem;
  color: var(--orange);
}

.hero-card span {
  color: var(--text);
  font-size: 0.95rem;
}

/* ---- ปุ่มใหญ่ ---- */

button,
.btn-primary {
  font-family: inherit;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  font-size: 1.3rem;
  font-weight: 800;
  padding: 17px 54px;
  border: none;
  border-radius: 999px;
  background: linear-gradient(90deg, #d96100, #f97316);
  color: #ffffff;
  text-decoration: none;
  cursor: pointer;
  box-shadow: 0 10px 28px rgba(249, 115, 22, 0.40);
  transition: transform 0.15s, box-shadow 0.15s;
}

button:hover,
.btn-primary:hover {
  transform: translateY(-3px) scale(1.02);
  box-shadow: 0 16px 36px rgba(249, 115, 22, 0.55);
}

/* ---- แถวปุ่มในหน้าแรก ---- */

.btn-row {
  display: flex;
  flex-wrap: wrap;
  gap: 14px;
}

.btn-ghost {
  display: inline-flex;
  align-items: center;
  font-size: 1.3rem;
  font-weight: 800;
  padding: 15px 50px;
  border-radius: 999px;
  border: 2px solid var(--sky);
  color: var(--sky);
  text-decoration: none;
  transition: background 0.15s, color 0.15s, transform 0.15s;
}

.btn-ghost:hover {
  background: var(--sky);
  color: #0b2447;
  transform: translateY(-3px);
}

/* ---- ฟอร์มเพิ่มกิจกรรม ---- */

.add-row {
  display: flex;
  gap: 12px;
  max-width: 640px;
  margin: 0 auto 32px;
}

#activity-input {
  flex: 1;
  min-width: 0;
  font-family: inherit;
  font-size: 1.1rem;
  padding: 12px 22px;
  border: 2px solid var(--line);
  border-radius: 999px;
  outline: none;
  color: var(--navy);
  background: #ffffff;
}

#activity-input:focus {
  border-color: var(--blue);
}

#activity-list {
  list-style: none;
  margin: 0 auto;
  padding: 0;
  max-width: 640px;
  display: flex;
  flex-direction: column;
  gap: 12px;
}

#activity-list li {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 12px;
  background: #ffffff;
  border: 1px solid var(--line);
  border-radius: 14px;
  padding: 12px 12px 12px 20px;
  font-weight: 600;
  color: var(--navy);
  box-shadow: 0 6px 16px rgba(0, 0, 0, 0.30);
}

.delete-button {
  font-size: 1rem;
  font-weight: 700;
  padding: 10px 18px;
  background: #ffe9d8;
  color: #c25200;
  box-shadow: none;
}

.delete-button:hover {
  background: #ffd7b8;
  color: #c25200;
  transform: none;
  box-shadow: none;
}

#empty-message {
  margin: 0;
  text-align: center;
  color: #a9c3e8;
}

/* ---- แถบตัวเลข ---- */

.stats {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 20px;
  background: #12315f;
  border: 1px solid rgba(159, 216, 255, 0.25);
  border-radius: 24px;
  padding: 40px 28px;
}

.stats div {
  display: flex;
  flex-direction: column;
  align-items: center;
  text-align: center;
}

.stats strong {
  font-size: clamp(1.8rem, 4vw, 2.6rem);
  color: #ffffff;
}

.stats span {
  color: #9fd8ff;
  font-size: 1.05rem;
}

.stats-source {
  grid-column: 1 / -1;
  margin: 10px 0 0;
  text-align: center;
  color: #9fd8ff;
  font-size: 0.9rem;
}

/* ---- รูปกิจกรรม ---- */

.photos {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 24px;
}

.photos figure {
  margin: 0;
  background: #ffffff;
  border-radius: 20px;
  padding: 12px;
  border: 1px solid var(--line);
  box-shadow: 0 10px 26px rgba(0, 0, 0, 0.30);
  transition: transform 0.15s;
}

.photos figure:hover {
  transform: translateY(-6px);
}

.photos img {
  width: 100%;
  height: 230px;
  object-fit: cover;
  border-radius: 14px;
}

.photos figcaption {
  padding: 12px 6px 4px;
  text-align: center;
  font-weight: 700;
  font-size: 1.15rem;
  color: var(--navy);
}

.activity-link {
  display: block;
  color: inherit;
  text-decoration: none;
}

.activity-hint {
  margin: 6px 0 0;
  text-align: center;
  font-size: 0.95rem;
  font-weight: 700;
  color: #d95f0a;
  padding-bottom: 8px;
}

/* ---- การ์ด ทำไมต้องเรา ---- */

.cards {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 24px;
}

.card {
  background: #ffffff;
  border: 1px solid var(--line);
  border-radius: 20px;
  padding: 32px 28px;
  box-shadow: 0 10px 26px rgba(0, 0, 0, 0.30);
  text-align: center;
  transition: transform 0.18s, box-shadow 0.18s;
}

.card:hover {
  transform: translateY(-6px);
}

.card .icon {
  width: 68px;
  height: 68px;
  margin: 0 auto 16px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 2rem;
  background: #ddf0ff;
  border-radius: 50%;
}

.card h3 {
  margin: 0 0 12px;
  font-size: 1.35rem;
  color: var(--navy);
}

.card p {
  margin: 0;
  color: var(--text);
  line-height: 1.8;
}

.place-info {
  margin: 14px 0 0;
  font-size: 0.95rem;
  color: var(--text);
  background: #eef6ff;
  display: inline-block;
  padding: 6px 14px;
  border-radius: 999px;
}

/* ---- หน้า locations: หมวดหมู่ ---- */

.category {
  padding: 36px 0;
}

.category-title {
  text-align: left;
  margin: 0 0 28px;
}

.category-title::after {
  content: "";
  display: block;
  width: 64px;
  height: 4px;
  margin-top: 10px;
  border-radius: 999px;
  background: linear-gradient(90deg, var(--sky), var(--orange));
}

.category .cards {
  grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
}

/* ---- หน้า locations: การ์ดสถานที่ ---- */

.category .card {
  text-align: left;
  padding: 24px;
  transition: transform 0.18s, box-shadow 0.18s;
}

.category .card:hover {
  transform: translateY(-6px);
  box-shadow: 0 18px 40px rgba(0, 0, 0, 0.40);
}

.category .card .icon {
  margin: 0 0 16px;
}

.place-img {
  width: 100%;
  height: 190px;
  object-fit: cover;
  border-radius: 14px;
  margin-bottom: 16px;
}

.place-address {
  margin: 0 0 12px;
  color: var(--text);
  font-size: 1rem;
}

.place-map {
  width: 100%;
  height: 200px;
  margin-top: 18px;
  border: 1px solid var(--line);
  border-radius: 14px;
}

.map-link {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  width: 100%;
  margin-top: 16px;
  font-size: 1rem;
  font-weight: 700;
  padding: 12px 24px;
  border-radius: 999px;
  border: 2px solid #0b76b8;
  color: #0b76b8;
  text-decoration: none;
  transition: background 0.15s, color 0.15s, transform 0.15s;
}

.map-link:hover {
  background: #0b76b8;
  color: #ffffff;
  transform: translateY(-2px);
}

.note {
  margin: 16px 0 0;
  text-align: center;
  color: #a9c3e8;
  font-size: 0.95rem;
  line-height: 1.7;
}

.note a {
  color: var(--sky);
  font-weight: 600;
}

/* ---- หน้า sports: การ์ดรายละเอียดกีฬา ---- */

.sport-name-en {
  display: block;
  font-size: 1rem;
  font-weight: 600;
  color: var(--text);
  margin-top: 2px;
}

.sport-field {
  margin: 12px 0 0;
  font-size: 1rem;
  color: var(--text);
  line-height: 1.8;
}

.sport-field strong {
  color: var(--navy);
}

/* ---- ระบบช่วยการเข้าถึง (accessibility) ---- */

.skip-link {
  position: fixed;
  top: -70px;
  left: 16px;
  z-index: 100;
  background: var(--sky);
  color: #0b2447;
  font-weight: 700;
  padding: 12px 28px;
  border-radius: 999px;
  text-decoration: none;
  transition: top 0.2s;
}

.skip-link:focus {
  top: 12px;
}

a:focus-visible,
button:focus-visible,
input:focus-visible {
  outline: 3px solid var(--sky);
  outline-offset: 2px;
}

#top-button {
  position: fixed;
  right: 20px;
  bottom: 20px;
  z-index: 30;
  width: 56px;
  height: 56px;
  padding: 0;
  font-size: 1.6rem;
  border-radius: 50%;
}

.back-home {
  margin-top: 16px;
  font-size: 1.05rem;
  padding: 12px 36px;
}

@media (prefers-reduced-motion: reduce) {
  html {
    scroll-behavior: auto;
  }

  * {
    transition: none !important;
  }
}

/* ---- หน้า locations: ค้นหาและตัวกรอง ---- */

.filter-bar {
  max-width: 720px;
  margin: 0 auto;
  display: flex;
  flex-direction: column;
  gap: 16px;
  align-items: center;
  padding: 20px 24px;
  background: rgba(18, 49, 95, 0.65);
  border: 1px solid rgba(159, 216, 255, 0.22);
  border-radius: 24px;
  box-shadow: 0 16px 40px rgba(0, 0, 0, 0.35);
  backdrop-filter: blur(10px);
}

#search-input {
  width: 100%;
  font-family: inherit;
  font-size: 1.1rem;
  padding: 12px 22px;
  border: 2px solid var(--line);
  border-radius: 999px;
  outline: none;
  color: var(--navy);
  background: #ffffff;
}

#search-input:focus {
  border-color: var(--blue);
}

.filter-chips {
  display: flex;
  flex-wrap: wrap;
  justify-content: center;
  gap: 8px;
}

.chip {
  font-size: 1rem;
  font-weight: 600;
  padding: 10px 22px;
  border: 2px solid var(--line);
  border-radius: 999px;
  background: #ffffff;
  color: var(--navy);
  box-shadow: none;
  transition: background 0.15s, color 0.15s, border-color 0.15s, transform 0.15s;
}

.chip:hover {
  border-color: var(--sky);
  transform: translateY(-2px);
  box-shadow: none;
}

.chip.active {
  background: #d95f0a;
  border-color: transparent;
  color: #ffffff;
  box-shadow: 0 6px 18px rgba(249, 115, 22, 0.40);
}

#no-result {
  margin: 24px 0 0;
  text-align: center;
  color: #a9c3e8;
}

/* ---- ท้ายหน้า ---- */

footer {
  margin-top: 40px;
  padding: 56px 24px;
  background: #081c38;
  border-top: 1px solid rgba(159, 216, 255, 0.15);
  color: #ffffff;
  text-align: center;
  display: flex;
  flex-direction: column;
  gap: 8px;
}

footer p {
  margin: 0;
}

.footer-brand {
  font-size: 1.5rem;
  font-weight: 900;
  letter-spacing: 1px;
}

.copyright {
  color: #9fd8ff;
  font-size: 0.95rem;
}

/* ---- ลิงก์ท้ายหน้า ---- */

.footer-links {
  display: flex;
  flex-wrap: wrap;
  justify-content: center;
  gap: 10px 28px;
  margin-top: 14px;
}

.footer-links a {
  color: #9fd8ff;
  font-weight: 600;
  text-decoration: none;
}

.footer-links a:hover {
  color: #ffffff;
}

/* ---- ป้ายเชิญชวนก่อนท้ายหน้า ---- */

.cta-banner {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 12px;
}

.cta-banner .subtitle {
  margin-bottom: 12px;
}

/* ---- แท็บเล็ต ---- */

@media (max-width: 900px) {
  .hero {
    gap: 32px;
  }

  .hero-img img {
    height: 340px;
  }
}

/* ---- มือถือ ---- */

@media (max-width: 760px) {
  nav {
    flex-direction: column;
    padding: 12px 16px;
    gap: 8px;
  }

  .menu {
    justify-content: center;
  }

  .menu a {
    font-size: 1rem;
    padding: 9px 16px;
  }

  .menu a.cta {
    margin-left: 0;
  }

  section {
    padding: 48px 0;
  }

  .hero {
    flex-direction: column;
    padding: 40px 0 32px;
    gap: 40px;
  }

  .hero-text {
    align-items: center;
    text-align: center;
    gap: 16px;
  }

  .description {
    max-width: none;
  }

  .btn-row {
    justify-content: center;
    width: 100%;
  }

  .hero-img img {
    height: 280px;
    border-radius: 20px;
  }

  .hero-card {
    left: 12px;
    bottom: 12px;
    padding: 12px 18px;
  }

  .hero-card strong {
    font-size: 1.4rem;
  }

  .subtitle {
    margin-bottom: 24px;
  }

  .stats,
  .photos {
    grid-template-columns: repeat(2, 1fr);
  }

  .cards {
    grid-template-columns: 1fr;
  }

  .stats {
    padding: 28px 16px;
  }

  .photos img {
    height: 180px;
  }

  .card {
    padding: 24px 18px;
  }
}

/* ---- จอเล็กมาก ---- */

@media (max-width: 480px) {
  .stats,
  .photos {
    grid-template-columns: 1fr;
  }

  .btn-row {
    flex-direction: column;
  }

  .add-row {
    flex-direction: column;
  }

  #add-button,
  .btn-primary,
  .btn-ghost {
    width: 100%;
    font-size: 1.15rem;
    padding: 16px 20px;
  }

  h1 {
    letter-spacing: -1px;
  }

  .quote {
    font-size: 1.1rem;
  }

  .filter-bar {
    padding: 14px 12px;
    gap: 10px;
  }

  .place-map {
    height: 170px;
  }

  .footer-brand {
    font-size: 1.25rem;
  }
}

/* ---- หน้า login: เข้าสู่ระบบและบัญชีของฉัน ---- */

.auth-box {
  max-width: 720px;
  margin: 0 auto 40px;
  padding: 30px 28px;
  background: rgba(18, 49, 95, 0.65);
  border: 1px solid rgba(159, 216, 255, 0.22);
  border-radius: 24px;
  box-shadow: 0 16px 40px rgba(0, 0, 0, 0.35);
  backdrop-filter: blur(10px);
}

.auth-tabs {
  display: flex;
  flex-wrap: wrap;
  justify-content: center;
  gap: 10px;
  margin-bottom: 24px;
}

.auth-form {
  display: flex;
  flex-direction: column;
  gap: 8px;
  text-align: left;
}

.auth-form h3 {
  margin: 0 0 8px;
  text-align: center;
  font-size: 1.45rem;
  color: #ffffff;
}

.auth-form label {
  margin-top: 6px;
  font-size: 1rem;
  font-weight: 700;
  color: #d6e9ff;
}

.auth-form input,
.auth-form select {
  font-family: inherit;
  font-size: 1.05rem;
  padding: 11px 18px;
  border: 2px solid var(--line);
  border-radius: 14px;
  outline: none;
  color: var(--navy);
  background: #ffffff;
}

.auth-form input:focus,
.auth-form select:focus {
  border-color: var(--blue);
}

.auth-form .btn-primary {
  margin-top: 16px;
  font-size: 1.15rem;
  padding: 14px 32px;
}

.auth-hint {
  margin: 0 0 6px;
  text-align: center;
  color: #a9c3e8;
  font-size: 0.95rem;
}

.auth-message {
  min-height: 1.4em;
  margin: 8px 0 0;
  text-align: center;
  font-weight: 700;
}

.auth-message.error {
  color: #ffb086;
}

.auth-message.success {
  color: #8ef0b5;
}

.account-head {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  margin-bottom: 24px;
}

.account-head h2 {
  margin: 0;
  text-align: left;
  font-size: clamp(1.5rem, 3vw, 2rem);
}

.account-head .btn-ghost {
  font-family: inherit;
  font-size: 1.05rem;
  font-weight: 800;
  padding: 10px 26px;
  background: transparent;
  cursor: pointer;
}

.account-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
  gap: 24px;
  margin-bottom: 44px;
}

.account-grid .card {
  padding: 24px 22px;
  text-align: left;
}

.account-grid .card:hover {
  transform: none;
}

.account-grid .card h3 {
  color: var(--navy);
  font-size: 1.25rem;
}

.account-grid .card label {
  color: var(--navy);
  margin-top: 4px;
}

.account-grid .card .auth-message.error {
  color: #b23c00;
}

.account-grid .card .auth-message.success {
  color: #15803d;
}

.account-block {
  margin-bottom: 48px;
}

.account-block h3 {
  margin: 0 0 16px;
  font-size: 1.5rem;
  color: #ffffff;
}

.account-block h4 {
  margin: 22px 0 10px;
  font-size: 1.15rem;
  color: #d6e9ff;
}

.account-block .stats {
  margin-bottom: 4px;
}

.history-list {
  display: flex;
  flex-direction: column;
  gap: 10px;
  margin: 0;
  padding: 0;
  list-style: none;
}

.history-list li {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 6px 18px;
  padding: 12px 18px;
  background: #ffffff;
  border: 1px solid var(--line);
  border-radius: 14px;
  box-shadow: 0 6px 16px rgba(0, 0, 0, 0.30);
  color: var(--text);
  font-weight: 600;
}

.history-date {
  color: var(--navy);
  font-weight: 800;
}

.history-meta {
  color: var(--text);
}

.history-note {
  color: var(--text);
  font-weight: 400;
  font-size: 0.95rem;
}

@media (max-width: 760px) {
  .auth-box {
    padding: 22px 16px;
  }

  .account-head {
    justify-content: center;
  }

  .account-head h2 {
    width: 100%;
    text-align: center;
  }
}

/* ---- หน้าเดิน: ติดตามเส้นทางด้วย GPS ---- */

[hidden] {
  display: none !important;
}

.walk-cta a {
  color: var(--sky);
  font-weight: 700;
}

.walk-panel {
  max-width: 900px;
  margin: 0 auto 60px;
}

.walk-live-stats {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 16px;
  padding: 24px 20px;
  background: #12315f;
  border: 1px solid rgba(159, 216, 255, 0.25);
  border-radius: 24px;
  margin-bottom: 20px;
}

.walk-live-stats div {
  display: flex;
  flex-direction: column;
  align-items: center;
  text-align: center;
  gap: 2px;
}

.walk-live-stats strong {
  font-size: clamp(1.3rem, 3vw, 2rem);
  color: #ffffff;
  line-height: 1.2;
}

.walk-live-stats span {
  color: #9fd8ff;
  font-size: 0.95rem;
}

.walk-actions {
  display: flex;
  flex-wrap: wrap;
  justify-content: center;
  gap: 14px;
  margin: 18px 0 6px;
}

.walk-actions .btn-primary,
.walk-actions .btn-ghost {
  font-family: inherit;
  cursor: pointer;
}

.walk-map {
  position: relative;
  height: 420px;
  overflow: hidden;
  border-radius: 20px;
  border: 1px solid rgba(159, 216, 255, 0.25);
  background:
    linear-gradient(135deg, rgba(53, 196, 245, 0.12), rgba(249, 115, 22, 0.10)),
    #0d2a55;
  box-shadow: 0 14px 34px rgba(0, 0, 0, 0.35);
}

.walk-tiles {
  position: absolute;
  inset: 0;
}

.walk-tiles img {
  position: absolute;
  width: 256px;
  height: 256px;
  user-select: none;
  pointer-events: none;
}

.walk-overlay {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  pointer-events: none;
}

.walk-line {
  fill: none;
  stroke: #f97316;
  stroke-width: 5;
  stroke-linecap: round;
  stroke-linejoin: round;
  filter: drop-shadow(0 1px 2px rgba(0, 0, 0, 0.45));
}

.walk-marker-ring {
  fill: rgba(53, 196, 245, 0.25);
}

.walk-marker {
  fill: #0f8fe8;
  stroke: #ffffff;
  stroke-width: 3;
}

.walk-map-hint {
  position: absolute;
  inset: 0;
  margin: 0;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 24px;
  text-align: center;
  color: #cfe6ff;
  font-weight: 600;
  z-index: 1;
}

.walk-zoom {
  position: absolute;
  right: 12px;
  top: 12px;
  display: flex;
  flex-direction: column;
  gap: 6px;
  z-index: 2;
}

.walk-zoom button {
  width: 42px;
  height: 42px;
  padding: 0;
  font-size: 1.25rem;
  font-weight: 800;
  font-family: inherit;
  border-radius: 12px;
  border: 1px solid rgba(159, 216, 255, 0.35);
  background: rgba(8, 26, 57, 0.88);
  color: #ffffff;
  cursor: pointer;
}

.walk-zoom button:hover {
  transform: none;
  box-shadow: none;
  background: rgba(18, 49, 95, 0.95);
}

.walk-attribution {
  position: absolute;
  left: 10px;
  bottom: 8px;
  z-index: 2;
  font-size: 0.75rem;
  font-weight: 600;
  color: var(--navy);
  background: rgba(255, 255, 255, 0.85);
  padding: 2px 8px;
  border-radius: 8px;
  text-decoration: none;
}

.walk-save {
  margin-top: 24px;
  padding: 24px;
  background: #ffffff;
  border: 1px solid var(--line);
  border-radius: 20px;
  box-shadow: 0 10px 26px rgba(0, 0, 0, 0.30);
}

.walk-save h3 {
  margin: 0 0 8px;
  text-align: center;
  color: var(--navy);
  font-size: 1.35rem;
}

.walk-save-summary {
  margin: 0 0 14px;
  text-align: center;
  color: var(--navy);
  font-weight: 700;
  font-size: 1.1rem;
}

.walk-consent {
  display: flex;
  align-items: flex-start;
  gap: 10px;
  font-weight: 600;
  color: var(--text);
  cursor: pointer;
}

.walk-consent input {
  width: 20px;
  height: 20px;
  margin-top: 3px;
  accent-color: var(--orange);
}

.walk-save-actions {
  display: flex;
  flex-wrap: wrap;
  justify-content: center;
  gap: 12px;
  margin-top: 18px;
}

.walk-save-actions .btn-primary,
.walk-save-actions .btn-ghost {
  font-family: inherit;
  cursor: pointer;
  font-size: 1.05rem;
  padding: 12px 30px;
}

.walk-save-actions .btn-primary:disabled {
  opacity: 0.55;
  cursor: not-allowed;
  transform: none;
  box-shadow: none;
}

.walk-save .auth-hint {
  margin-top: 12px;
  color: var(--text);
}

.walk-save .auth-hint a {
  color: #0b76b8;
  font-weight: 700;
}

.walk-save .auth-message.error {
  color: #b23c00;
}

.walk-save .auth-message.success {
  color: #15803d;
}

@media (max-width: 760px) {
  .walk-live-stats {
    grid-template-columns: repeat(2, 1fr);
  }

  .walk-map {
    height: 340px;
  }
}

@media (max-width: 480px) {
  .walk-live-stats {
    grid-template-columns: 1fr;
  }

  .walk-map {
    height: 300px;
  }
}

/* ---- หน้า login / register / forgot: ลิงก์และสถานะบัญชี ---- */

.auth-links {
  display: flex;
  flex-wrap: wrap;
  justify-content: center;
  gap: 6px 20px;
  margin: 10px 0 0;
  font-size: 1rem;
}

.auth-links a {
  color: var(--sky);
  font-weight: 700;
  text-decoration: none;
}

.auth-links a:hover {
  text-decoration: underline;
}

.auth-form .btn-primary:disabled {
  opacity: 0.55;
  cursor: not-allowed;
  transform: none;
  box-shadow: none;
}

.account-status {
  margin: 0 0 4px;
  color: #8ef0b5;
  font-weight: 700;
  font-size: 0.95rem;
}

.account-email {
  margin: 4px 0 0;
  color: #9fd8ff;
  font-size: 0.98rem;
}

/* ---- หน้า walking: Walking Tracker (Leaflet + OSM) ---- */

.walking-status-line {
  margin: 2px 0 0;
  text-align: center;
  color: #a9c3e8;
  font-weight: 600;
}

.walking-status-line strong {
  color: #ffffff;
}

.walking-history-block {
  margin-top: 28px;
}

.walking-summary .auth-message.error {
  color: #b23c00;
}

.walking-summary .auth-message.success {
  color: #15803d;
}

.walking-summary .auth-hint {
  color: var(--text);
}

.walking-summary .auth-hint a {
  color: #0b76b8;
  font-weight: 700;
}

.history-delete-button {
  font-family: inherit;
  font-size: 0.9rem;
  font-weight: 700;
  margin-left: auto;
  padding: 6px 14px;
  border: 1px solid #f0b9a8;
  border-radius: 999px;
  background: #fff1ec;
  color: #b23c00;
  cursor: pointer;
  transition: background 0.15s;
}

.history-delete-button:hover {
  background: #ffe0d4;
  transform: none;
  box-shadow: none;
}

.history-delete-button:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.privacy-note {
  margin: 14px 0 0;
  padding: 14px 18px;
  background: rgba(18, 49, 95, 0.75);
  border: 1px solid rgba(159, 216, 255, 0.22);
  border-radius: 16px;
  color: #cfe6ff;
  font-size: 0.92rem;
  line-height: 1.65;
}

.history-route-button {
  font-family: inherit;
  font-size: 0.9rem;
  font-weight: 700;
  padding: 6px 14px;
  border: 1px solid #9bd4f5;
  border-radius: 999px;
  background: #e0f2fe;
  color: #0b76b8;
  cursor: pointer;
  transition: background 0.15s;
}

.history-route-button:hover {
  background: #cfe9fb;
  transform: none;
  box-shadow: none;
}

.walk-consent + .walk-consent {
  margin-top: 12px;
}

.walk-panel .walk-actions .btn-primary,
.walk-panel .walk-actions .btn-ghost {
  font-family: inherit;
  font-size: 1.05rem;
  padding: 13px 26px;
  cursor: pointer;
}

.walking-map-error {
  position: absolute;
  inset: 0;
  margin: 0;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 24px;
  text-align: center;
  color: #ffb086;
  font-weight: 700;
}

.walking-summary {
  margin-top: 24px;
  padding: 24px;
  background: #ffffff;
  border: 1px solid var(--line);
  border-radius: 20px;
  box-shadow: 0 10px 26px rgba(0, 0, 0, 0.30);
}

.walking-summary h3 {
  margin: 0 0 14px;
  text-align: center;
  color: var(--navy);
  font-size: 1.35rem;
}

.summary-list {
  display: grid;
  gap: 2px;
}

.summary-row {
  display: flex;
  flex-wrap: wrap;
  justify-content: space-between;
  align-items: center;
  gap: 6px 16px;
  padding: 11px 0;
  border-bottom: 1px dashed var(--line);
  color: var(--text);
  font-weight: 600;
}

.summary-row:last-child {
  border-bottom: none;
}

.summary-value {
  color: var(--navy);
  font-weight: 800;
  text-align: right;
}
', 'text/css; charset=utf-8', now())
on conflict (path) do update set kind = excluded.kind, title = excluded.title, content = excluded.content, content_type = excluded.content_type, synced_at = excluded.synced_at;

insert into public.site_files (path, kind, title, content, content_type, synced_at) values ('script.js', 'asset', '', '// JavaScript: สิ่งที่เกิดขึ้นตอนกด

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
    const headers = {
      "Content-Type": "application/json",
      ...(options.headers || {}),
    };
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

// ---- หน้าแรก: รายการกิจกรรมของฉัน (ส่งข้อมูลไปเก็บที่ API เพื่อไม่หายเมื่อรีเฟรช) ----

const input = document.querySelector("#activity-input");
const addButton = document.querySelector("#add-button");
const list = document.querySelector("#activity-list");
const emptyMessage = document.querySelector("#empty-message");
const activityMessage = document.querySelector("#activity-message");

if (addButton) {
  let activityItems = [];
  let activitySaving = false;

  function ensureGuestId() {
    let id = localStorage.getItem("yala_guest_id") || "";
    if (!/^[A-Za-z0-9_-]{12,64}$/.test(id)) {
      if (window.crypto && typeof window.crypto.randomUUID === "function") {
        id = window.crypto.randomUUID();
      } else {
        id =
          "guest-" + Date.now().toString(36) + "-" + Math.random().toString(36).slice(2, 12);
      }
      localStorage.setItem("yala_guest_id", id);
    }
    return id;
  }

  function activityHeaders() {
    return { "X-Guest-Id": ensureGuestId() };
  }

  function setActivityMessage(text, isError) {
    if (!activityMessage) return;
    activityMessage.textContent = text;
    activityMessage.classList.toggle("error", isError === true);
    activityMessage.classList.toggle("success", isError !== true);
  }

  async function activityRequest(path, options = {}) {
    const requestOptions = {
      ...options,
      headers: { ...activityHeaders(), ...(options.headers || {}) },
    };

    try {
      return await apiRequest(path, requestOptions);
    } catch (error) {
      if (error.status === 401 && options.auth !== false) {
        clearAuthSession();
        return apiRequest(path, { ...requestOptions, auth: false });
      }
      throw error;
    }
  }

  function renderActivities() {
    list.innerHTML = "";

    activityItems.forEach((item, index) => {
      const li = document.createElement("li");
      li.textContent = index + 1 + ". " + item.title;

      const deleteButton = document.createElement("button");
      deleteButton.type = "button";
      deleteButton.className = "delete-button";
      deleteButton.textContent = "✕ ลบ";
      deleteButton.addEventListener("click", () => {
        removeActivity(item, deleteButton);
      });

      li.appendChild(deleteButton);
      list.appendChild(li);
    });

    emptyMessage.hidden = activityItems.length !== 0;
  }

  async function loadActivities() {
    try {
      const data = await activityRequest("activities");
      activityItems = Array.isArray(data) ? data : [];
      renderActivities();
      setActivityMessage("", false);
    } catch (error) {
      setActivityMessage(error.message || "โหลดรายการกิจกรรมไม่สำเร็จ", true);
    }
  }

  async function addActivity() {
    const title = input.value.trim();
    if (title === "" || activitySaving) return;

    activitySaving = true;
    addButton.disabled = true;

    try {
      const created = await activityRequest("activities", {
        method: "POST",
        body: { title },
      });
      activityItems.push(created);
      renderActivities();
      input.value = "";
      input.focus();
      setActivityMessage("บันทึกกิจกรรมเรียบร้อยแล้ว", false);
    } catch (error) {
      setActivityMessage(error.message || "บันทึกกิจกรรมไม่สำเร็จ", true);
    } finally {
      activitySaving = false;
      addButton.disabled = false;
    }
  }

  async function removeActivity(item, button) {
    if (button) button.disabled = true;

    try {
      await activityRequest("activities/" + encodeURIComponent(item.id), {
        method: "DELETE",
      });
      activityItems = activityItems.filter((entry) => entry.id !== item.id);
      renderActivities();
      setActivityMessage("ลบกิจกรรมเรียบร้อยแล้ว", false);
    } catch (error) {
      if (button) button.disabled = false;
      setActivityMessage(error.message || "ลบกิจกรรมไม่สำเร็จ", true);
    }
  }

  addButton.addEventListener("click", addActivity);

  if (input) {
    input.addEventListener("keydown", (event) => {
      if (event.key === "Enter") {
        event.preventDefault();
        addActivity();
      }
    });
  }

  loadActivities();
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
      quote.textContent = ''"'' + quotes[quoteIndex] + ''"'';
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

      const deleteButton = document.createElement("button");
      deleteButton.type = "button";
      deleteButton.className = "history-delete-button";
      deleteButton.textContent = "🗑️ ลบ";
      deleteButton.setAttribute(
        "aria-label",
        "ลบประวัติการออกกำลังกายวันที่ " + formatDate(exercise.date)
      );
      deleteButton.addEventListener("click", async () => {
        if (!window.confirm("ต้องการลบประวัติการออกกำลังกายนี้ใช่ไหม?")) return;
        deleteButton.disabled = true;
        try {
          await apiRequest("exercises/" + encodeURIComponent(exercise.id), {
            method: "DELETE",
          });
          setAuthMessage(exerciseMessage, "ลบประวัติการออกกำลังกายเรียบร้อยแล้ว", false);
          const exercises = await apiRequest("exercises");
          renderWalkStats(exercises);
          renderExerciseHistory(exercises);
        } catch (error) {
          deleteButton.disabled = false;
          handleAuthError(error, exerciseMessage);
        }
      });
      item.appendChild(deleteButton);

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

    const submitButton = registerForm.querySelector("button[type=''submit'']");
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
  const walkingSpeedEl = document.querySelector("#walking-speed");
  const walkingHistory = document.querySelector("#walking-history");
  const walkingHistoryEmpty = document.querySelector("#walking-history-empty");
  const walkingHistoryLoginNote = document.querySelector("#walking-history-login-note");
  const walkingHistoryMessage = document.querySelector("#walking-history-message");
  const walkingSavePanel = document.querySelector("#walking-save-panel");
  const walkingConsent = document.querySelector("#walking-consent");
  const walkingSaveRoute = document.querySelector("#walking-save-route");
  const walkingSaveButton = document.querySelector("#walking-save-button");
  const walkingDiscardButton = document.querySelector("#walking-discard-button");
  const walkingSaveLoginTip = document.querySelector("#walking-save-login-tip");
  const walkingSaveMessage = document.querySelector("#walking-save-message");
  const walkingGpsConsent = document.querySelector("#walking-gps-consent");
  const walkingGpsAllow = document.querySelector("#walking-gps-allow");
  const walkingGpsCancel = document.querySelector("#walking-gps-cancel");
  const walkingPermissionState = document.querySelector("#walking-permission-state");

  let walkingState = "idle";
  let consentReturnState = "idle";
  let historyRouteLine = null;
  let walkingWatchId = null;
  let walkingTimerId = null;
  let walkingStartedDate = "";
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
        ''&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'',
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

  function setWalkingSaveMessage(text, isError) {
    walkingSaveMessage.textContent = text;
    walkingSaveMessage.classList.toggle("error", isError === true);
    walkingSaveMessage.classList.toggle("success", isError !== true);
  }

  function setHistoryMessage(text, isError) {
    walkingHistoryMessage.textContent = text;
    walkingHistoryMessage.classList.toggle("error", isError === true);
    walkingHistoryMessage.classList.toggle("success", isError !== true);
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

  function formatThaiDate(dateText) {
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
    walkingSpeedEl.textContent = formatSpeed(distanceM, currentElapsedMs());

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

  function clearHistoryRoute() {
    if (historyRouteLine && map) map.removeLayer(historyRouteLine);
    historyRouteLine = null;
  }

  function clearMapRoute() {
    clearHistoryRoute();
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
    walkingSavePanel.hidden = true;
    walkingConsent.checked = false;
    walkingConsent.disabled = false;
    walkingSaveRoute.checked = false;
    walkingSaveRoute.disabled = true;
    walkingSaveButton.disabled = true;
    walkingGpsConsent.hidden = true;
    setWalkingSaveMessage("", false);
    setHistoryMessage("", false);
    setWalkMessage("", false);
    updateWalkingUi();
  }

  function updatePermissionStateText() {
    walkingPermissionState.textContent = "";
    if (!navigator.permissions || !navigator.permissions.query) return;

    navigator.permissions
      .query({ name: "geolocation" })
      .then((result) => {
        if (result.state === "granted") {
          walkingPermissionState.textContent =
            "สถานะสิทธิ์ GPS ของเว็บนี้: อนุญาตแล้ว (เบราว์เซอร์จะไม่ถามซ้ำ)";
        } else if (result.state === "denied") {
          walkingPermissionState.textContent =
            "สถานะสิทธิ์ GPS ของเว็บนี้: ถูกปฏิเสธ — ต้องเปิดสิทธิ์ตำแหน่งในการตั้งค่าเบราว์เซอร์ก่อน";
        } else {
          walkingPermissionState.textContent =
            "สถานะสิทธิ์ GPS ของเว็บนี้: ยังไม่ได้อนุญาต เบราว์เซอร์จะถามเมื่อกดปุ่มด้านล่าง";
        }
      })
      .catch(() => {});
  }

  function openGpsConsent() {
    if (
      walkingState === "requesting" ||
      walkingState === "walking" ||
      walkingState === "paused" ||
      walkingState === "consent"
    ) {
      return;
    }

    consentReturnState = walkingState;
    walkingState = "consent";
    walkingGpsConsent.hidden = false;
    updateWalkingButtons();
    setStatus("รออนุญาตใช้ GPS");
    setWalkMessage(
      "กรุณายืนยันการขออนุญาตใช้ตำแหน่ง GPS ก่อนเริ่มติดตาม",
      false
    );
    updatePermissionStateText();
    walkingGpsConsent.scrollIntoView({ behavior: "smooth", block: "nearest" });
  }

  function cancelGpsConsent() {
    if (walkingState !== "consent") return;
    walkingState = consentReturnState || "idle";
    walkingGpsConsent.hidden = true;
    updateWalkingButtons();
    setStatus(walkingState === "finished" ? "สิ้นสุดการเดิน" : "ยังไม่เริ่ม");
    setWalkMessage("ยกเลิกการเริ่มเดินแล้ว ยังไม่มีการติดตามตำแหน่ง", false);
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
    walkingStartedDate = todayIso();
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

    if (document.hidden) {
      walkingState = "idle";
      setStatus("ยังไม่เริ่ม");
      setWalkMessage(
        "คุณออกจากหน้านี้ก่อนเริ่มติดตาม จึงยังไม่เริ่มติดตามตำแหน่ง",
        true
      );
      stopMotionListener();
      if (motionState === "checking") setMotionState("unsupported");
      updateWalkingButtons();
      return;
    }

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
    prepareSavePanel();
  }

  function prepareSavePanel() {
    walkingConsent.checked = false;
    walkingConsent.disabled = false;
    walkingSaveRoute.checked = false;
    walkingSaveRoute.disabled = true;
    walkingSaveButton.disabled = true;
    setWalkingSaveMessage("", false);
    const tokens = authTokens();
    walkingSaveLoginTip.hidden = Boolean(tokens.token || tokens.refreshToken);
    walkingSavePanel.hidden = false;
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

    if (motionState === "supported") {
      appendSummaryRow(
        "จำนวนก้าว (จากเซนเซอร์)",
        steps.toLocaleString("th-TH") + " ก้าว"
      );
    } else {
      appendSummaryRow("จำนวนก้าว", "อุปกรณ์ไม่รองรับการนับก้าว จึงไม่แสดงจำนวนก้าว");
    }

    appendSummaryRow("ระยะทางรวม", formatDistance(distanceM));
    appendSummaryRow("เวลาที่ใช้เดิน", formatDuration(elapsedMs));
    appendSummaryRow("ความเร็วเฉลี่ย", formatSpeed(distanceM, elapsedMs));

    walkingSummary.hidden = false;
    walkingSummary.scrollIntoView({ behavior: "smooth", block: "nearest" });
  }

  function renderWalkingHistory(exercises) {
    walkingHistory.innerHTML = "";

    if (!exercises || exercises.length === 0) {
      walkingHistoryEmpty.hidden = false;
      return;
    }

    walkingHistoryEmpty.hidden = true;

    exercises.forEach((exercise) => {
      const item = document.createElement("li");

      const date = document.createElement("span");
      date.className = "history-date";
      date.textContent = "📅 " + formatThaiDate(exercise.date);

      const stepsText = document.createElement("span");
      stepsText.className = "history-meta";
      stepsText.textContent =
        exercise.steps === null || exercise.steps === undefined
          ? "👣 ไม่มีข้อมูลจำนวนก้าว"
          : "👣 " + formatNumber(exercise.steps) + " ก้าว";

      const distanceText = document.createElement("span");
      distanceText.className = "history-meta";
      distanceText.textContent =
        "📏 " +
        (exercise.distanceKm === null || exercise.distanceKm === undefined
          ? "ไม่ระบุ"
          : formatDistance(exercise.distanceKm * 1000));

      const timeText = document.createElement("span");
      timeText.className = "history-meta";
      timeText.textContent = "⏱️ " + formatNumber(exercise.minutes) + " นาที";

      const speedText = document.createElement("span");
      speedText.className = "history-meta";
      speedText.textContent =
        "⚡ " +
        (exercise.distanceKm && exercise.minutes
          ? formatSpeed(exercise.distanceKm * 1000, exercise.minutes * 60000)
          : "0.00 กม./ชม.");

      item.append(date, stepsText, distanceText, timeText, speedText);

      if (Array.isArray(exercise.route) && exercise.route.length >= 2) {
        const routeButton = document.createElement("button");
        routeButton.type = "button";
        routeButton.className = "history-route-button";
        routeButton.textContent = "🗺️ ดูเส้นทาง";
        routeButton.addEventListener("click", () => {
          if (walkingState === "walking" || walkingState === "paused") {
            setHistoryMessage("สิ้นสุดการเดินก่อนจึงจะดูเส้นทางย้อนหลังได้", true);
            return;
          }
          showHistoryRoute(exercise.route, exercise.date);
        });
        item.appendChild(routeButton);
      }

      const deleteButton = document.createElement("button");
      deleteButton.type = "button";
      deleteButton.className = "history-delete-button";
      deleteButton.textContent = "🗑️ ลบ";
      deleteButton.setAttribute(
        "aria-label",
        "ลบประวัติการเดินวันที่ " + formatThaiDate(exercise.date)
      );
      deleteButton.addEventListener("click", async () => {
        if (!window.confirm("ต้องการลบประวัติการเดินนี้ใช่ไหม?")) return;
        deleteButton.disabled = true;
        try {
          await apiRequest("exercises/" + encodeURIComponent(exercise.id), {
            method: "DELETE",
          });
          item.remove();
          if (walkingHistory.children.length === 0) {
            walkingHistoryEmpty.hidden = false;
          }
          setHistoryMessage("ลบประวัติการเดินเรียบร้อยแล้ว", false);
        } catch (error) {
          deleteButton.disabled = false;
          if (error.status === 401) {
            clearAuthSession();
            walkingHistory.innerHTML = "";
            walkingHistoryEmpty.hidden = true;
            walkingHistoryLoginNote.hidden = false;
            setHistoryMessage("เซสชันหมดอายุ กรุณาเข้าสู่ระบบใหม่", true);
          } else {
            setHistoryMessage(error.message, true);
          }
        }
      });
      item.appendChild(deleteButton);

      walkingHistory.appendChild(item);
    });
  }

  async function loadWalkingHistory() {
    const tokens = authTokens();
    if (!tokens.token && !tokens.refreshToken) {
      walkingHistory.innerHTML = "";
      walkingHistoryEmpty.hidden = true;
      walkingHistoryLoginNote.hidden = false;
      setHistoryMessage("", false);
      return;
    }

    walkingHistoryLoginNote.hidden = true;

    try {
      const exercises = await apiRequest("exercises?type=walk");
      renderWalkingHistory(Array.isArray(exercises) ? exercises : []);
      setHistoryMessage("", false);
    } catch (error) {
      if (error.status === 401) {
        clearAuthSession();
        walkingHistory.innerHTML = "";
        walkingHistoryEmpty.hidden = true;
        walkingHistoryLoginNote.hidden = false;
        setHistoryMessage("", false);
      } else {
        setHistoryMessage(error.message, true);
      }
    }
  }

  function collectRoutePoints() {
    const points = [];
    routeSegments.forEach((segment) => {
      segment.forEach((pair) => {
        points.push([
          Math.round(pair[0] * 1000000) / 1000000,
          Math.round(pair[1] * 1000000) / 1000000,
        ]);
      });
    });
    return points;
  }

  function showHistoryRoute(route, dateText) {
    if (!map) return;
    clearHistoryRoute();
    const latlngs = route
      .map((pair) => [Number(pair[0]), Number(pair[1])])
      .filter((pair) => Number.isFinite(pair[0]) && Number.isFinite(pair[1]));
    if (latlngs.length < 2) {
      setHistoryMessage("เส้นทางที่บันทึกไว้มีจุดไม่พอจะแสดงผล", true);
      return;
    }
    historyRouteLine = LEAFLET.polyline(latlngs, {
      color: "#8b5cf6",
      weight: 4,
      dashArray: "6 6",
      lineJoin: "round",
    }).addTo(map);
    map.fitBounds(historyRouteLine.getBounds(), { padding: [20, 20] });
    setHistoryMessage(
      "🗺️ กำลังแสดงเส้นทางจากประวัติวันที่ " +
        formatThaiDate(dateText) +
        " (เห็นได้เฉพาะคุณ)",
      false
    );
  }

  walkingStartButton.addEventListener("click", openGpsConsent);
  walkingGpsAllow.addEventListener("click", startWalking);
  walkingGpsCancel.addEventListener("click", cancelGpsConsent);
  walkingPauseButton.addEventListener("click", pauseWalking);
  walkingResumeButton.addEventListener("click", resumeWalking);
  walkingFinishButton.addEventListener("click", finishWalking);

  walkingConsent.addEventListener("change", () => {
    walkingSaveButton.disabled = !walkingConsent.checked;
    walkingSaveRoute.disabled = !walkingConsent.checked;
    if (!walkingConsent.checked) walkingSaveRoute.checked = false;
  });

  walkingDiscardButton.addEventListener("click", () => {
    walkingSavePanel.hidden = true;
    setWalkMessage("ไม่บันทึกประวัติการเดินครั้งนี้", false);
  });

  walkingSaveButton.addEventListener("click", async () => {
    if (!walkingConsent.checked) {
      setWalkingSaveMessage("กรุณาติ๊กยินยอมก่อนบันทึกประวัติ", true);
      return;
    }

    const tokens = authTokens();
    if (!tokens.token && !tokens.refreshToken) {
      walkingSaveLoginTip.hidden = false;
      setWalkingSaveMessage("กรุณาเข้าสู่ระบบก่อนบันทึกประวัติการเดิน", true);
      return;
    }

    const seconds = Math.round(elapsedMs / 1000);
    const minutes = Math.min(1440, Math.max(1, Math.round(seconds / 60)));
    const distanceKm = Math.round((distanceM / 1000) * 100) / 100;
    const routePoints = walkingSaveRoute.checked ? collectRoutePoints() : [];

    const body = {
      type: "walk",
      date: walkingStartedDate || todayIso(),
      minutes,
      distanceKm,
      steps: motionState === "supported" ? steps : null,
      note: "บันทึกจากหน้า Walking Tracker (GPS)",
    };
    if (routePoints.length >= 2) body.route = routePoints;

    try {
      await apiRequest("exercises", {
        method: "POST",
        body,
      });
      if (routePoints.length >= 2) {
        setWalkingSaveMessage(
          "บันทึกประวัติพร้อมเส้นทางเรียบร้อยแล้ว (พิกัดเก็บในบัญชีของคุณเท่านั้น)",
          false
        );
      } else {
        setWalkingSaveMessage(
          "บันทึกประวัติการเดินเรียบร้อยแล้ว (ไม่ได้บันทึกพิกัดเส้นทาง)",
          false
        );
      }
      walkingSaveButton.disabled = true;
      walkingConsent.disabled = true;
      walkingSaveRoute.disabled = true;
      await loadWalkingHistory();
    } catch (error) {
      if (error.status === 401) {
        walkingSaveLoginTip.hidden = false;
        setWalkingSaveMessage("เซสชันหมดอายุ กรุณาเข้าสู่ระบบใหม่ก่อนบันทึก", true);
      } else {
        setWalkingSaveMessage(error.message, true);
      }
    }
  });

  document.addEventListener("visibilitychange", () => {
    if (document.hidden && walkingState === "walking") {
      pauseWalking();
      setWalkMessage(
        "หยุดติดตามตำแหน่งชั่วคราวเพราะคุณออกจากหน้านี้ — กด \"เดินต่อ\" เพื่อติดตามอีกครั้ง",
        false
      );
    }
  });

  window.addEventListener("pagehide", () => {
    stopWatching();
    stopMotionListener();
    if (walkingTimerId) {
      window.clearInterval(walkingTimerId);
      walkingTimerId = null;
    }
  });

  if (!("DeviceMotionEvent" in window)) {
    setMotionState("unsupported");
  } else {
    updateWalkingUi();
  }
  updateWalkingButtons();
  loadWalkingHistory();
}
', 'text/javascript; charset=utf-8', now())
on conflict (path) do update set kind = excluded.kind, title = excluded.title, content = excluded.content, content_type = excluded.content_type, synced_at = excluded.synced_at;

