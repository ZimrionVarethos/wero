import type { Metadata } from 'next';
import Image from 'next/image';
import Link from 'next/link';
import { ArrowDownToLine, ArrowRight, Database, HeartHandshake, Layers, MapPinned, Radio, ShieldCheck, Smartphone, Users } from 'lucide-react';
import PublicPageShell from '@/components/landing/PublicPageShell';

export const metadata: Metadata = {
  title: 'About Wero · we are hero',
  description: 'Kenali Wero, peran aplikasi warga dan dashboard petugas, serta mekanisme informasi bersumber, peta bantuan, dan koordinasi SOS.',
};

const mechanisms = [
  { Icon: Radio, title: 'Informasi tetap punya sumber', body: 'Laporan gunung api dari MAGMA Indonesia/PVMBG dan informasi gempa BMKG ditampilkan terpisah dari pesan petugas serta laporan warga. Sumber dan waktu membantu membaca konteksnya.' },
  { Icon: MapPinned, title: 'Peta memberi konteks lokasi', body: 'Warga dapat melihat posko dan titik kumpul beserta informasi yang tersedia. Peta membantu mengenali lingkungan; arahan evakuasi tetap mengikuti otoritas setempat.' },
  { Icon: HeartHandshake, title: 'SOS menunggu konfirmasi', body: 'Permintaan bantuan dianggap terkirim setelah server mengonfirmasi. Status penanganan membantu warga dan posko melihat apakah permintaan masih menunggu, diklaim penolong, atau sudah selesai.' },
  { Icon: Users, title: 'Koordinasi sesuai peran', body: 'Warga menggunakan aplikasi mobile. Petugas mengelola koordinasi melalui dashboard, sedangkan relawan menangani tugas sesuai penugasan. Laporan komunitas dapat ditinjau melalui moderasi.' },
  { Icon: ShieldCheck, title: 'Akses rincian dibatasi', body: 'Lokasi tepat dan rincian SOS dibatasi berdasarkan pemilik, peran, wilayah wewenang, dan penugasan. Berbagi kabar ke kerabat tetap melalui tindakan pengguna.' },
  { Icon: Database, title: 'Salinan membantu saat offline', body: 'Laporan, panduan, dan metadata posko yang telah tersimpan dapat dibaca kembali dengan waktu pembaruannya. Tile peta, pembaruan terbaru, dan pengiriman SOS tetap memerlukan koneksi.' },
];

const flow = [
  { Icon: Radio, title: 'Baca sumbernya', body: 'Cek informasi dan waktu laporan untuk memahami konteks wilayah.' },
  { Icon: Smartphone, title: 'Siapkan di aplikasi', body: 'Simpan informasi, pelajari mitigasi, dan kenali titik bantuan.' },
  { Icon: HeartHandshake, title: 'Minta bantuan', body: 'Saat perlu, kirim SOS dan tunggu konfirmasi dari server.' },
  { Icon: Users, title: 'Koordinasikan respons', body: 'Posko dan relawan menindaklanjuti sesuai kewenangan serta penugasan.' },
];

export default function AboutPage() {
  const apk = process.env.NEXT_PUBLIC_APK_URL ?? '/wero.apk';
  return (
    <PublicPageShell active="about">
      <section className="info-hero info-hero-scenic" aria-labelledby="about-heading">
        <Image src="/merapi-foothills-dense-v1.webp" alt="" fill priority sizes="(max-width: 1160px) 100vw, 1160px" className="info-hero-landscape" />
        <div className="info-hero-copy">
          <span className="info-eyebrow">About Wero · we are hero</span>
          <h1 id="about-heading">Bersiap bersama.<br />Bergerak saling menjaga.</h1>
          <p>Wero adalah platform kesiapsiagaan dan tanggap darurat bencana berbasis spasial dan komunitas untuk Indonesia. Informasi yang jelas, konteks lokasi, dan koordinasi bantuan bertemu dalam satu alur.</p>
          <div className="info-actions">
            <a href={apk} download className="info-button"><ArrowDownToLine size={18} aria-hidden /> Download Android</a>
            <a href="#mekanisme" className="info-button info-button-outline">Kenali cara kerjanya <ArrowRight size={17} aria-hidden /></a>
          </div>
        </div>
        <div className="info-hero-network" aria-label="Menghubungkan warga, posko, dan relawan">
          <span><Smartphone size={23} aria-hidden /> Warga</span>
          <span className="info-network-line" aria-hidden />
          <span><Layers size={23} aria-hidden /> Posko</span>
          <span className="info-network-line" aria-hidden />
          <span><HeartHandshake size={23} aria-hidden /> Relawan</span>
        </div>
      </section>

      <section id="aplikasi-warga" className="info-section" aria-labelledby="roles-heading">
        <div className="info-section-heading"><span className="info-eyebrow">Satu tujuan, peran yang saling melengkapi</span><h2 id="roles-heading">Aplikasi untuk warga. Dashboard untuk koordinasi.</h2><p>Website menjadi pintu mengenal Wero, mengunduh aplikasi, mengecek informasi, dan mengakses portal petugas.</p></div>
        <div className="info-grid info-grid-three">
          <article className="info-card"><span className="info-icon"><Smartphone aria-hidden /></span><h3>Warga &amp; kerabat</h3><p>Pantauan, materi belajar, tur 3D edukasi, peta bantuan, komunitas, dan SOS tersedia di aplikasi mobile. Kabar ke kerabat dibagikan oleh pengguna.</p></article>
          <article className="info-card"><span className="info-icon"><Layers aria-hidden /></span><h3>Petugas &amp; posko</h3><p>Dashboard web menyediakan antrean SOS, data titik bantuan, siaran petugas, moderasi, serta riwayat tindakan sesuai hak akses.</p></article>
          <article className="info-card"><span className="info-icon"><HeartHandshake aria-hidden /></span><h3>Relawan penugasan</h3><p>Relawan dapat melihat dan menindaklanjuti tugas melalui aplikasi. Akses ke rincian bantuan mengikuti penugasan, bukan terbuka untuk semua akun.</p></article>
        </div>
      </section>

      <section id="mekanisme" className="info-section" aria-labelledby="mechanisms-heading">
        <div className="info-section-heading"><span className="info-eyebrow">Mekanisme Wero</span><h2 id="mechanisms-heading">Dari informasi ke tindakan yang terkoordinasi.</h2></div>
        <div className="info-grid">{mechanisms.map(({ Icon, title, body }) => <article className="info-card" key={title}><span className="info-icon"><Icon aria-hidden /></span><h3>{title}</h3><p>{body}</p></article>)}</div>
      </section>

      <section className="info-panel info-section" aria-labelledby="flow-heading">
        <div className="info-section-heading"><span className="info-eyebrow">Alur singkat</span><h2 id="flow-heading">Kenali, siapkan, lalu saling bantu.</h2></div>
        <ol className="info-flow">{flow.map(({ Icon, title, body }, index) => <li key={title}><span className="info-icon"><Icon aria-hidden /></span><small>0{index + 1}</small><h3>{title}</h3><p>{body}</p></li>)}</ol>
      </section>

      <aside className="info-note"><ShieldCheck size={23} aria-hidden /><p>Wero bukan kanal peringatan resmi PVMBG atau BMKG. Materi dan simulasi merupakan edukasi; keputusan lapangan mengikuti informasi sumber serta arahan otoritas setempat.</p></aside>
      <div className="info-actions"><a className="info-button" href={apk} download><ArrowDownToLine size={18} aria-hidden /> Download aplikasi Wero</a><Link className="info-button info-button-outline" href="/admin/login">Masuk Portal Petugas <ArrowRight size={17} aria-hidden /></Link></div>
    </PublicPageShell>
  );
}
