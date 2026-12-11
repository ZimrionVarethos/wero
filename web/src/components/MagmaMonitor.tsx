'use client';
import { useEffect, useState } from 'react';
import Link from 'next/link';
import type { MagmaEnvelope, Volcano, VolcanoReport } from '@/lib/magma/types';
import { MAGMA_SOURCE, MAGMA_DISCLAIMER } from '@/lib/magma/types';

export default function MagmaMonitor({showBroadcast=false}:{showBroadcast?:boolean}) {
  const [catalog, setCatalog] = useState<MagmaEnvelope<Volcano[]> | null>(null);
  const [reports, setReports] = useState<MagmaEnvelope<VolcanoReport[]> | null>(null);
  const [code, setCode] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);
  const [revision, setRevision] = useState(0);
  useEffect(() => {
    const controller = new AbortController();
    fetch('/api/magma/volcanoes', { signal: controller.signal }).then(async response => { const json = await response.json(); if (!response.ok) throw Error(json.error); return json; }).then(setCatalog).catch(err => { if (err.name !== 'AbortError') setError('Pantauan belum tersedia. Periksa konfigurasi server dan migrasi.'); });
    return () => controller.abort();
  }, [revision]);
  useEffect(() => {
    if (!code) return;
    const controller = new AbortController();
    fetch(`/api/magma/reports/${code}`, { signal: controller.signal }).then(async response => { const json = await response.json(); if (!response.ok) throw Error(json.error); return json; }).then(setReports).catch(err => { if (err.name !== 'AbortError') setError('Laporan belum tersedia.'); }).finally(() => { if (!controller.signal.aborted) setLoading(false); });
    return () => controller.abort();
  }, [code, revision]);
  return <div className="space-y-5">
    <h1 className="text-2xl font-bold">Pantauan MAGMA</h1>
    <p>{MAGMA_SOURCE}. {MAGMA_DISCLAIMER}</p>
    <button className="rounded-lg border p-3" onClick={() => setRevision(value => value + 1)}>Muat ulang salinan server</button>
    {error && <p role="alert">{error}</p>}
    {!catalog && !error && <p>Memuat pantauan…</p>}
    {catalog && <>
      <p>{catalog.stale ? 'Data tersimpan; pembaruan belum terkonfirmasi.' : 'Sinkronisasi tersedia.'} Terakhir: {new Date(catalog.fetchedAt).toLocaleString('id-ID', { timeZone: 'Asia/Jakarta' })} WIB.</p>
      <label className="block">Gunung pantauan <select className="ml-3 rounded border p-3" value={code} onChange={event => {setCode(event.target.value);setLoading(!!event.target.value);setReports(null);setError('');}}><option value="">Pilih gunung</option>{catalog.data.map(item => <option key={item.code} value={item.code}>{item.name} · {item.activityLabel}</option>)}</select></label>
      <p>Status berlaku sejak: {catalog.data.find(item=>item.code===code)?.statusSince || 'pilih gunung / waktu sumber belum tersedia'}</p>
      <p>Status resmi hanya dibaca dari MAGMA. Pesan petugas disimpan sebagai informasi terpisah.</p>
    </>}
    {loading && <p>Memuat laporan…</p>}
    {reports && <>
      <p>{reports.stale ? 'Salinan laporan tersimpan; pembaruan belum terkonfirmasi.' : 'Salinan laporan MAGMA.'} Sinkronisasi: {new Date(reports.fetchedAt).toLocaleString('id-ID', { timeZone: 'Asia/Jakarta' })} WIB.</p>
      {reports.data.length === 0 && <p>Belum ada laporan untuk gunung ini.</p>}
      {reports.data.map(report => <article className="space-y-3 rounded-xl border bg-white p-5" key={report.id}>
        <h2 className="text-xl font-bold">{report.title}</h2><p>Tanggal laporan: {report.publishedAt} · {report.activityLabel}</p>
        <p>{MAGMA_SOURCE}. {MAGMA_DISCLAIMER}</p>
        <p className="whitespace-pre-wrap">{report.visual}</p><h3 className="font-bold">Rekomendasi sumber</h3><p className="whitespace-pre-wrap">{report.recommendation}</p>
        {report.sourceUrl && <a className="block underline" href={report.sourceUrl} target="_blank" rel="noopener noreferrer">Baca laporan asli</a>}
        {showBroadcast && <Link className="inline-block rounded-lg border p-3" href={`/admin/siaran?magma=${encodeURIComponent(report.id)}`}>Buat pesan pendamping petugas</Link>}
      </article>)}
    </>}
  </div>;
}
