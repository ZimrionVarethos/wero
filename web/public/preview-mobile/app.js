function icon(name) {
  return '<svg class="ico solar-icon" aria-hidden="true" viewBox="0 0 24 24"><use href="#solar-'+name+'"/></svg>';
}
document.querySelectorAll('[data-icon]').forEach(el => el.insertAdjacentHTML('afterbegin', icon(el.dataset.icon)));
const main = document.querySelector('main');
const source = 'https://geologi.esdm.go.id/index.php/media-center/laporan-aktivitas-gunung-merapi-6-12-maret-2026';
const points = [
  {id:'hall', type:'posko', cat:'Posko', name:'Balai desa', x:29, y:46, desc:'Meja koordinasi warga dan relawan.'},
  {id:'field', type:'meet', cat:'Titik kumpul', name:'Lapangan dusun', x:65, y:55, desc:'Lapangan terbuka di sebelah timur balai desa.'},
  {id:'clinic', type:'health', cat:'Kesehatan', name:'Pos kesehatan', x:79, y:35, desc:'Lokasi layanan kesehatan dalam skenario desa.'}
];
const back = '<a class="back" href="#beranda">'+icon('back')+'Beranda</a>';
const steps = ['Tercatat di posko','Tim 2 menerima tugas','Tim 2 sudah berangkat','Pendampingan selesai'];
const needs = ['Kendaraan aksesibel','Pendamping evakuasi','Transportasi keluarga'];
let stage = Number(sessionStorage.getItem('wero-demo-stage') ?? -1);
const unspecifiedNeed = 'Jenis bantuan belum disebutkan';
const defaultSosPlace = 'Balai dusun (contoh)';
let need = needs[sessionStorage.getItem('wero-demo-need') ?? ''] ?? unspecifiedNeed;
let sosPlace = sessionStorage.getItem('wero-demo-place') || defaultSosPlace;
let saved = false, saving = false, saveMessage = '', worker;
let mapZoom = 0;
let selected = 'hall', filter = 'Semua', chatTopic = -1, communityTab = 'Semua';
const route = () => location.hash.slice(1) || 'beranda';
const heading = (name, sub) => '<h1>'+name+'</h1><p class="lead">'+sub+'</p>';
const caseRoute = () => stage < 0 ? '#minta' : '#status';
const caseTitle = () => stage < 0 ? 'Minta bantuan evakuasi' : 'Lihat status bantuan';
function saveButton() {
  return '<button type="button" class="save" data-save '+(saving || saved ? 'disabled' : '')+'>'+icon(saved?'check':'download')+'<span>'+(saved?'Tersimpan offline':saving?'Menyimpan…':'Simpan offline')+'</span></button>';
}
const feedback = () => '<p class="message" role="status" data-feedback></p>';
function mapLayer(items, mini) {
  return '<div class="map-layer">'+items.map(p=>{
    const attr = 'class="map-pin '+p.type+(!mini && p.id===selected?' selected':'')+'" style="left:'+p.x+'%;top:'+p.y+'%"';
    return mini?'<span '+attr+'>'+icon(p.type)+'</span>':'<button '+attr+' aria-label="'+p.name+'" aria-pressed="'+(p.id===selected)+'" data-point="'+p.id+'">'+icon(p.type)+(p.type==='health'?'':'<span class="pin-caption" aria-hidden="true">'+p.cat+'</span>')+'</button>';
  }).join('')+'</div><span class="map-stamp">Denah simulasi</span>';
}
function sosShortcut() {
  const label = stage < 0 ? 'SOS · Butuh bantuan darurat' : 'Lihat status bantuan';
  const detail = stage >= 0 ? steps[stage] : navigator.onLine ? 'Simulasi' : 'SOS belum terkirim';
  return `<a class="sos-shortcut ${stage < 0 ? 'sos-ready' : ''}" href="${caseRoute()}">
    ${icon('alert')}<span><strong>${label}</strong><small>${detail}</small></span>${icon('chevron')}
  </a>`;
}

function home() {
  const area = getSavedMonitoringArea() ?? monitoringAreas[0];
  const recent = myReports[0] || demoReports[0];
  return `<div class="resident-home home-dashboard">
    <div class="home-heading">
      <h1>Beranda</h1>
      <a class="home-area" href="#wilayah-pantauan">${icon('pin')} ${area.name} ${icon('chevron')}</a>
    </div>
    ${sosShortcut()}
    <section aria-label="Pantauan gunung api">${volcanoCard()}</section>
    <section class="home-essentials" aria-labelledby="home-essentials-title">
      <h2 id="home-essentials-title">Peta dan kesiapsiagaan</h2>
        <div class="home-map">
          <a href="#peta" class="home-map-link">
            <h3>Peta desa ${icon('chevron')}</h3>
            <div class="mapview mini" aria-hidden="true">${mapLayer(points,true)}</div>
          </a>
          ${saveButton()}
        </div>
      ${feedback()}
      ${row('alert','Peta siaga','Coba peringatan dan panduan gempa','#siaga')}
      ${row('family','Saya aman','Kabari kontak keluarga pilihanmu','#aman')}
    </section>
    <section class="home-briefs" aria-labelledby="home-briefs-title">
      <h2 id="home-briefs-title">Kabar dan laporan</h2>
      <a class="home-brief" href="#explore"><img src="./atlas/dusun.svg" alt=""><span><small>Explore</small><strong>Pantauan gunung dan cuaca</strong></span>${icon('chevron')}</a>
      <a class="home-brief" href="#komunitas"><span class="home-brief-thumb">${icon('people')}</span><span><small>Komunitas · ${myReports.length?'Simulasi lokal':'Laporan contoh'}</small><strong>${escapeHTML(recent.location)}</strong></span>${icon('chevron')}</a>
    </section>
  </div>`;
}
function chips(values, current, field) {
  return '<div class="chips">'+values.map(v=>'<button class="chip" data-'+field+'="'+v+'" aria-pressed="'+(v===current)+'">'+v+'</button>').join('')+'</div>';
}
function mapPage() {
  const visible = points.filter(point => filter === 'Semua' || point.cat === filter);
  const point = visible.find(point => point.id === selected) || visible[0];
  return `<div class="resident-map field-map">
    <div class="map-heading"><div><h1>Peta desa</h1><p>${icon('pin')} Lereng Merapi, Sleman</p></div>${saveButton()}</div>
    ${feedback()}
    <section class="map-canvas" aria-label="Denah simulasi desa">
      <div class="mapview big zoom-${mapZoom}">${mapLayer(visible,false)}</div>
      ${chips(['Semua',...points.map(item => item.cat)], filter, 'filter')}
      <span class="map-north" aria-label="Utara">U<span aria-hidden="true">↑</span></span>
      <div class="map-zoom" role="group" aria-label="Perbesaran denah">
        <button type="button" data-zoom="1" aria-label="Perbesar denah" ${mapZoom===2?'disabled':''}>+</button>
        <button type="button" data-zoom="-1" aria-label="Perkecil denah" ${mapZoom===0?'disabled':''}>−</button>
      </div>
      <div class="map-selection" role="status">
        <span class="map-selection-icon ${point.type}">${icon(point.type)}</span>
        <div><p>${point.cat}</p><h2>${point.name}</h2><p class="map-description">${point.desc}</p></div>
      </div>
    </section>
    <section class="map-locations" aria-labelledby="locations-title">
      ${sosShortcut()}
      <h2 id="locations-title">Lokasi di denah</h2>
      <div class="map-location-list">
        ${points.map(item => `<button type="button" class="location-choice ${item.type}" data-point="${item.id}" aria-pressed="${item.id === point.id}">
          ${icon(item.type)}<span><strong>${item.cat}</strong><small>${item.cat === item.name ? 'Layanan desa' : item.name}</small></span>
        </button>`).join('')}
      </div>
      ${row('distance','Peta siaga','Episentrum, lapisan bahaya dan rute latihan','#siaga')}
      <p class="map-disclaimer">Denah dan lokasi contoh untuk simulasi.</p>
    </section>
  </div>`;
}
const topics = [
  ['Gimana cara simpan peta?', 'Buka tab Peta, lalu tekan Simpan offline. Setelah muncul Tersimpan offline, buka kembali Peta desa di browser yang sama meski koneksi terputus.', '#peta','Buka peta desa'],
  ['Siapa yang lihat permintaan bantuan?', 'Dalam desain Wero, detail permintaan ditujukan ke posko dan tim yang ditugaskan. Di preview ini, permintaan hanya tersimpan di sesi browser kamu.', '#status','Lihat bantuan saya'],
  ['Dari mana laporan gunung?', 'Buka kartu pantauan wilayahmu untuk membaca publikasi sumber. Periksa tanggal terbit dan label arsip sebelum menggunakannya.', '#laporan','Lihat laporan wilayah'],
  ['Apa panduan untuk lingkungan saya?', 'Buka Peta siaga, pilih lingkungan, lalu lihat panduan untuk gedung, pesisir, lereng atau kawasan gunung api.', '#siaga', 'Buka peta siaga'],
  ['Bagaimana mengabari keluarga?', 'Tekan Saya aman, tambahkan patokan jika perlu, lalu pilih kontak di menu berbagi.', '#aman', 'Kabari keluarga']
];
function chat() {
  const t = topics[chatTopic];
  return back+heading('Tanya Tera','Coba percakapan contoh dengan asisten Wero.')+'<div class="box"><div class="tile">'+icon('spark')+'</div><h2 class="space">Mau tanya apa?</h2><p class="small">Pilih pertanyaan untuk melihat contoh jawaban.</p></div>'+
    topics.map(([q],i)=>'<button class="option" data-topic="'+i+'" aria-pressed="'+(i===chatTopic)+'">'+q+'</button>').join('')+
    (t?'<section class="box answer" role="status"><p class="eyebrow">Jawaban contoh</p><p>'+t[1]+'</p><a class="textlink" href="'+t[2]+'">'+t[3]+icon('chevron')+'</a></section>':'');
}
const demoReports = [
  {category:'Akses jalan', location:'Dekat lapangan dusun', note:'Contoh laporan warga tentang jalan licin setelah hujan.'},
  {category:'Titik kumpul', location:'Lapangan dusun', note:'Contoh laporan kondisi pintu masuk lapangan.'}
];
let myReports = [];
try { myReports = JSON.parse(sessionStorage.getItem('wero-demo-reports')) || []; } catch {}
const escapeHTML = value => String(value).replace(/[&<>"']/g, char => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[char]));
function community() {
  const items = communityTab === 'Saya' ? myReports : [...myReports,...demoReports];
  return `<div class="resident-community reports-page">
    <div class="community-heading"><h1>Komunitas</h1><p>${icon('pin')} Lereng Merapi, Sleman</p></div>
    <section class="report-board">
      <div class="report-board-copy"><h2>Laporan warga</h2><p>Bagikan kondisi jalan, posko, atau titik kumpul.</p><a class="posko-action" href="#buat-laporan">Buat laporan <span>${icon('arrow')}</span></a></div>
      <img class="community-guide" src="./atlas/tera-pandu.svg" alt="">
    </section>
    <section class="village-news" aria-labelledby="reports-title">
      <h2 id="reports-title">Kondisi di desa</h2>
      <div class="community-filters" role="group" aria-label="Saring laporan">${chips(['Semua','Saya'],communityTab,'community')}</div>
      ${items.length ? items.map(item=>`<article class="village-post"><p class="village-post-author">Laporan warga · ${myReports.includes(item)?'Simulasi lokal':'Contoh'}</p><h3>${escapeHTML(item.location)}</h3><p class="report-category">${escapeHTML(item.category)}</p><p class="village-post-body">${escapeHTML(item.note)}</p></article>`).join(''):'<p class="village-post-body">Belum ada laporan di sesi ini.</p>'}
    </section>
  </div>`;
}
function reportComposer() {
  return `<div class="profile-settings"><a class="back" href="#komunitas">${icon('back')}Komunitas</a>
    <h1>Buat laporan warga</h1><p class="profile-muted">Gunakan lokasi dan keterangan contoh. Laporan ini tampil di sesi simulasi.</p>
    <form id="community-report">
      <label for="report-category">Kategori</label><select id="report-category" required><option>Akses jalan</option><option>Posko</option><option>Titik kumpul</option></select>
      <label for="report-location">Lokasi atau patokan</label><input id="report-location" required maxlength="60" placeholder="Contoh: dekat balai desa">
      <label for="report-note">Kondisi yang terlihat</label><textarea id="report-note" rows="4" required maxlength="180"></textarea>
      <p data-form-result role="status"></p><button class="btn">Simpan laporan simulasi</button>
    </form></div>`;
}
function explore() {
  const area = currentArea();
  return `<div class="resident-community explore-page">
    <div class="community-heading explore-heading">
      <h1>Explore</h1>
      <a class="home-area" href="./splash-review/?kembali=explore#wilayah" aria-label="Wilayah pantauan: ${escapeHTML(area.name)}. Ubah wilayah">
        ${icon('pin')} ${escapeHTML(area.name)} ${icon('chevron')}
      </a>
    </div>
    <div data-regional-alert></div>
    <section class="explore-stream" aria-labelledby="explore-title">
      <h2 id="explore-title">Pantauan gunung api</h2>
      ${volcanoCard(true)}
    </section>
  </div>`;
}
function row(symbol,title,desc,href) {
  return '<a class="rowlink" href="'+href+'"><span class="tile">'+icon(symbol)+'</span><span><strong>'+title+'</strong><span class="small">'+desc+'</span></span><span class="end">'+icon('chevron')+'</span></a>';
}
const notificationOptions = [
  {id:'merapi', title:'Kabar Merapi', detail:'Pembaruan laporan gunung.'},
  {id:'bantuan', title:'Status bantuan', detail:'Perubahan pada permintaanmu.'},
  {id:'posko', title:'Pengumuman posko', detail:'Kabar dari posko desa.'}
];
const notificationKey = 'wero-preview-notif';
let notificationPrefs = {};
try { notificationPrefs = JSON.parse(localStorage.getItem(notificationKey)) || {}; } catch {}
const profileBack = '<a class="back" href="#profil">'+icon('back')+'Profil</a>';

function profile() {
  const area = getSavedMonitoringArea() ?? monitoringAreas[0];
  const entries = [
    ['map','Peta offline',saved?'Tersimpan di perangkat ini':'Belum diunduh','#peta'],
    ['family','Kabar keluarga','Bagikan waktu dan patokan pilihanmu','#aman'],
    ['help','Status bantuan',stage < 0?'Belum ada permintaan':steps[stage],'#status'],
    ['bell','Pengaturan notifikasi','Pilih kabar yang ingin diterima','#pengaturan-notif']
  ];
  return `<div class="resident-profile">
    <div class="profile-heading"><h1>Profil</h1></div>
    <a href="#wilayah-pantauan" class="profile-region">
      <div class="profile-terrain" aria-hidden="true"></div>
      <div class="profile-region-copy"><p>Wilayah pantauan</p><h2>${area.name}</h2><span>${area.location}</span></div>
      <img class="profile-tera" src="./atlas/tera.svg" alt="" width="120" height="120">
      <span class="profile-jump">${icon('arrow')}</span>
    </a>
    <section class="profile-shortcuts" aria-labelledby="profile-links">
      <h2 id="profile-links">Akses pribadi</h2>
      ${entries.map(([glyph,title,detail,href]) => `<a class="profile-link" href="${href}"><span class="profile-icon">${icon(glyph)}</span><span><strong>${title}</strong><small>${detail}</small></span>${icon('chevron')}</a>`).join('')}
    </section>
    <p class="drill-credit">Ikon oleh <a href="https://solar-icons.dev/" target="_blank" rel="noopener">Solar · 480 Design</a>, <a href="https://creativecommons.org/licenses/by/4.0/" target="_blank" rel="noopener">CC BY 4.0</a>.</p>
  </div>`;
}
function monitoredRegion() {
  const area = getSavedMonitoringArea() ?? monitoringAreas[0];
  return `<div class="profile-settings">${profileBack}
    <h1>Wilayah pantauan</h1>
    <section class="profile-setting-card"><p class="profile-muted">Wilayah aktif · Simulasi</p><h2>${area.name}</h2><p>${area.location}</p><a class="textlink" href="./splash-review/?kembali=profil#wilayah">Ganti wilayah ${icon('chevron')}</a></section>
    <a class="profile-link" href="#laporan">${icon('mountain')}<span><strong>Buka laporan ${area.name.replace('Lereng ','')}</strong><small>Lihat publikasi sumber</small></span>${icon('chevron')}</a>
    <a class="profile-link" href="#peta">${icon('map')}<span><strong>Buka peta desa</strong><small>Lihat posko dan titik kumpul</small></span>${icon('chevron')}</a>
  </div>`;
}
function notificationSettings() {
  return `<div class="profile-settings">${profileBack}
    <h1>Pengaturan notifikasi</h1>
    <p class="profile-muted">Pilih jenis kabar yang ingin kamu terima.</p>
    <div class="profile-setting-card">
      ${notificationOptions.map(({id,title,detail}) => `<label class="notification-choice">
        <span><strong>${title}</strong><small>${detail}</small></span>
        <input type="checkbox" data-notification="${id}" ${notificationPrefs[id] === true?'checked':''}><span class="notification-switch" aria-hidden="true"></span>
      </label>`).join('')}
    </div>
    <p class="profile-muted">Simulasi. Pilihan tersimpan di browser ini.</p>
    <p class="profile-feedback" role="status"></p>
  </div>`;
}
function report() {
  return back+heading('Laporan gunung api',currentArea().location)+volcanoCard(true);
}
let sosReturnTab = 'beranda';
let sosSendInterrupted = false;

function sosConnectionMessage() {
  if (!navigator.onLine) return 'SOS belum terkirim. Sambungkan internet untuk mencoba lagi.';
  if (sosSendInterrupted) return 'SOS belum terkirim. Tekan Kirim SOS untuk mencoba lagi.';
  return '';
}

function requestForm() {
  const backLabel = sosReturnTab === 'peta' ? 'Peta' : 'Beranda';
  return `<a class="back" href="#${sosReturnTab}">${icon('back')}${backLabel}</a>
    ${heading('Konfirmasi SOS','Periksa kebutuhan dan patokan penjemputan.')}
    <form id="request">
      <label for="place">Patokan penjemputan</label>
      <input id="place" required maxlength="120" value="${defaultSosPlace}">
      <label for="need">Jenis bantuan (opsional)</label>
      <select id="need"><option value="">Lewati</option>${needs.map((need, index) => `<option value="${index}">${need}</option>`).join('')}</select>
      <p class="small space">Gunakan patokan contoh. SOS simulasi hanya tersimpan di sesi browser ini.</p>
      <p id="sos-connection" role="status">${sosConnectionMessage()}</p>
      <button type="submit" class="btn">Kirim SOS</button>
      <a class="btn light" href="#${sosReturnTab}">Batal</a>
    </form>`;
}
function statusPage() {
  if(stage<0) return back+heading('Bantuan saya','Belum ada permintaan dalam sesi ini.')+'<a class="btn" href="#minta">Coba minta bantuan</a>';

  return back+heading('Bantuan saya',need)+'<section class="box"><p class="eyebrow">Status simulasi</p><h2>'+steps[stage]+'</h2></section>'+steps.map((s,i)=>'<div class="statusline '+(i<=stage?'done':'')+'"><i></i>'+s+'</div>').join('')+'<a class="btn light" href="#posko">Buka simulasi posko dan relawan</a>'+(stage===3?'<button class="btn light" data-next>Ulangi simulasi</button>':'');
}
const offlineDemo = new URLSearchParams(location.search).get('peta');
let offlineNotice = '';
let checkingConnection = false;
function disconnected() {
  const hasMap = saved && offlineDemo !== 'kosong';
  return '<article class="connection"><div class="connection-sky"><img class="connection-logo" src="./wordmark.webp" alt="Wero"><img class="quiet-ridge" src="./atlas/hening.svg" alt=""></div><section><h1>Koneksi lagi<br>terputus.</h1><p>Sambungkan internet untuk memperbarui kabar Merapi.</p><div class="map-note">'+icon('map')+'<div><strong>'+(hasMap?'Peta desa tersedia':'Belum ada peta tersimpan')+'</strong><small>'+(hasMap?'Lereng Merapi · Sleman':'Simpan peta saat kembali online.')+'</small></div></div><div class="connection-actions"><button data-reconnect '+(checkingConnection?'disabled':'')+'>'+ (checkingConnection?'Memeriksa…':'Coba lagi')+'</button>'+(hasMap?'<a href="#peta">Buka peta tersimpan</a>':'')+'</div><p role="status" class="retry-note">'+offlineNotice+'</p></section></article>';
}
async function reconnect() {
  if(checkingConnection) return;
  checkingConnection = true;
  offlineNotice = '';
  render();
  try {
    const response = await fetch('./wordmark.webp', {method:'HEAD',cache:'no-store',signal:AbortSignal.timeout(6000)});
    if(!response.ok) throw new Error();
    if(route()==='koneksi' || !navigator.onLine) location.hash='beranda';
  } catch {
    offlineNotice = 'Masih terputus. Periksa jaringan, lalu coba lagi.';
  } finally {
    checkingConnection = false;
    render();
  }
}
let previousScreen;
function missingPage() {
  return '<article class="lost"><img class="lost-logo" src="./wordmark.webp" alt="Wero"><div class="lost-scene"><img src="./atlas/simpang.svg" alt=""><b aria-label="Error 404">404</b></div><div class="lost-copy"><h1>Sepertinya kita<br>salah belok.</h1><p>Halaman yang kamu cari belum ketemu.</p><div class="lost-actions"><a href="#beranda">Ke beranda <span aria-hidden="true">→</span></a><button data-lost-back>Kembali</button></div></div></article>';
}
const accountRoutes = ['masuk','daftar','reset-sandi'];
let authPending = false;
function account() {
  const page = route(), register = page==='daftar', reset = page==='reset-sandi';
  return `<div class="account-page">
    <a class="back" href="${page==='masuk'?'./splash-review/#wilayah':'#masuk'}">${icon('back')}${page==='masuk'?'Pilih wilayah':'Masuk'}</a>
    <div class="account-cover">
      <div><h1>${register?'Buat akun Wero':reset?'Atur ulang kata sandi':'Masuk ke Wero'}</h1>
      <p>${register?'Mulai dari wilayah yang kamu pantau.':reset?'Coba alur pemulihan akun.':'Kabar Merapi dan bantuan warga dalam satu tempat.'}</p></div>
      <img src="./atlas/${reset?'tera-tunggu':'tera-sapa'}.svg" alt="">
    </div>
    <form id="account-form" data-mode="${page}">
      ${register?'<label for="account-name">Nama</label><input id="account-name" required maxlength="60" autocomplete="off" placeholder="Nama contoh">':''}
      <label for="account-email">Email</label><input type="email" id="account-email" required autocomplete="off" placeholder="warga@example.com">
      ${reset?'':`<label for="account-password">Kata sandi</label>
        <div class="password-field">
          <input type="password" id="account-password" required minlength="8" autocomplete="${register?'new-password':'current-password'}" placeholder="Minimal 8 karakter">
          <button type="button" data-password-toggle aria-controls="account-password" aria-label="Tampilkan sandi">Lihat</button>
        </div>`}
      ${page==='masuk'?'<a class="auth-link" href="#reset-sandi">Lupa kata sandi?</a>':''}
      <p class="auth-info">Simulasi akun. Gunakan data contoh.</p>
      <div role="status" class="auth-result"></div>
      <button class="btn" type="submit">${register?'Daftar':reset?'Coba atur ulang':'Masuk'}</button>
    </form>
    ${reset?'':`<button type="button" class="btn auth-google" data-google><span aria-hidden="true">G</span> Lanjut dengan Google</button>
    <div class="account-footer"><a href="${register?'#masuk':'#daftar'}">${register?'Sudah punya akun? Masuk':'Belum punya akun? Daftar'}</a><a href="#beranda" data-guest>Lanjut sebagai tamu</a></div>`}
  </div>`;
}
async function submitAccount(form, google = false) {
  if(authPending) return;
  const mode = form.dataset.mode;
  const result = form.querySelector('.auth-result');
  const controls = [...main.querySelectorAll('#account-form button,[data-google]')];
  authPending = true;
  controls.forEach(button => {button.disabled = true;});
  result.innerHTML = '<img src="./atlas/tera-tunggu.svg" alt="">'+(google?'Menyiapkan simulasi Google…':'Memproses…');
  await new Promise(resolve => setTimeout(resolve,520));
  authPending = false;
  if(!form.isConnected) return;
  controls.forEach(button => {button.disabled = false;});
  const forceError = new URLSearchParams(location.search).get('uji') === 'gagal-masuk';
  if(!navigator.onLine || (forceError && !sessionStorage.getItem('wero-auth-retry'))) {
    if(forceError) sessionStorage.setItem('wero-auth-retry','1');
    result.textContent = mode==='reset-sandi' ? 'Pemulihan belum berhasil. Coba lagi saat terhubung.' : 'Masuk belum berhasil. Coba lagi saat terhubung.';
  } else if(mode==='reset-sandi') {
    result.textContent = 'Simulasi selesai. Kembali ke layar masuk untuk melanjutkan.';
  } else {
    startResidentSession(google ? 'warga.google@example.com' : form.querySelector('#account-email').value,
      form.querySelector('#account-name')?.value, google);
    form.reset();
    location.hash='beranda';
  }
}
const teraLauncher = document.querySelector('#tera-launcher');
const teraDialog = document.querySelector('#tera-dialog');
const teraLog = document.querySelector('#tera-log');
const teraInput = document.querySelector('#tera-question');

function closeTera() {
  if(teraDialog.open) teraDialog.close();
}
function answerTera(question, topic) {
  const user = document.createElement('p');
  user.className = 'tera-user';
  user.textContent = question;
  const reply = document.createElement('div');
  reply.className = 'tera-reply';
  const text = document.createElement('p');
  text.textContent = topic?.[1] || 'Aku bisa bantu cari peta offline, laporan gunung, atau alur bantuan di Wero. Coba pilih salah satu topik di atas.';
  reply.append(text);
  if(topic){
    const shortcut = document.createElement('a');
    shortcut.href = topic[2];
    shortcut.textContent = topic[3]+' →';
    shortcut.addEventListener('click', closeTera);
    reply.append(shortcut);
  }
  teraLog.append(user,reply);
  while(teraLog.children.length>12){teraLog.firstElementChild.remove();teraLog.firstElementChild.remove();}
  reply.scrollIntoView({block:'nearest'});
}
teraLauncher.addEventListener('click',()=>{
  teraDialog.dataset.screen = route();
  teraDialog.showModal();
});
document.querySelector('#tera-close').addEventListener('click',closeTera);
teraDialog.addEventListener('click',event=>{
  if(event.target!==teraDialog) return;
  const rect=teraDialog.getBoundingClientRect();
  if(event.clientX<rect.left||event.clientX>rect.right||event.clientY<rect.top||event.clientY>rect.bottom) closeTera();
});
document.querySelectorAll('[data-tera-topic]').forEach(button=>button.addEventListener('click',()=>{
  const topic=topics[Number(button.dataset.teraTopic)];
  answerTera(topic[0],topic);
}));
document.querySelector('#tera-form').addEventListener('submit',event=>{
  event.preventDefault();
  const question=teraInput.value.trim();
  if(!question) return;
  const q=question.toLocaleLowerCase('id');
  const topic = /keluarga|saya aman/.test(q) ? topics[4]
    : /gempa|tsunami|lereng|longsor|gedung/.test(q) ? topics[3]
    : /peta|offline|unduh|posko|titik kumpul/.test(q) ? topics[0]
    : /bantu|evakuasi|relawan|sos/.test(q) ? topics[1]
    : /merapi|marapi|semeru|magma|siaga|laporan gunung/.test(q) ? topics[2] : null;
  answerTera(question,topic);
  teraInput.value='';
});
function render() {
  const page = route();
  main.dataset.screen = page;
  const screens = {siaga:drillMap, aman:familyCheckIn, posko:responseDesk,koneksi:disconnected,beranda:home,peta:mapPage,chat,komunitas:community,'buat-laporan':reportComposer,explore,masuk:account,daftar:account,'reset-sandi':account,profil:profile,'wilayah-pantauan':monitoredRegion,'pengaturan-notif':notificationSettings,laporan:report,minta:stage<0?requestForm:statusPage,status:statusPage,
    notifikasi:()=>back+heading('Notifikasi','Riwayat contoh di perangkat ini.')+'<div class="box">'+(quakeDistanceKm(farFromQuake)<=20?row('alert','Gempa dekat wilayah latihan','Simulasi · Buka peta kejadian','#siaga'):'')+row('bell','Pantauan '+currentArea().name,'Lihat sumber dan tanggal terbit',location.search==='?demo=404'?'#arsip-hilang':'#laporan')+'</div>'};
  document.querySelector('.phone').classList.toggle('is-account',accountRoutes.includes(page));
  const activeTab = {siaga:'peta',peta:'peta',explore:'explore',komunitas:'komunitas','buat-laporan':'komunitas',profil:'profil','wilayah-pantauan':'profil','pengaturan-notif':'profil'};
  const current = activeTab[page] || 'beranda';
  document.querySelectorAll('nav a').forEach(a=>{
    if(a.hash==='#'+current) a.setAttribute('aria-current','page'); else a.removeAttribute('aria-current');
  });
  const showOffline = page==='koneksi' || (!navigator.onLine && page==='beranda');
  teraLauncher.hidden = showOffline || !Object.hasOwn(screens,page) || accountRoutes.includes(page) ||
    ['chat','buat-laporan','wilayah-pantauan'].includes(page);
  if (teraDialog.open && (teraLauncher.hidden || teraDialog.dataset.screen !== page)) closeTera();

  document.querySelector('.phone').classList.toggle('is-disconnected',showOffline);
  if (showOffline) {
    main.innerHTML = disconnected();
    if (page === 'beranda') {
      main.querySelector('.connection section').insertAdjacentHTML('beforeend', sosShortcut());
    }
    return;
  }
  const missing = !Object.hasOwn(screens, page);
  document.querySelector('.phone').classList.toggle('is-lost', missing);
  if (missing) { main.innerHTML = missingPage(); return; }
  if (page === 'minta' && previousScreen !== 'minta') {
    sosReturnTab = previousScreen === 'peta' ? 'peta' : 'beranda';
  }
  previousScreen = page;
  main.innerHTML = (!navigator.onLine?'<p class="offline-note">Perangkat offline · Tampilan tersimpan</p>':'')+(screens[page]||home)();
  const detailArt = {minta:'tera-pandu',status:stage < 0?'tera-tunggu':'tera-pandu',notifikasi:'tera',chat:'tera-sapa','pengaturan-notif':'tera','buat-laporan':'tera-pandu','wilayah-pantauan':'tera-sapa'};
  if (detailArt[page]) {
    const title = main.querySelector('h1');
    const band = document.createElement('div');
    band.className = 'detail-band';
    title.before(band);
    band.append(title);
    const mascot = document.createElement('img');
    mascot.src = './atlas/'+detailArt[page]+'.svg';
    mascot.alt = '';
    band.append(mascot);
  }
  mountResidentFeatures(page);
  main.querySelectorAll('[data-volcano-area]').forEach(mountVolcanoCard);
  syncButtons();
}
function syncButtons() {
  document.querySelectorAll('[data-save]').forEach(b=>{const focused = b===document.activeElement;
    b.outerHTML=saveButton();
    if(focused){
      const next = document.querySelector('[data-save]');
      (next.disabled ? main : next).focus({preventScroll:true});
    }});
  document.querySelectorAll('[data-feedback]').forEach(p=>{p.textContent=saveMessage});
}
main.addEventListener('click', async event=>{
  if (event.target.closest('[data-guest]')) sessionStorage.removeItem('wero-account-email');
  const b=event.target.closest('button');
  if(!b) return;
  if (b.hasAttribute('data-password-toggle')) {
    const input = b.form.querySelector('#account-password');
    const reveal = input.type === 'password';
    input.type = reveal ? 'text' : 'password';
    b.textContent = reveal ? 'Sembunyi' : 'Lihat';
    b.setAttribute('aria-label', reveal ? 'Sembunyikan sandi' : 'Tampilkan sandi');
    return;
  }
  if(b.hasAttribute('data-google')) return submitAccount(main.querySelector('#account-form'),true);
  if(b.hasAttribute('data-reconnect')) return reconnect();
  if(b.hasAttribute('data-lost-back')) {
    if(previousScreen) location.replace('#'+previousScreen);
    else location.replace('#notifikasi');
    return;
  }
  if(b.hasAttribute('data-save')) return saveMap();
  if (b.hasAttribute('data-safe')) return shareCheckIn();
  if (b.hasAttribute('data-copy-safe')) {
    const input = main.querySelector('#safe-message');
    try { await navigator.clipboard.writeText(input.value); main.querySelector('#safe-status').textContent = 'Pesan disalin. Pilih kontak keluarga untuk mengirimnya.'; }
    catch { input.select(); main.querySelector('#safe-status').textContent = 'Pilih Salin pada pesan di bawah.'; }
    return;
  }
  if (b.dataset.context && Object.hasOwn(drillContexts,b.dataset.context)) {
    drillContext = b.dataset.context;
    sessionStorage.setItem('wero-drill-context',drillContext);
    alternateStop = false;
    render();
    main.querySelector('[data-context="'+drillContext+'"]').focus({preventScroll:true});
    return;
  }
  if (b.hasAttribute('data-dispatch') && stage >= 0 && stage < 3) {
    if (stage === 0 && sessionStorage.getItem('wero-drill-assigned') !== 'yes') sessionStorage.setItem('wero-drill-assigned','yes');
    else sessionStorage.setItem('wero-demo-stage', ++stage);
    render();
    return;
  }
  if(b.dataset.zoom) mapZoom = Math.min(2,Math.max(0,mapZoom+Number(b.dataset.zoom)));
  else if(b.dataset.filter){
    filter=b.dataset.filter;
    const visible = points.filter(point => filter === 'Semua' || point.cat === filter);
    if(!visible.some(point => point.id === selected)) selected=visible[0].id;
  } else if(b.dataset.point){
    selected=b.dataset.point;
    const point=points.find(point => point.id === selected);
    if(filter !== 'Semua' && filter !== point.cat) filter=point.cat;
  }
  else if(b.dataset.topic!==undefined) chatTopic=Number(b.dataset.topic);
  else if(b.dataset.community) communityTab=b.dataset.community;
  else if(b.hasAttribute('data-next')){stage=stage===3?-1:stage+1;sessionStorage.setItem('wero-demo-stage',stage)}
  else return;
  render();
  const focusKey=['data-zoom','data-filter','data-topic','data-community','data-point','data-next'].find(k=>b.hasAttribute(k));
  const active=focusKey && [...main.querySelectorAll('['+focusKey+']')].find(el=>el.classList.contains('map-pin')===b.classList.contains('map-pin') && el.getAttribute(focusKey)===b.getAttribute(focusKey));
  active?.focus({preventScroll:true});
});
main.addEventListener('change', event => {
  const input = event.target;
  if (input.dataset.drill) {
    if (input.dataset.drill === 'distance') farFromQuake = input.checked;
    if (input.dataset.drill === 'zone') showDrillZone = input.checked;
    if (input.dataset.drill === 'stop') alternateStop = input.checked;
    render();
    main.querySelector('.drill-options').open = true;
    main.querySelector('[data-drill="'+input.dataset.drill+'"]').focus({preventScroll:true});
    return;
  }
  const id = input.dataset.notification;
  if(!notificationOptions.some(option => option.id === id)) return;
  notificationPrefs[id] = input.checked;
  const feedback = main.querySelector('.profile-feedback');
  try {
    localStorage.setItem(notificationKey, JSON.stringify(notificationPrefs));
    feedback.textContent = 'Pilihan tersimpan.';
  } catch {
    feedback.textContent = 'Pilihan berlaku selama halaman ini terbuka.';
  }
});
main.addEventListener('submit',event=>{
  event.preventDefault();
  if(event.target.id==='account-form') return submitAccount(event.target);
  if(event.target.id==='community-report'){
    return saveResidentReport(event.target);
  }
  if (event.target.matches('[data-local-form]')) return;
  if (event.target.id !== 'request' || stage >= 0) return;
  if (!navigator.onLine) {
    sosSendInterrupted = true;
    main.querySelector('#sos-connection').textContent = sosConnectionMessage();
    return;
  }
  const place=event.target.querySelector('#place');
  if(!place.value.trim()){place.setCustomValidity('Isi patokan contoh.');place.reportValidity();place.setCustomValidity('');return}
  const choice=event.target.querySelector('#need').value;
  need = needs[choice] ?? unspecifiedNeed;
  sosPlace = place.value.trim();
  sosSendInterrupted = false;
  stage=0;
  sessionStorage.removeItem('wero-drill-assigned');
  sessionStorage.setItem('wero-demo-place', sosPlace);
  sessionStorage.setItem('wero-demo-need',choice);sessionStorage.setItem('wero-demo-stage',stage);
  location.hash='status';
});
window.addEventListener('hashchange',()=>{main.dataset.enter='';render();main.scrollTop=0;main.focus({preventScroll:true})});
function updateConnection() {
  const sosNotice = main.querySelector('#sos-connection');
  if (sosNotice) {
    sosNotice.textContent = sosConnectionMessage();
    return;
  }
  render();
}
window.addEventListener('online',updateConnection);
window.addEventListener('offline',updateConnection);
function askWorker(action) {
  return new Promise((resolve,reject)=>{
    const pipe=new MessageChannel();
    const timer=setTimeout(()=>{pipe.port1.close();reject(new Error('timeout'))},20000);
    pipe.port1.onmessage=e=>{clearTimeout(timer);pipe.port1.close();resolve(e.data)};
    worker.postMessage(action,[pipe.port2]);
  });
}
async function readyWorker() {
  if(!('serviceWorker' in navigator)) throw new Error('unsupported');
  await navigator.serviceWorker.register('./offline.js');
  worker=(await navigator.serviceWorker.ready).active;
}
async function saveMap() {
  saving=true;saveMessage='';syncButtons();
  try {
    if(!worker) await readyWorker();
    saved=await askWorker('save');
    if(!saved) throw new Error('unavailable');
    saveMessage='Peta siap dibuka tanpa internet di browser ini.';
  } catch {
    saveMessage='Peta belum tersimpan. Buka melalui localhost atau HTTPS dan coba lagi saat terhubung.';
  } finally {saving=false;syncButtons()}
}
render();
readyWorker().then(()=>askWorker('status')).then(result=>{saved=result;if(route()==='koneksi' && offlineDemo==='unduh' && !saved) { saveMap().then(render); } else if(route()==='profil' || route()==='koneksi' || !navigator.onLine) render(); else syncButtons()}).catch(()=>{});

function resetTeraGaze() {
  teraLauncher.style.removeProperty('--look-x');
  teraLauncher.style.removeProperty('--look-y');
}

document.addEventListener('pointermove', event => {
  if (teraLauncher.hidden || teraDialog.open || event.pointerType !== 'mouse') return;
  const head = teraLauncher.querySelector('.tera-head-window').getBoundingClientRect();
  const x = event.clientX - (head.left + head.width / 2);
  const y = event.clientY - (head.top + head.height / 2);
  const distance = Math.hypot(x, y);
  if (distance > 150) return resetTeraGaze();
  const scale = 3 / Math.max(20, distance);
  teraLauncher.style.setProperty('--look-x', x * scale + 'px');
  teraLauncher.style.setProperty('--look-y', y * scale + 'px');
});
document.documentElement.addEventListener('pointerleave', resetTeraGaze);
window.addEventListener('blur', resetTeraGaze);
window.addEventListener('hashchange', resetTeraGaze);
