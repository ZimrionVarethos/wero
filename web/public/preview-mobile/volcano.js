// Regional archive cards. The API route will be added after the committee's documented API contract is available.
function currentArea() {
  return getSavedMonitoringArea() || monitoringAreas[0];
}

function volcanoCard(explore = false) {
  const area = currentArea();
  const mountain = area.name.replace('Lereng ', '');
  const art = '<img class="bulletin-landscape" src="./atlas/merapi.svg" alt="">';
  const copy = '<small data-volcano-source>Arsip MAGMA Indonesia, PVMBG</small>'+
    '<strong class="volcano-name">Gunung '+escapeHTML(mountain)+'</strong>'+
    '<span data-volcano-title>Memuat laporan…</span><time data-volcano-date></time>'+
    '<b class="volcano-open" hidden>Baca laporan asli ↗</b>';
  return '<a class="'+(explore?'explore-feature':'home-bulletin')+' volcano-card" data-volcano-area="'+area.id+'">'+
    '<div class="atlas-cover">'+art+'</div><div class="explore-copy volcano-copy">'+copy+
    '</div><small class="volcano-credit">Wero bukan kanal peringatan resmi PVMBG.</small></a>';
}

function validArchive(report, area) {
  if (!report || report.mountain !== area.name.replace('Lereng ','') ||
      report.mode !== 'archive' || report.source !== 'MAGMA Indonesia, PVMBG' ||
      !report.title || !/^\d{4}-\d\d-\d\d$/.test(report.publishedAt)) return false;
  try {
    const url = new URL(report.url);
    return url.protocol === 'https:' && url.hostname.endsWith('.esdm.go.id') &&
      !url.username && !url.password && !url.port;
  } catch { return false; }
}

async function mountVolcanoCard(card) {
  const area = monitoringAreas.find(item => item.id === card.dataset.volcanoArea);
  try {
    const response = await fetch('./volcano-archives.json');
    if (!response.ok) throw Error();
    const archives = await response.json();
    const report = archives[area.id];
    if (!validArchive(report,area)) throw Error();
    if (!card.isConnected) return;
    card.querySelector('[data-volcano-source]').textContent = 'Arsip · '+report.source;
    card.querySelector('[data-volcano-title]').textContent = report.title;
    const date = card.querySelector('time');
    date.dateTime = report.publishedAt;
    date.textContent = 'Terbit '+new Date(report.publishedAt+'T12:00:00+07:00').toLocaleDateString('id-ID',{
      day:'numeric',month:'long',year:'numeric',timeZone:'Asia/Jakarta'
    });
    card.querySelector('.volcano-open').hidden = false;
    card.href = report.url;
    card.target = '_blank';
    card.rel = 'noopener noreferrer';
  } catch {
    if (card.isConnected) card.querySelector('[data-volcano-title]').textContent = 'Arsip wilayah belum tersedia.';
  }
}

window.addEventListener('storage',event=>{
  if ((event.key===monitoringAreaKey || event.key===null) &&
      ['beranda','explore','laporan','wilayah-pantauan'].includes(route())) render();
});
