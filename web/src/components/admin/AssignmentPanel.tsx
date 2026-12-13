'use client';
import { useEffect, useState } from 'react';
import { adminFetch, errorMessage } from '@/lib/admin/client';
import { Alert, Button, SelectField } from './ui';

export function AssignmentPanel({ sosId, onAssigned }: { sosId: string; onAssigned: () => void }) {
  const [candidates,setCandidates]=useState<{id:string;name:string}[]>([]);
  const [selected,setSelected]=useState('');
  const [message,setMessage]=useState('');
  const [busy,setBusy]=useState(false);
  useEffect(()=>{let active=true;adminFetch<{id:string;name:string}[]>(`/api/sos/${sosId}/assignment`).then(data=>{if(active)setCandidates(data);}).catch(()=>{if(active)setMessage('Daftar relawan belum tersedia.');});return()=>{active=false;};},[sosId]);
  return <div className="space-y-3 rounded-2xl border border-line bg-surface p-4">
    <h3 className="font-bold text-ink">Tawarkan tugas</h3><p className="text-sm text-muted">Pilih petugas atau relawan terdaftar di wilayah kasus. Penerimaan dan keberangkatan dikonfirmasi dari aplikasi relawan.</p>
    <SelectField label="Relawan tujuan" value={selected} onChange={event=>setSelected(event.target.value)}><option value="">Pilih relawan</option>{candidates.map(item=><option value={item.id} key={item.id}>{item.name}</option>)}</SelectField>
    <Button loading={busy} disabled={!selected||busy} onClick={async()=>{setBusy(true);try{await adminFetch(`/api/sos/${sosId}/assignment`,{method:'POST',body:JSON.stringify({responder_id:selected})});setMessage('Penawaran tercatat. Menunggu jawaban relawan.');onAssigned();}catch(error){setMessage(errorMessage(error));}finally{setBusy(false);}}}>Tawarkan tugas</Button>
    {message&&<Alert tone="info">{message}</Alert>}
  </div>;
}
