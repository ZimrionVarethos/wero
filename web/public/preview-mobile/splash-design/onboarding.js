const splash = document.querySelector('#splash');
const region = document.querySelector('#wilayah');

function showScreen(moveFocus) {
  const choosingRegion = location.hash === '#wilayah';
  splash.hidden = choosingRegion;
  region.hidden = !choosingRegion;
  if (moveFocus) {
    window.scrollTo(0, 0);
    (choosingRegion ? region : splash).focus({preventScroll: true});
  }
}

document.querySelectorAll('.mascot').forEach(mascot => {
  const greeting = mascot.querySelector('.greet');
  mascot.addEventListener('click', () => {
    const waving = mascot.classList.toggle('is-wave');
    mascot.setAttribute('aria-pressed', String(waving));
    greeting.textContent = waving ? 'Hai, aku Tera!' : '';
  });
});

const form = document.querySelector('#monitoring-region');
const options = [...form.querySelectorAll('input[name="wilayah"]')];
const search = form.querySelector('#region-search');
const emptyState = form.querySelector('.region-empty');
const save = form.querySelector('button[type="submit"]');
const feedback = form.querySelector('.region-feedback');
const next = form.querySelector('.after-region');
const storageKey = 'wero-preview-monitoring-region';
const selectedOption = () => options.find(option => option.checked);
const areaName = option => option.closest('label').querySelector('strong').textContent;

const returnPage = new URLSearchParams(location.search).get('kembali');
if (next && ['profil', 'explore'].includes(returnPage)) {
  const explore = returnPage === 'explore';
  const label = explore ? 'Kembali ke Explore' : 'Kembali ke wilayah pantauan';
  next.href = explore ? '../#explore' : '../#wilayah-pantauan';
  next.textContent = label + ' →';
  const back = region.querySelector('.region-header .back');
  back.href = next.href;
  back.setAttribute('aria-label', label);
}

try {
  const saved = options.find(option => option.value === localStorage.getItem(storageKey));
  if (saved) {
    saved.checked = true;
    feedback.textContent = areaName(saved) + ' tersimpan di perangkat ini.';
    if (next) next.hidden = false;
  }
} catch {
  // Selection remains available when browser storage is unavailable.
}
save.disabled = !selectedOption();
search?.addEventListener('input', () => {
  const query = search.value.trim().toLocaleLowerCase('id');
  let visibleCount = 0;
  for (const option of options) {
    const card = option.closest('.region-card');
    const searchableText = `${card.querySelector('strong').textContent} ${card.querySelector('small').textContent}`.toLocaleLowerCase('id');
    const matches = !query || searchableText.includes(query);
    card.hidden = !matches;
    if (matches) visibleCount += 1;
  }
  emptyState.hidden = visibleCount !== 0;
  if (selectedOption() && selectedOption().closest('.region-card').hidden) {
    selectedOption().checked = false;
    save.disabled = true;
    feedback.textContent = '';
    if (next) next.hidden = true;
  }
});
form.addEventListener('change', () => {
  save.disabled = !selectedOption();
  feedback.textContent = '';
  if (next) next.hidden = true;
});
form.addEventListener('submit', event => {
  event.preventDefault();
  const option = selectedOption();
  if (!option) return;
  try {
    localStorage.setItem(storageKey, option.value);
    feedback.textContent = areaName(option) + ' tersimpan di perangkat ini.';
    if (next) next.hidden = false;
  } catch {
    feedback.textContent = 'Pilihan belum tersimpan. Periksa pengaturan penyimpanan browser.';
  }
});

showScreen(false);
window.addEventListener('hashchange', () => showScreen(true));
