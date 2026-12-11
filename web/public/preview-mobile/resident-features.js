let newsRequest;
let newsFetchedAt = 0;
let weatherRequest;
let weatherFetchedAt = 0;
let highlightsTimer;

function activeProfile() {
  const email = sessionStorage.getItem('wero-account-email');
  if (!email) return null;
  const saved = JSON.parse(localStorage.getItem('wero-profile:' + email) || '{}');
  return {email, ...saved};
}
function startResidentSession(value, name, google) {
  const email = value.trim().toLowerCase();
  sessionStorage.setItem('wero-account-email', email);
  const profile = activeProfile();
  profile.name = name?.trim() || profile.name || 'Warga Wero';
  profile.username ||= '';
  profile.google = google;
  localStorage.setItem('wero-profile:' + email, JSON.stringify(profile));
}
function residentName() {
  const profile = activeProfile();
  if (!profile) return 'Tamu Wero';
  return profile.name + (profile.username ? ' · @' + profile.username : '');
}
function mountProfile() {
  const anchor = main.querySelector('.profile-heading');
  const profile = activeProfile();
  const section = document.createElement('section');
  section.className = 'identity-sheet';
  anchor.after(section);
  if (!profile) {
    section.innerHTML = '<h2>Profil tamu</h2><p>Masuk untuk memasang nama di kiriman komunitas.</p><a class="textlink" href="#masuk">Masuk ke Wero →</a>';
    return;
  }
  section.innerHTML = `<div class="identity-heading"><img src="./atlas/tera-sapa.svg" alt=""><div><h2></h2><span></span></div></div>
    <details><summary>Edit identitas publik</summary>
      <form data-local-form><label>Nama<input name="name" maxlength="40" required></label>
      <label>Username<input name="username" placeholder="nama_panggilan" pattern="[a-zA-Z0-9_]{3,24}" title="3–24 huruf, angka, atau garis bawah" required></label>
      <button class="btn">Simpan perubahan</button></form></details>
    <div class="account-line"><small>Email login</small><span data-email></span></div>
    <div class="account-line"><small>Kata sandi</small><span data-password></span></div>
    <small role="status"></small>`;
  const form = section.querySelector('form');
  const paint = () => {
    section.querySelector('h2').textContent = profile.name;
    section.querySelector('.identity-heading span').textContent = profile.username ? '@' + profile.username : 'Username belum diatur';
    form.elements.name.value = profile.name;
    form.elements.username.value = profile.username;
  };
  paint();
  section.querySelector('[data-email]').textContent = profile.email;
  section.querySelector('[data-password]').innerHTML = profile.google ? 'Dikelola oleh Google' : '<a href="#reset-sandi">Atur ulang kata sandi →</a>';
  form.onsubmit = event => {
    event.preventDefault();
    const name = form.elements.name.value.trim();
    if (!name) { form.elements.name.focus(); return; }
    profile.name = name;
    profile.username = form.elements.username.value.trim();
    localStorage.setItem('wero-profile:' + profile.email, JSON.stringify(profile));
    paint();
    section.querySelector('details').open = false;
    section.querySelector('[role=status]').textContent = 'Identitas tersimpan untuk kiriman berikutnya.';
  };
}
function persistReports() {
  sessionStorage.setItem('wero-demo-reports', JSON.stringify(myReports));
}

async function saveResidentReport(form) {
  const message = form.querySelector('[data-form-result]');
  const submit = form.querySelector('button[type=submit],button.btn');
  if (submit.disabled) return;
  submit.disabled = true;
  let report;
  try {
    const file = form.querySelector('[type=file]').files[0];
    if (file && (file.size > 750000 || !['image/png','image/jpeg','image/webp'].includes(file.type))) throw Error('Pilih JPG, PNG, atau WebP di bawah 750 KB.');
    let photo = '';
    if (file) photo = await new Promise((resolve,reject) => {
      const reader = new FileReader();
      reader.onload = () => resolve(reader.result);
      reader.onerror = () => reject(Error('Foto gagal dibaca.'));
      reader.readAsDataURL(file);
    });
    report = {author:residentName(), category:form.querySelector('select').value, location:form.querySelector('#report-location').value.trim(), note:form.querySelector('textarea').value.trim(), photo, created:Date.now(), review:form.querySelector('[name=submit-news]').checked ? 'pending' : ''};
    if (!report.location || !report.note) throw Error('Isi lokasi dan kondisi.');
    myReports.unshift(report);
    try { persistReports(); } catch { myReports.shift(); throw Error('Penyimpanan penuh. Coba tanpa foto.'); }
    communityTab = 'Saya';
    location.hash = 'komunitas';
  } catch (error) { message.textContent = error.message; }
  finally { submit.disabled = false; }
}

function mountResidentFeatures(page) {
  clearInterval(highlightsTimer);
  if (page === 'profil') mountProfile();
  if (page === 'buat-laporan') {
    main.querySelector('#report-note').insertAdjacentHTML('afterend','<label>Foto opsional (maks. 750 KB)<input type="file" accept="image/jpeg,image/png,image/webp"></label><label><input type="checkbox" name="submit-news"> Ajukan ke redaksi Explore</label>');
  }
  if (page === 'komunitas') {
    main.querySelectorAll('.village-post').forEach((post,index) => {
      const item = myReports[index];
      if (!item) return;
      post.querySelector('.village-post-author').textContent = (item.author || 'Warga Wero') + ' · Laporan warga';
      if (item.photo && /^data:image\/(jpeg|png|webp);base64,/.test(item.photo)) {
        const img = new Image(); img.src = item.photo; img.alt = 'Foto dari pengirim laporan'; img.className='resident-photo'; post.append(img);
      }
      const actions = document.createElement('div');
      actions.className='resident-editor report-actions';
      actions.innerHTML = '<div><button data-like></button> <button data-share>Bagikan</button></div><div data-comments></div><form data-local-form><input required maxlength="200" aria-label="Komentar" placeholder="Tulis komentar"><button>Kirim</button></form><small role="status"></small>';
      post.append(actions);
      const like = actions.querySelector('[data-like]');
      const update = () => {
        like.textContent = item.liked ? 'Disukai · 1' : 'Suka';
        like.setAttribute('aria-pressed',String(!!item.liked));
        actions.querySelector('[data-comments]').replaceChildren(...(item.comments || []).map(c => {
          const p=document.createElement('p'); p.textContent=c; return p;
        }));
      };
      like.onclick=()=>{item.liked=!item.liked;persistReports();update();};
      actions.querySelector('form').onsubmit=e=>{e.preventDefault();const field=e.target.querySelector('input');if(field.value.trim()){(item.comments ||= []).push(residentName()+' · '+field.value.trim());persistReports();field.value='';update();}};
      actions.querySelector('[data-share]').onclick=async()=>{const text=item.location+' — '+item.note;try {if(navigator.share) await navigator.share({text});else {await navigator.clipboard.writeText(text);actions.querySelector('small').textContent='Teks laporan disalin.';}}catch(e){if(e.name!=='AbortError')actions.querySelector('small').textContent=text;}};
      update();
    });
  }
  if (page === 'explore' || page === 'beranda') mountNews(page);
}
function weatherElement(tag, className, text) {
  const el = document.createElement(tag);
  el.className = className;
  if (text != null) el.textContent = text;
  return el;
}

const forecastStorageKey = 'wero-kemayoran-forecast-v1';

function validForecastRows(rows) {
  return Array.isArray(rows) ? rows.filter(row => row && Number.isFinite(row.t) &&
    typeof row.weather_desc === 'string' && /^\d{4}-\d{2}-\d{2} \d{2}:\d{2}/.test(row.local_datetime))
    .sort((a,b) => a.local_datetime.localeCompare(b.local_datetime)) : [];
}

async function loadForecast() {
  try {
    const response = await fetch('/api/weather/kemayoran', {signal:AbortSignal.timeout(6500)});
    if (!response.ok) throw Error();
    const payload = await response.json();
    const rows = validForecastRows(payload.data[0].cuaca.flat());
    if (!rows.length) throw Error();
    try { localStorage.setItem(forecastStorageKey, JSON.stringify(rows)); } catch {}
    return {rows, stored:false};
  } catch {
    let saved = [];
    try { saved = validForecastRows(JSON.parse(localStorage.getItem(forecastStorageKey))); } catch {}
    let bundled = [];
    try {
      const res = await fetch('./kemayoran-snapshot.json');
      if (res.ok) bundled = validForecastRows(await res.json());
    } catch {}
    const rows = saved.length && (!bundled.length || saved.at(-1).local_datetime >= bundled.at(-1).local_datetime)
      ? saved : bundled;
    return {rows, stored:true};
  }
}

function dailyForecast() {
  if (!weatherRequest || Date.now() - weatherFetchedAt > 600000) {
    weatherFetchedAt = Date.now();
    weatherRequest = loadForecast().then(result => {
      if (result.stored) weatherRequest = null;
      return result;
    });
  }
  return weatherRequest;
}

function skySymbol(slot) {
  const condition = slot.weather_desc.toLowerCase();
  const hour = Number(slot.local_datetime.slice(11,13));
  const night = hour < 6 || hour >= 18;
  if (/petir|badai/.test(condition)) return 'storm';
  if (/hujan|gerimis/.test(condition)) return 'rain';
  if (/kabut|asap|udara kabur/.test(condition)) return 'mist';
  if (/cerah berawan/.test(condition)) return night ? 'partlyNight' : 'partly';
  if (/berawan|awan/.test(condition)) return 'cloud';
  if (/cerah/.test(condition)) return night ? 'night' : 'clear';
  return 'unknown';
}

function nationalBulletins() {
  if (!newsRequest || Date.now() - newsFetchedAt > 60000) {
    newsFetchedAt = Date.now();
    newsRequest = fetch('https://www.bmkg.go.id/alerts/nowcast/id', {cache:'no-store',signal:AbortSignal.timeout(8000)})
      .then(response => { if (!response.ok) throw Error(); return response.text(); })
      .then(xml => {
        const feed = new DOMParser().parseFromString(xml,'application/xml');
        if (!feed.querySelector('channel')) throw Error();
        return [...feed.querySelectorAll('item')].map(item => ({
          title:item.querySelector('title')?.textContent,
          date:new Date(item.querySelector('pubDate')?.textContent),
          link:item.querySelector('link')?.textContent?.trim(),
          description:item.querySelector('description')?.textContent
        })).filter(item => item.title && Number.isFinite(item.date.getTime())).sort((a,b)=>b.date-a.date);
      }).catch(() => { newsRequest = null; return null; });
  }
  return newsRequest;
}

// Decorative field illustrations keep their meaning separate from the live forecast.
function weatherArt(kind) {
  if (kind === 'forecast') return '<span class="forecast-symbol" aria-hidden="true"></span>';
  const drawing = '<g fill="none" stroke="#63839a"><ellipse cx="77" cy="66" rx="58" ry="37" transform="rotate(-32 77 66)"/><ellipse cx="77" cy="66" rx="44" ry="25" transform="rotate(-32 77 66)"/><ellipse cx="77" cy="66" rx="27" ry="13" transform="rotate(-32 77 66)"/><path d="M0 89L134 28M65 0l31 98" stroke-dasharray="2 5"/></g><circle cx="83" cy="61" r="7" fill="#ff985d"/><circle cx="83" cy="61" r="2.5" fill="#12263f"/>';
  return '<svg class="weather-art" aria-hidden="true" viewBox="0 0 132 98">'+drawing+'</svg>';
}

function createWeatherCard(kind) {
  const forecast = kind === 'forecast';
  const card = weatherElement('article', 'weather-card ' + kind + '-card');
  card.id = 'weather-' + kind;
  card.innerHTML = '<div class="weather-mast"><div><small>BMKG · '+(forecast ? 'Kemayoran, Jakarta' : 'Indonesia')+
    '</small><h2>'+(forecast ? 'Prakiraan hari ini' : 'Kabar cuaca nasional')+'</h2></div>'+weatherArt(kind)+'</div><div class="weather-content" aria-live="polite"></div>';
  return card;
}

function retryWeather(box, message, load) {
  const retry = weatherElement('button', 'weather-retry', 'Coba lagi');
  retry.type = 'button';
  retry.onclick = load;
  box.replaceChildren(weatherElement('p', 'weather-message', message), retry);
}

function forecastCard(compact) {
  const card = createWeatherCard('forecast');
  const box = card.lastElementChild;
  async function load() {
    box.textContent = 'Memuat prakiraan…';
    const {rows, stored} = await dailyForecast();
    if (!rows.length) return retryWeather(box, 'Prakiraan BMKG belum tersedia di perangkat ini.', load);
    const nowWib = new Date(Date.now() + 7 * 3600000).toISOString().replace('T',' ');
    const today = nowWib.slice(0,10);
    const day = rows.find(slot => slot.local_datetime.slice(0,10) >= today)?.local_datetime.slice(0,10)
      || rows.at(-1).local_datetime.slice(0,10);
    const slots = rows.filter(slot => slot.local_datetime.startsWith(day));
    const current = slots.findLast(slot => slot.local_datetime <= nowWib) || slots[0];
    const dayLabel = new Date(day+'T12:00:00+07:00').toLocaleDateString('id-ID',{
      day:'numeric', month:'short', year:'numeric', timeZone:'Asia/Jakarta'
    });
    const title = day < today ? 'Arsip prakiraan' : 'Prakiraan';
    card.querySelector('h2').textContent = day === today ? 'Prakiraan hari ini' : title+' '+dayLabel;
    const symbol = skySymbol(current);
    card.querySelector('.forecast-symbol').innerHTML = icon(symbol);
    card.dataset.sky = symbol;
    const strip = weatherElement('ul', 'forecast-grid');
    if (!compact) {
      strip.tabIndex = 0;
      strip.setAttribute('aria-label', 'Prakiraan per jam, geser untuk melihat jam berikutnya');
    }
    const start = Math.max(0, Math.min(slots.indexOf(current), slots.length - 3));
    const visible = compact ? slots.slice(start,start+3) : slots;
    for (const slot of visible) {
      const cell = weatherElement('li', 'forecast-slot');
      cell.innerHTML = icon(skySymbol(slot));
      cell.prepend(weatherElement('small', '', slot.local_datetime.slice(11,16)+' WIB'));
      cell.append(
        weatherElement('strong', '', slot.t == null ? '—' : slot.t+'°C'),
        weatherElement('span', '', slot.weather_desc || ''));
      strip.append(cell);
    }
    const note = weatherElement('small', 'forecast-note', (stored ? 'Salinan BMKG · ' : 'BMKG · ') + dayLabel);
    if (current.analysis_date) {
      const issued = new Date(current.analysis_date.replace(/Z?$/, 'Z'));
      if (Number.isFinite(issued.getTime())) note.textContent += ' · Terbit '+issued.toLocaleString('id-ID',{
        day:'numeric', month:'short', hour:'2-digit', minute:'2-digit', timeZone:'Asia/Jakarta'
      })+' WIB';
    }
    box.replaceChildren(strip,note);
  }
  load();
  return card;
}

function bulletinTime(date) {
  const time = weatherElement('time', 'bulletin-issued', date.toLocaleString('id-ID', {
    day:'numeric', month:'short', year:'numeric', hour:'2-digit', minute:'2-digit', timeZone:'Asia/Jakarta'
  })+' WIB');
  time.dateTime = date.toISOString();
  return time;
}

const regionalWeather = {
  'merapi-sleman': {regency: /\bsleman\b/i, province: /yogyakarta|jogjakarta/i},
  'semeru-lumajang': {regency: /\blumajang\b/i, province: /jawa timur/i},
  'marapi-agam': {regency: /\bagam\b/i, province: /sumatera barat|sumatra barat/i},
};

async function regionalAlertDetail(item, region) {
  // Accept only the official detail URLs advertised by BMKG's Indonesian feed.
  if (!/^https:\/\/www\.bmkg\.go\.id\/alerts\/nowcast\/id\/[\w-]+_alert\.xml$/i.test(item.link ?? '')) return null;
  try {
    const response = await fetch(item.link, {signal: AbortSignal.timeout(6500)});
    if (!response.ok) return null;
    const xml = new DOMParser().parseFromString(await response.text(), 'application/xml');
    const value = (node, tag) => node.querySelector(tag)?.textContent.trim() ?? '';
    if (value(xml, 'status') !== 'Actual' || value(xml, 'scope') !== 'Public' ||
        !['Alert', 'Update'].includes(value(xml, 'msgType'))) return null;

    for (const info of xml.querySelectorAll('info')) {
      const start = new Date(value(info, 'effective'));
      const end = new Date(value(info, 'expires'));
      if (!(start <= new Date() && end > new Date())) continue;
      const areas = [...info.querySelectorAll('areaDesc')]
        .map(node => node.textContent.trim())
        .filter(name => region.regency.test(name));
      const title = value(info, 'event') || value(info, 'headline');
      if (!areas.length || !title) continue;
      return {title, areas, start, end, instruction: value(info, 'instruction'), link: item.link};
    }
  } catch {
    // Without the official area and expiry, leave this slot empty.
  }
  return null;
}

async function mountRegionalAlert(slot, area) {
  const region = regionalWeather[area.id];
  if (!region) return;
  const items = await nationalBulletins();
  const candidates = (items ?? []).filter(item => region.province.test(item.title)).slice(0, 3);
  const details = await Promise.all(candidates.map(item => regionalAlertDetail(item, region)));
  const alert = details.filter(item => item && item.end > new Date())
    .sort((a,b) => b.start - a.start)[0];
  if (!slot.isConnected || !alert) return;

  const card = weatherElement('section', 'regional-alert');
  const until = bulletinTime(alert.end);
  until.prepend('Berlaku sampai ');
  const source = weatherElement('a', 'textlink', 'Buka peringatan BMKG ↗');
  source.href = alert.link;
  source.target = '_blank';
  source.rel = 'noopener noreferrer';
  card.append(
    weatherElement('p', 'regional-alert-source', 'Peringatan aktif · BMKG'),
    weatherElement('h2', '', alert.title),
    weatherElement('p', '', alert.areas.join(' · ')),
    until,
  );
  if (alert.instruction) card.append(weatherElement('p', '', alert.instruction));
  card.append(source);
  slot.replaceChildren(card);
  setTimeout(() => card.remove(), alert.end - Date.now());
}

function nationalCard(compact) {
  const card = createWeatherCard('national');
  const box = card.lastElementChild;
  async function load() {
    box.textContent = 'Memuat buletin cuaca…';
    const items = await nationalBulletins();
    if (!items) return retryWeather(box, 'Buletin BMKG belum dapat dimuat.', load);
    const calendar = new Intl.DateTimeFormat('id-ID', {timeZone:'Asia/Jakarta'});
    const today = calendar.format(new Date());
    const latest = items.filter(item => calendar.format(item.date) === today);
    if (!latest.length) { box.textContent = 'Belum ada buletin nasional hari ini (WIB).'; return; }
    box.replaceChildren();
    for (const item of latest.slice(0, compact ? 1 : 8)) {
      const row = weatherElement(compact ? 'a' : 'details', 'weather-story');
      const heading = compact ? row : document.createElement('summary');
      heading.append(bulletinTime(item.date), weatherElement('strong', '', item.title));
      if (compact) {
        row.href = '#explore';
        heading.append(weatherElement('span','weather-read','Lihat buletin →'));
        row.addEventListener('click', () => requestAnimationFrame(() => document.getElementById('weather-national')?.scrollIntoView({block:'start'})));
      } else {
        const body = weatherElement('div', 'bulletin-text');
        for (const paragraph of (item.description || 'Rincian belum tersedia.').split(/\r?\n+/).filter(Boolean)) {
          body.append(weatherElement('p', '', paragraph));
        }
        row.append(heading, body);
      }
      box.append(row);
    }
  }
  load();
  return card;
}

function mountNews(page) {
  const compact = page === 'beranda';
  const weather = forecastCard(compact);
  const national = nationalCard(compact);
  const approved = myReports.filter(report => report.review === 'approved');
  const articles=approved.map(r=>{const a=document.createElement('article');a.className='resident-editor';a.innerHTML='<small></small><h3></h3><p></p>';a.firstChild.textContent='Kabar warga · '+r.author+' · '+new Date(r.created).toLocaleDateString('id-ID');a.querySelector('h3').textContent=r.location;a.querySelector('p').textContent=r.note;return a;});
  if (page === 'explore') {
    mountRegionalAlert(main.querySelector('[data-regional-alert]'), currentArea());
    main.querySelector('.explore-stream').after(weather, national, ...articles);
    const pending=myReports.filter(r=>r.review==='pending');
    if(pending.length){const desk=document.createElement('details');desk.className='resident-editor';desk.innerHTML='<summary>Simulasi admin · Antrean redaksi</summary>';for(const r of pending){const line=document.createElement('p');line.textContent=r.location+' — '+r.note;desk.append(line);for(const [label,state] of [['Setujui','approved'],['Tolak','rejected']]){const b=document.createElement('button');b.textContent=label;b.onclick=()=>{r.review=state;persistReports();render();};desk.append(b);}}national.after(desk);}
    return;
  }
  const archive = main.querySelector('.home-bulletin');
  const panel = archive.parentElement;
  panel.setAttribute('aria-label', 'Sorotan hari ini');
  const track = weatherElement('div', 'highlights-track');
  track.tabIndex = 0;
  track.setAttribute('role', 'region');
  track.setAttribute('aria-label', 'Sorotan, geser atau gunakan panah kiri dan kanan');
  const slides = [archive, national, weather, ...articles];
  track.append(slides.at(-1), ...slides.slice(0,-1));
  panel.append(weatherElement('h2', 'highlights-title', 'Sorotan'), track);

  const reduced = matchMedia('(prefers-reduced-motion: reduce)');
  function nearestSlide() {
    return [...track.children].reduce((closest, slide) =>
      Math.abs(slide.offsetLeft-track.scrollLeft) < Math.abs(closest.offsetLeft-track.scrollLeft) ? slide : closest);
  }

  // Keep a real, interactive neighbour on either side, including at the wrap.
  // Moving nodes preserves loaded forecasts, report links and keyboard focus.
  function centerEdge() {
    if (!track.isConnected) return;
    const current = nearestSlide();
    if (current === track.firstElementChild) track.prepend(track.lastElementChild);
    else if (current === track.lastElementChild) track.append(track.firstElementChild);
    else return;
    track.scrollTo({left:current.offsetLeft,behavior:'instant'});
  }
  track.scrollLeft = archive.offsetLeft;
  let settle;
  track.addEventListener('scroll',()=>{
    clearTimeout(settle);
    settle = setTimeout(centerEdge,120);
  },{passive:true});

  function advance(direction) {
    centerEdge();
    const current = nearestSlide();
    const target = direction>0 ? current.nextElementSibling : current.previousElementSibling;
    if (target) track.scrollTo({left:target.offsetLeft,behavior:reduced.matches ? 'instant' : 'smooth'});
  }

  let dragStart = null;
  let suppressClick = false;
  track.addEventListener('pointerdown',event=>{
    suppressClick = false;
    if (event.pointerType === 'mouse' && event.button === 0) dragStart = event.clientX;
  });
  track.addEventListener('dragstart',event=>event.preventDefault());
  track.addEventListener('pointermove',event=>{
    if (dragStart === null || event.buttons !== 1) return;
    const distance = event.clientX-dragStart;
    if (Math.abs(distance)<35) return;
    suppressClick = true;
    dragStart = null;
    track.setPointerCapture(event.pointerId);
    advance(distance<0 ? 1 : -1);
  });
  for (const event of ['pointerup','pointercancel']) track.addEventListener(event,()=>{ dragStart=null; });
  track.addEventListener('click',event=>{
    if (suppressClick) { event.preventDefault(); event.stopPropagation(); suppressClick=false; }
  },true);
  track.addEventListener('keydown', event => {
    if (event.key !== 'ArrowLeft' && event.key !== 'ArrowRight') return;
    event.preventDefault();
    advance(event.key === 'ArrowLeft' ? -1 : 1);
  });
  // Reading or navigating manually gives the resident control for this visit.
  const stop = () => clearInterval(highlightsTimer);
  for (const event of ['pointerdown','touchstart','focusin','wheel']) track.addEventListener(event, stop, {passive:true});
  highlightsTimer = setInterval(() => {
    if (!document.hidden && !reduced.matches && !track.matches(':hover') && !document.querySelector('dialog[open]')) advance(1);
  }, 7000);
}
