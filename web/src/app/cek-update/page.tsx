import type { Metadata } from 'next';
import { Radio } from 'lucide-react';
import PublicPageShell from '@/components/landing/PublicPageShell';
import UpdateChecks from '@/components/updates/UpdateChecks';

export const metadata: Metadata = {
  title: 'Cek Update · Wero',
  description: 'Pilih pemeriksaan informasi gunung api MAGMA, gempa BMKG, atau akses peta bantuan melalui aplikasi Wero.',
};

export default async function UpdatesPage({ searchParams }: { searchParams: Promise<{ gunung?: string }> }) {
  const query = await searchParams;
  const initialVolcano = typeof query.gunung === 'string' && /^[A-Za-z0-9]{2,10}$/.test(query.gunung);
  return (
    <PublicPageShell active="update">
      <section className="info-hero info-update-hero" aria-labelledby="updates-heading">
        <div className="info-hero-copy"><span className="info-eyebrow">Cek Update · Informasi bersumber</span><h1 id="updates-heading">Cek informasinya.<br />Siapkan langkah berikutnya.</h1><p>Pilih informasi yang ingin diperiksa. Cocokkan sumber, wilayah, dan waktunya, lalu lanjutkan kesiapsiagaan melalui aplikasi Wero.</p></div>
        <span className="info-update-mark" aria-hidden><Radio size={76} strokeWidth={1.2} /></span>
      </section>
      <UpdateChecks initialVolcano={initialVolcano} />
      <aside className="info-note"><Radio size={23} aria-hidden /><p>Laporan MAGMA, informasi BMKG, dan data bantuan Wero memiliki sumber serta cakupan berbeda. Halaman ini tidak menghitung zona aman atau menggantikan peringatan dan arahan resmi.</p></aside>
    </PublicPageShell>
  );
}
