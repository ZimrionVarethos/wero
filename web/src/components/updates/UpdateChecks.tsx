'use client';

import { useState } from 'react';
import Link from 'next/link';
import { Activity, ArrowRight, MapPinned, Mountain, SearchCheck, Smartphone } from 'lucide-react';
import MagmaMonitor from '@/components/MagmaMonitor';
import QuakeUpdate from './QuakeUpdate';

const options = [
  { id: 'volcano', Icon: Mountain, title: 'Aktivitas gunung api', source: 'MAGMA Indonesia · PVMBG', body: 'Pilih gunung dari katalog nasional, lalu baca level aktivitas dan rekomendasi sumber.' },
  { id: 'quake', Icon: Activity, title: 'Gempa & informasi tsunami', source: 'BMKG · Informasi gempa terbaru', body: 'Lihat waktu, magnitudo, lokasi, dan keterangan potensi tsunami pada laporan gempa.' },
  { id: 'help', Icon: MapPinned, title: 'Peta & titik bantuan', source: 'Wero · Aplikasi warga', body: 'Kenali cara mengakses posko, titik kumpul, dan koordinasi bantuan melalui aplikasi.' },
] as const;
type Check = typeof options[number]['id'];

export default function UpdateChecks({ initialVolcano = false }: { initialVolcano?: boolean }) {
  const [selection, setSelection] = useState<Check | null>(initialVolcano ? 'volcano' : null);
  const [visited, setVisited] = useState<Check[]>(initialVolcano ? ['volcano'] : []);
  function select(value: Check) {
    setSelection(value);
    setVisited(previous => previous.includes(value) ? previous : [...previous, value]);
  }
  return (
    <section className="info-section" aria-labelledby="check-options-heading">
      <div className="info-section-heading"><span className="info-eyebrow">Mulai dari kebutuhanmu</span><h2 id="check-options-heading">Apa yang ingin kamu cek?</h2><p>Data dimuat setelah kamu memilih pemeriksaan. Informasi yang sudah dibuka tetap tersedia saat berpindah pilihan.</p></div>
      <div className="info-grid info-grid-three update-options">
        {options.map(({ id, Icon, title, source, body }) => <button type="button" className="info-card update-option" key={id} id={`check-${id}`} aria-pressed={selection === id} aria-controls={`result-${id}`} onClick={() => select(id)}><span className="info-icon"><Icon aria-hidden /></span><span className="info-eyebrow">{source}</span><strong>{title}</strong><span className="update-option-description">{body}</span><span className="update-option-action">{selection === id ? 'Sedang ditampilkan' : 'Buka pemeriksaan'}<ArrowRight size={16} aria-hidden /></span></button>)}
      </div>
      {!selection && <div className="info-panel update-empty"><SearchCheck size={38} aria-hidden /><h3>Pilih informasi untuk mulai mengecek.</h3><p>Gunakan salah satu pilihan di atas. Materi belajar dan tindakan seperti SOS tersedia di aplikasi mobile.</p></div>}
      <div id="result-volcano" hidden={selection !== 'volcano'} className="update-result" role="region" aria-labelledby="check-volcano">{visited.includes('volcano') && <MagmaMonitor headingLevel="h2" />}</div>
      <div id="result-quake" hidden={selection !== 'quake'} className="update-result" role="region" aria-labelledby="check-quake">{visited.includes('quake') && <QuakeUpdate />}</div>
      <div id="result-help" hidden={selection !== 'help'} className="info-panel update-result" role="region" aria-labelledby="check-help"><span className="info-icon"><MapPinned aria-hidden /></span><h2>Peta bantuan ada di aplikasi Wero.</h2><p>Gunakan aplikasi untuk melihat posko serta titik kumpul, membaca informasi yang tersedia, dan mengirim SOS bila diperlukan. Akses rincian lokasi privat mengikuti izin akun dan penugasan.</p><div className="info-actions"><Link href="/demo?route=/evacuation" className="info-button"><Smartphone size={18} aria-hidden /> Buka pratinjau aplikasi</Link><Link href="/#demo" className="info-button info-button-outline">Download aplikasi <ArrowRight size={17} aria-hidden /></Link></div></div>
    </section>
  );
}
