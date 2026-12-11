import Image from "next/image";
import { Play, BellRing, BookOpenCheck, LifeBuoy, Map, ChevronDown, ArrowDown } from "lucide-react";
import PhoneMockup from "@/components/landing/PhoneMockup";
import VolcanoHero from "@/components/landing/VolcanoHero";
import IosDownloadModal from "@/components/landing/IosDownloadModal";
import "./landing.css";

const apk = process.env.NEXT_PUBLIC_APK_URL ?? "/wero.apk";
const features = [
  [BellRing, "Peringatan wilayah", "Pahami informasi gempa dan siaran petugas di wilayah pilihanmu."],
  [Map, "Peta offline", "Simpan titik kumpul dan shelter sebelum koneksi terputus."],
  [LifeBuoy, "SOS komunitas", "Kirim permintaan bantuan kepada petugas dan jaringan pendamping."],
  [BookOpenCheck, "Panduan bencana", "Temukan panduan kesiapsiagaan dari genggamanmu."],
] as const;
const steps = [["Pilih wilayah", "Atur lokasi agar informasi yang masuk relevan."], ["Simpan peta", "Unduh peta evakuasi ketika ada jaringan."], ["Gunakan saat dibutuhkan", "Buka titik kumpul atau kirim SOS saat terhubung."]];
export default function Home() {
 return <div className="wero-page"><a className="sr-only focus:not-sr-only" href="#utama">Lewati ke konten</a>
 <header className="wero-nav"><a href="#utama"><Image src="/logo-wero.png" width={105} height={43} alt="Wero"/></a><nav aria-label="Navigasi utama"><a href="#fitur">Fitur</a><a href="#simulasi">Simulasi</a><a href="#demo">Demo</a><a href="#tentang">Tentang</a><a className="portal" href="/admin/login">Portal petugas</a></nav></header>
 <main id="utama"><section className="cover"><div><b className="eyebrow">Wero · Kesiapsiagaan berbasis komunitas</b><h1>Kenali <em>wilayahmu.</em><br/>Bersiap bersama.</h1><p>Dari informasi gempa hingga titik kumpul terdekat, Wero membantu warga memahami situasi dan saling menjangkau saat bantuan dibutuhkan.</p><div className="actions"><a className="cta" download href={apk}>Unduh Android</a><a href="#demo"><i><Play size={16} fill="currentColor"/></i>Coba demo</a></div></div><Image className="cover-art" priority src="/wero-erupsi.png" width={1254} height={1254} alt="Ilustrasi gunung api meletus dengan kolom abu menjulang"/><a className="explore" href="#simulasi"><ArrowDown size={18}/> Jelajahi gunung api</a></section>
 <section id="fitur" className="band"><b className="eyebrow">Fitur Wero</b><h2>Satu aplikasi untuk bersiap</h2><div className="feature-grid">{features.map(([Icon,title,body])=><article key={title}><Icon size={38}/><h3>{title}</h3><p>{body}</p></article>)}</div></section>
 <section id="simulasi" className="band"><b className="eyebrow">Simulasi edukasi</b><h2>Saat gunung api meletus</h2><VolcanoHero/></section>
 <section id="demo" className="split"><div><b className="eyebrow">Cara kerja</b><h2>Siapkan Wero sebelum dibutuhkan.</h2>{steps.map(([t,d],i)=><div className="step" key={t}><strong>{i+1}</strong><div><h3>{t}</h3><p>{d}</p></div></div>)}</div><div className="device"><PhoneMockup demoUrl="/app/index.html"/></div></section>
 <section id="tentang" className="split"><div><b className="eyebrow">Tentang Wero</b><h2>Warga dan posko, terhubung.</h2></div><article className="story"><h3>We are Hero</h3><p>Wero menghubungkan persiapan warga dengan koordinasi bantuan. Aplikasi mobile menemani warga, sementara dashboard membantu petugas memantau SOS dan mengelola titik evakuasi.</p></article></section>
 <section className="band questions"><h2>Pertanyaan umum</h2>{[["Apa yang tersedia saat offline?","Peta yang sudah diunduh dan panduan dasar. Pengiriman SOS memerlukan koneksi."],["Apakah simulasi menunjukkan kondisi hari ini?","Simulasi menggunakan gunung rekaan. Periksa publikasi MAGMA Indonesia, PVMBG untuk informasi resmi."],["Bagaimana lokasi SOS dibagikan?","Pilihan publik dan privat menentukan penerima permintaan bantuan. Periksa pilihan berbagi sebelum mengirim."]].map(([q,a])=><details key={q}><summary>{q}<ChevronDown size={18}/></summary><p>{a}</p></details>)}</section>
 <section className="download-box"><h2>Mulai bersiap bersama Wero.</h2><div className="actions"><a className="cta" href={apk} download>Unduh Android</a><IosDownloadModal/></div></section></main>
 <footer><Image src="/logo-wero.png" width={95} height={38} alt="Wero"/><span>Aplikasi kesiapsiagaan berbasis komunitas</span><a href="#simulasi">Simulasi</a><a href="#demo">Demo aplikasi</a><a href="/admin/login">Login petugas</a></footer></div>
}


