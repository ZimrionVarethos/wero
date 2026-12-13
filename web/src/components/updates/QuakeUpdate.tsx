'use client';

import { useEffect, useRef, useState } from 'react';
import { Activity, AlertTriangle, ExternalLink, RefreshCw } from 'lucide-react';
import { publicQuake, type PublicQuake } from '@/lib/public-quake';

function wib(value: string) {
  return new Intl.DateTimeFormat('id-ID', { dateStyle: 'medium', timeStyle: 'short', timeZone: 'Asia/Jakarta' }).format(new Date(value)) + ' WIB';
}

export default function QuakeUpdate() {
  const [quake, setQuake] = useState<PublicQuake | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [checkedAt, setCheckedAt] = useState<string | null>(null);
  const [revision, setRevision] = useState(0);
  const lastRequest = useRef(0);
  useEffect(() => {
    const controller = new AbortController();
    lastRequest.current = Date.now();
    fetch('/api/bmkg?type=latest', { signal: AbortSignal.any([controller.signal, AbortSignal.timeout(10000)]) })
      .then(async response => {
        if (!response.ok) throw Error('Earthquake source unavailable');
        return publicQuake(await response.json());
      })
      .then(value => {
        if (controller.signal.aborted) return;
        setQuake(value);
        setCheckedAt(new Date().toISOString());
      })
      .catch(() => {
        if (!controller.signal.aborted) setError('Informasi gempa belum berhasil diperbarui. Periksa koneksi atau buka sumber BMKG.');
      })
      .finally(() => { if (!controller.signal.aborted) setLoading(false); });
    return () => controller.abort();
  }, [revision]);

  function refresh() {
    if (loading || Date.now() - lastRequest.current < 3000) return;
    setLoading(true);
    setError('');
    setRevision(value => value + 1);
  }

  return (
    <section className="info-panel quake-update" aria-labelledby="quake-heading">
      <div className="quake-heading-row"><div><span className="info-eyebrow">Sumber resmi · BMKG</span><h2 id="quake-heading"><Activity size={25} aria-hidden /> Gempa terbaru dari sumber</h2></div><button type="button" className="info-button info-button-outline" onClick={refresh} disabled={loading}><RefreshCw size={17} className={loading ? 'animate-spin' : ''} aria-hidden /> Muat ulang</button></div>
      {loading && <p role="status">Memuat informasi gempa BMKG…</p>}
      {error && <p role="alert" className="info-note"><AlertTriangle size={20} aria-hidden /> {error}</p>}
      {!loading && !error && !quake && <p>Belum ada data gempa yang dapat ditampilkan. Kondisi ini bukan penanda bahwa tidak ada risiko di wilayahmu.</p>}
      {quake && <>
        {(quake.stale || error) && <p className="quake-stale">Salinan tersimpan · pembaruan dari sumber belum terkonfirmasi.</p>}
        <div className="quake-overview"><div className="quake-magnitude"><span>Magnitudo</span><strong>{quake.magnitude}</strong></div><div><h3>{quake.region}</h3><p>Waktu gempa: {quake.occurredAt ? <time dateTime={quake.occurredAt}>{wib(quake.occurredAt)}</time> : quake.sourceTime || 'Waktu sumber belum tersedia'}</p></div></div>
        <dl className="quake-details"><div><dt>Kedalaman</dt><dd>{quake.depth || 'Belum tersedia'}</dd></div><div><dt>Koordinat sumber</dt><dd>{quake.coordinates || 'Belum tersedia'}</dd></div><div><dt>Dirasakan menurut sumber</dt><dd>{quake.felt || 'Tidak dicantumkan pada laporan ini'}</dd></div></dl>
        <div className="quake-potential"><h3>Keterangan potensi tsunami pada laporan ini</h3><p>{quake.potential || 'Belum dicantumkan oleh sumber.'}</p><small>Keterangan ini melekat pada kejadian gempa di atas, bukan penilaian risiko untuk seluruh wilayah.</small></div>
      </>}
      <div className="quake-source"><p>BMKG · Informasi gempa. {checkedAt && <>Diperiksa di Wero: <time dateTime={checkedAt}>{wib(checkedAt)}</time>.</>} Waktu pemeriksaan berbeda dari waktu gempa.</p><a href="https://www.bmkg.go.id/gempabumi" target="_blank" rel="noopener noreferrer" className="info-button info-button-outline">Buka sumber BMKG <ExternalLink size={16} aria-hidden /></a></div>
    </section>
  );
}
