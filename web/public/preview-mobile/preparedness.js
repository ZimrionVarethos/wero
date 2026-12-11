// Fictional event, positions and routes for the resident preview. No device GPS is used.
const drillContexts = {
  lereng: {
    label:'Lereng', hazard:'Kerentanan gerakan tanah',
    context:'Dalam contoh ini, hujan tinggi bertepatan dengan guncangan di zona rentan longsor.',
    guide:'Jauhi lereng yang berpotensi longsor. Ikuti petunjuk petugas setempat.',
    zonePath:'M0 0H129Q104 36 89 59T19 101L0 107Z', layer:'Zona rentan longsor', destination:'Lapangan dusun'
  },
  pesisir: {
    label:'Pesisir', hazard:'Potensi tsunami',
    context:'Dalam contoh ini, lokasi berada di pesisir rendah dan buletin gempa memuat potensi tsunami.',
    guide:'Setelah guncangan reda, jauhi pantai dan ikuti jalur evakuasi setempat menuju tempat tinggi.',
    zonePath:'M0 0H52Q39 38 48 70T36 135L14 170H0Z', layer:'Pesisir rendah', destination:'Titik kumpul bukit'
  },
  gunung: {
    label:'Gunung api', hazard:'Kawasan rawan bencana gunung api',
    context:'Dalam contoh ini, episentrum berdekatan dengan gunung berstatus Siaga. Rekomendasi sektor dan radius mengikuti laporan gunung.',
    guide:'Periksa rekomendasi wilayah dalam laporan PVMBG dan ikuti arahan petugas setempat.',
    zonePath:'M118 0Q147 16 164 38L206 75L147 54L112 61L79 33L65 0Z', layer:'KRB gunung api', destination:'Posko desa'
  },
  gedung: {
    label:'Dalam gedung', hazard:'Guncangan di bangunan',
    context:'Dalam contoh ini, warga berada di dalam bangunan saat terjadi gempa.',
    guide:'Lindungi kepala dan badan di bawah meja kokoh. Setelah guncangan reda, keluar dengan tertib melalui tangga.',
    zonePath:'M48 80L99 75L108 104L57 113Z', layer:'Area bangunan', destination:'Lapangan dusun'
  }
};
const guideSource = 'https://www.bmkg.go.id/gempabumi/mitigasi/antisipasi-gempabumi';
let drillContext = sessionStorage.getItem('wero-drill-context') || 'lereng';
if (!Object.hasOwn(drillContexts,drillContext)) drillContext = 'lereng';
let farFromQuake = false;
let showDrillZone = true;
let alternateStop = false;

function quakeDistanceKm(far) {
  const radians = degrees => degrees * Math.PI / 180;
  const [lat, lon] = far ? [-7.99,110.76] : [-7.59,110.42];
  const [epicLat, epicLon] = [-7.65,110.48];
  const a = Math.sin(radians(epicLat-lat)/2)**2 +
    Math.cos(radians(lat))*Math.cos(radians(epicLat))*Math.sin(radians(epicLon-lon)/2)**2;
  return 6371*2*Math.asin(Math.sqrt(a));
}

function drillMap() {
  const context = drillContexts[drillContext];
  const distance = quakeDistanceKm(farFromQuake);
  const stop = alternateStop ? 'Pos layanan cadangan' : context.destination;
  return back + heading('Peta siaga','Simulasi gempa · 9 Des 2026, 08.00 WIB') +
    '<div class="drill-contexts" role="group" aria-label="Lingkungan simulasi">'+
    Object.entries(drillContexts).map(([id,c])=>'<button class="chip" data-context="'+id+'" aria-pressed="'+(id===drillContext)+'">'+c.label+'</button>').join('')+'</div>'+
    '<div class="drill-map"><svg viewBox="0 0 320 170" role="img" aria-label="Skema posisi, episentrum, zona dan tujuan contoh">'+
    (showDrillZone?'<path d="'+context.zonePath+'" fill="#ed944e" fill-opacity=".42" stroke="#96562b" stroke-dasharray="3 3"/>':'')+
    '<path d="'+(alternateStop?'M70 120L115 126L175 96L263 109':'M70 120L115 126L151 91L211 66L236 43')+'" fill="none" stroke="#213d54" stroke-width="4" stroke-dasharray="7 4"/>'+
    '<circle cx="70" cy="120" r="8" fill="#254f70" stroke="white" stroke-width="3"/><circle cx="'+(farFromQuake?'12':'112')+'" cy="47" r="6" fill="#cf4d14" stroke="white" stroke-width="2"/>'+
    '<circle cx="'+(alternateStop?263:236)+'" cy="'+(alternateStop?109:43)+'" r="8" fill="#fff" stroke="#223d55" stroke-width="3"/></svg>'+
    '<div class="drill-legend"><span><i class="location-dot"></i>Posisi contoh</span><span><i class="quake-dot"></i>Episentrum</span><span><i class="stop-dot"></i>Tujuan</span></div></div>'+
    '<p class="small">Denah dan rute latihan. Jarak pada gambar tidak berskala.</p>'+
    '<div class="drill-facts"><div><small>Jarak ke episentrum</small><strong>'+distance.toLocaleString('id-ID',{maximumFractionDigits:1})+' km</strong></div><div><small>Radius latihan · 20 km</small><strong>'+(distance<=20?'Dalam jangkauan':'Di luar jangkauan')+'</strong></div></div>'+
    '<details class="drill-options"><summary>Atur peta latihan</summary><label><input type="checkbox" data-drill="distance" '+(farFromQuake?'checked':'')+'> Gunakan lokasi di luar radius</label><label><input type="checkbox" data-drill="zone" '+(showDrillZone?'checked':'')+'> Lapisan '+context.layer+'</label><label><input type="checkbox" data-drill="stop" '+(alternateStop?'checked':'')+'> Pilih pos layanan cadangan</label></details>'+
    '<section class="drill-card"><small>'+ (distance<=20?'Konteks peringatan simulasi':'Di luar radius notifikasi simulasi')+'</small><h2>'+context.hazard+'</h2><p>'+context.context+'</p><p><strong>Tujuan latihan</strong> · '+stop+'</p></section>'+
    '<section class="drill-card"><h2>Panduan warga</h2><p>'+context.guide+'</p><a class="textlink" href="'+(drillContext==='gunung'?source:guideSource)+'" target="_blank" rel="noopener">Baca panduan sumber ↗</a></section>'+
    '<a class="btn" href="#aman">'+icon('family')+' Kabari keluarga</a><a class="btn light" href="'+caseRoute()+'">'+caseTitle()+'</a>'+
    '<p class="drill-credit">Skenario dan zona contoh · Rujukan data geologi: MAGMA Indonesia, PVMBG. Wero bukan kanal peringatan resmi PVMBG.</p>';
}

function familyCheckIn() {
  const time = sessionStorage.getItem('wero-safe-at');
  const label = time ? new Date(time).toLocaleString('id-ID',{timeZone:'Asia/Jakarta'})+' WIB' : '';
  return back + heading('Kabari keluarga','Pilih sendiri kontak penerima saat membagikan kabar.') +
    '<div class="drill-card"><small>Simulasi keluarga</small><h2>Saya aman</h2><p id="safe-status" role="status">'+
    (time?'Dicatat di perangkat pada '+escapeHTML(label)+'.':'Belum ada kabar keselamatan di sesi ini.')+'</p>'+
    '<label for="safe-place">Patokan contoh (opsional)</label><input id="safe-place" maxlength="70" placeholder="Misalnya balai dusun" value="'+escapeHTML(sessionStorage.getItem('wero-safe-place')||'')+'">'+
    '<button class="btn" data-safe>'+icon('family')+' Saya aman · bagikan</button><p class="small">Status bantuan di posko tetap tercatat terpisah.</p>'+
    '<div data-share-fallback hidden><label for="safe-message">Pesan untuk keluarga</label><textarea id="safe-message" readonly rows="3"></textarea><button class="btn light" data-copy-safe>Salin pesan</button></div></div>';
}

async function shareCheckIn() {
  const place = document.querySelector('#safe-place').value.trim();
  const time = new Date();
  sessionStorage.setItem('wero-safe-at',time.toISOString());
  sessionStorage.setItem('wero-safe-place',place);
  const stamp = time.toLocaleString('id-ID',{timeZone:'Asia/Jakarta'})+' WIB';
  const message = 'Simulasi Wero · Saya aman'+(place?' di '+place:'')+'. '+stamp;
  const status = document.querySelector('#safe-status');
  status.textContent = 'Tercatat di perangkat · '+stamp;
  const fallback = document.querySelector('[data-share-fallback]');
  const messageField = document.querySelector('#safe-message');
  fallback.hidden = true;
  messageField.value = message;
  if (navigator.share) {
    try { await navigator.share({text:message}); return; }
    catch (error) { if (error.name==='AbortError') { status.textContent+=' · Berbagi dibatalkan.'; return; } }
  }
  fallback.hidden = false;
}

function responseDesk() {
  const assigned = sessionStorage.getItem('wero-drill-assigned') === 'yes';
  const next = !assigned && stage===0 ? 'Posko · Tugaskan Tim 2' : ['Relawan · Terima tugas','Relawan · Konfirmasi berangkat','Relawan · Selesaikan tugas'][stage];
  return back+heading('Meja posko','Simulasi peran posko dan relawan di perangkat ini.')+
    '<section class="drill-card"><small>Antrean simulasi</small><h2>'+(stage<0?'Belum ada permintaan':need)+'</h2><p>'+
    (stage<0?'Buat SOS contoh dari layar warga.':stage===0?(assigned?'Tugas ditawarkan ke Tim 2. Menunggu konfirmasi relawan.':'Menunggu penugasan dari posko.'):steps[stage])+'</p>'+
    (stage>=0 ? '<p>Patokan penjemputan: '+escapeHTML(sosPlace)+'</p>' : '')+
    (stage>=0 && next?'<button class="btn" data-dispatch>'+next+'</button>':'')+
    '<a class="textlink" href="'+caseRoute()+'">'+(stage<0?'Buat SOS contoh':'Lihat status warga')+' →</a></section>';
}
