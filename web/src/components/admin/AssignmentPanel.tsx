'use client';
import { useEffect, useState } from 'react';
import { adminFetch, errorMessage } from '@/lib/admin/client';

export function AssignmentPanel({ sosId, onAssigned }: { sosId: string; onAssigned: () => void }) {
  const [candidates,setCandidates]=useState<{id:string;name:string}[]>([]);
  const [selected,setSelected]=useState('');
  const [message,setMessage]=useState('');
  const [busy,setBusy]=useState(false);
  useEffect(()=>{let active=true;adminFetch<{id:string;name:string}[]>(`/api/sos/${sosId}/assignment`).then(data=>{if(active)setCandidates(data);}).catch(()=>{if(active)setMessage('Daftar relawan belum tersedia.');});return()=>{active=false;};},[sosId]);
  return <div className="space-y-3 rounded-lg border p-4">
    <h3 className="font-bold">Tawarkan tugas</h3><p className="text-sm">Pilih petugas atau relawan terdaftar di wilayah kasus. Penerimaan dan keberangkatan dikonfirmasi dari aplikasi relawan.</p>
    <select aria-label="Relawan tujuan" className="w-full rounded border p-3" value={selected} onChange={event=>setSelected(event.target.value)}><option value="">Pilih relawan</option>{candidates.map(item=><option value={item.id} key={item.id}>{item.name}</option>)}</select>
    <button className="rounded-lg border p-3 disabled:opacity-50" disabled={!selected||busy} onClick={async()=>{setBusy(true);try{await adminFetch(`/api/sos/${sosId}/assignment`,{method:'POST',body:JSON.stringify({responder_id:selected})});setMessage('Penawaran tercatat. Menunggu jawaban relawan.');onAssigned();}catch(error){setMessage(errorMessage(error));}finally{setBusy(false);}}}>{busy?'Mengirim…':'Tawarkan tugas'}</button>
    {message&&<p role="status">{message}</p>}
  </div>;
}
