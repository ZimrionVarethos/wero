import Image from "next/image";
import Link from "next/link";
import { Play, BellRing, BookOpenCheck, LifeBuoy, Map, ChevronDown, ArrowDown } from "lucide-react";
import PhoneMockup from "@/components/landing/PhoneMockup";
import VolcanoHero from "@/components/landing/VolcanoHero";
import IosDownloadModal from "@/components/landing/IosDownloadModal";
import "./landing.css";

const apk = process.env.NEXT_PUBLIC_APK_URL ?? "/wero.apk";
const features = [
  [BellRing, "Pantauan MAGMA", "Baca status dan rekomendasi gunung api dari MAGMA Indonesia/PVMBG, lengkap dengan sumber dan waktu laporan."],
  [Map, "Data posko tersimpan", "Simpan metadata titik kumpul dan posko untuk dibaca offline. Latar peta memerlukan koneksi internet."],
  [LifeBuoy, "Bantuan SOS", "Kirim permintaan bantuan saat terhubung. Detail kasus dibatasi untuk pemilik, petugas berwenang, dan relawan yang ditugaskan."],
  [BookOpenCheck, "Panduan bencana", "Baca panduan kesiapsiagaan tersimpan dan ikuti arahan petugas resmi setempat."],
] as const;
const steps = [
  ["Pilih gunung pantauan", "Temukan gunung dari katalog MAGMA dan baca status serta rekomendasinya."],
  ["Simpan laporan dan posko", "Siapkan salinan laporan dan metadata posko sebelum koneksi terputus."],
  ["Gunakan saat dibutuhkan", "Periksa sumber, tanggal, dan label salinan. Pengiriman SOS memerlukan koneksi."],
];
const questions = [
  ["Apa yang tersedia saat offline?", "Laporan, panduan, dan metadata posko yang sudah tersimpan. Tile peta, pembaruan laporan, dan pengiriman SOS memerlukan koneksi."],
  ["Apakah simulasi menunjukkan kondisi hari ini?", "Simulasi memakai gunung rekaan untuk edukasi. Buka Pantauan MAGMA untuk laporan resmi bertanggal; Wero bukan kanal peringatan resmi PVMBG. Data gempa tambahan bersumber dari BMKG."],
  ["Bagaimana lokasi SOS dibagikan?", "Daftar SOS publik hanya menampilkan perkiraan lokasi. Detail kasus dan lokasi tepat dibatasi kepada pemilik, petugas sesuai wilayah, dan relawan yang ditugaskan."],
];

export default function Home() {
  return (
    <div className="wero-page">
      <a className="sr-only focus:not-sr-only" href="#utama">Lewati ke konten</a>
      <header className="wero-nav">
        <a href="#utama"><Image src="/logo-wero.png" width={105} height={43} alt="Wero" /></a>
        <nav aria-label="Navigasi utama">
          <Link href="/pantauan">Pantauan MAGMA</Link>
          <a href="#fitur">Fitur</a>
          <a href="#simulasi">Simulasi</a>
          <a href="#demo">Demo</a>
          <a href="#tentang">Tentang</a>
          <Link className="portal" href="/admin/login">Portal petugas</Link>
        </nav>
      </header>
      <main id="utama">
        <section className="cover">
          <div>
            <b className="eyebrow">Wero · Kesiapsiagaan berbasis komunitas</b>
            <h1>Kenali <em>wilayahmu.</em><br />Bersiap bersama.</h1>
            <p>Dari laporan gunung api MAGMA Indonesia/PVMBG hingga titik posko, Wero membantu warga memahami informasi bersumber dan saling menjangkau saat bantuan dibutuhkan.</p>
            <div className="actions">
              <a className="cta" download href={apk}>Unduh Android</a>
              <a href="#demo"><i aria-hidden="true"><Play size={16} fill="currentColor" /></i>Coba demo</a>
            </div>
            <p className="source-note">Wero bukan kanal peringatan resmi PVMBG.</p>
          </div>
          <Image className="cover-art" priority src="/wero-erupsi.png" width={1254} height={1254} alt="Ilustrasi gunung api meletus dengan kolom abu menjulang" />
          <a className="explore" href="#simulasi"><ArrowDown size={18} aria-hidden="true" /> Jelajahi gunung api</a>
        </section>
        <section id="fitur" className="band">
          <b className="eyebrow">Fitur Wero</b>
          <h2>Satu aplikasi untuk bersiap</h2>
          <div className="feature-grid">
            {features.map(([Icon, title, body]) => (
              <article key={title}><Icon size={38} aria-hidden="true" /><h3>{title}</h3><p>{body}</p></article>
            ))}
          </div>
        </section>
        <section id="simulasi" className="band">
          <b className="eyebrow">Simulasi edukasi</b>
          <h2>Saat gunung api meletus</h2>
          <VolcanoHero />
        </section>
        <section id="demo" className="split">
          <div>
            <b className="eyebrow">Cara kerja</b>
            <h2>Siapkan Wero sebelum dibutuhkan.</h2>
            {steps.map(([title, description], i) => (
              <div className="step" key={title}><strong>{i + 1}</strong><div><h3>{title}</h3><p>{description}</p></div></div>
            ))}
          </div>
          <div className="device"><PhoneMockup /><Link href="/demo" className="mt-5 text-sm font-semibold underline underline-offset-4">Buka halaman demo mobile</Link></div>
        </section>
        <section id="tentang" className="split">
          <div><b className="eyebrow">Tentang Wero</b><h2>Warga dan posko, terhubung.</h2></div>
          <article className="story"><h3>We are Hero</h3><p>Wero menghubungkan persiapan warga dengan koordinasi bantuan. Aplikasi mobile menemani warga, sementara dashboard membantu petugas memantau SOS dan mengelola titik posko sesuai wewenang.</p></article>
        </section>
        <section className="band questions">
          <h2>Pertanyaan umum</h2>
          {questions.map(([question, answer]) => (
            <details key={question}><summary>{question}<ChevronDown size={18} aria-hidden="true" /></summary><p>{answer}</p></details>
          ))}
        </section>
        <section className="download-box"><h2>Mulai bersiap bersama Wero.</h2><div className="actions"><a className="cta" href={apk} download>Unduh Android</a><IosDownloadModal /></div></section>
      </main>
      <footer>
        <Image src="/logo-wero.png" width={95} height={38} alt="Wero" />
        <span>Aplikasi kesiapsiagaan berbasis komunitas</span>
        <Link href="/pantauan">Pantauan MAGMA</Link>
        <a href="#simulasi">Simulasi</a>
        <a href="#demo">Demo aplikasi</a>
        <Link href="/admin/login">Login petugas</Link>
      </footer>
    </div>
  );
}
