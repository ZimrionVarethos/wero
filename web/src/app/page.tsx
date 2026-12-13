import Image from "next/image";
import Link from "next/link";
import {
  BellRing,
  BookOpenCheck,
  ChevronDown,
  ChevronRight,
  Download,
  FolderDown,
  LifeBuoy,
  Map,
  ShieldCheck,
  Smartphone,
} from "lucide-react";
import IosDownloadModal from "@/components/landing/IosDownloadModal";
import PhoneMockup from "@/components/landing/PhoneMockup";
import PublicNav, {
  DownloadAndroidCapsuleLink,
} from "@/components/landing/PublicNav";
import DemoVideo from "@/components/landing/DemoVideo";
import VolcanoHero from "@/components/landing/VolcanoHero";
import ScenicBackground, { ScenicHeroEdge } from "@/components/landing/ScenicBackground";
import "./landing.css";

const apk = process.env.NEXT_PUBLIC_APK_URL ?? "/wero.apk";

const pillars = [
  {
    Icon: BellRing,
    title: "Informasi Bencana Bersumber",
    body: "Cek laporan gunung api MAGMA Indonesia/PVMBG dan informasi gempa BMKG, masing-masing dengan sumber serta waktu yang jelas.",
    href: "/cek-update",
    cta: "Cek Update",
  },
  {
    Icon: Map,
    title: "Peta Bantuan & Posko",
    body: "Temukan posko serta titik kumpul terverifikasi dan simpan metadatanya untuk dibaca saat offline. Tile latar peta tetap memerlukan koneksi internet.",
    href: "/demo?route=/evacuation",
    cta: "Coba Peta Bantuan",
  },
  {
    Icon: LifeBuoy,
    title: "Koordinasi SOS Terarah",
    body: "Permintaan SOS baru berstatus terkirim setelah server mengonfirmasi. Akses lokasi privat dibatasi hanya bagi pemilik, petugas wilayah, dan relawan penugasan.",
    href: "/demo",
    cta: "Lihat Alur Aplikasi",
  },
  {
    Icon: BookOpenCheck,
    title: "Satu Alur, Saling Terhubung",
    body: "Kenali bagaimana aplikasi warga, dashboard petugas, dan relawan bekerja bersama untuk kesiapsiagaan serta koordinasi bantuan.",
    href: "/about",
    cta: "Kenali Wero",
  },
] as const;

const steps = [
  {
    Icon: BellRing,
    label: "Pantau kabar",
    title: "Baca informasi bencana yang bersumber",
    description: "Periksa laporan gunung api dari katalog MAGMA serta informasi gempa BMKG. Cocokkan sumber, wilayah, dan waktu laporannya.",
  },
  {
    Icon: FolderDown,
    label: "Siapkan bekal",
    title: "Simpan laporan dan metadata posko",
    description: "Siapkan salinan laporan terakhir, panduan darurat, serta daftar titik kumpul di perangkat sebelum jaringan terganggu.",
  },
  {
    Icon: LifeBuoy,
    label: "Jangkau bantuan",
    title: "Jangkau bantuan desa saat dibutuhkan",
    description: "Periksa label salinan dan waktu sinkronisasi. Saat terhubung, kirim SOS terverifikasi ke posko wilayah setempat.",
  },
] as const;

const questions = [
  [
    "Apa yang tetap bisa dibaca saat koneksi terputus (offline)?",
    "Salinan laporan MAGMA terakhir, panduan kesiapsiagaan, dan metadata titik posko yang sudah disimpan di perangkat. Tile latar peta, pembaruan laporan terbaru, serta pengiriman SOS memerlukan koneksi internet.",
  ],
  [
    "Apakah Wero menerbitkan peringatan resmi?",
    "Wero menyajikan informasi dari sumber yang disebutkan, bukan menerbitkan peringatan resmi. Laporan MAGMA, informasi BMKG, pesan petugas, dan laporan komunitas dibedakan. Tur gunung rekaan di situs dan aplikasi Wero hanya untuk edukasi.",
  ],
  [
    "Bagaimana privasi lokasi warga pada laporan SOS dijaga?",
    "Daftar SOS sekitar hanya menampilkan perkiraan lokasi beradius terbatas. Rincian kasus dan koordinat tepat dilindungi aturan server serta RLS untuk pemilik laporan, petugas sesuai wilayah wewenang, dan relawan yang ditugaskan.",
  ],
] as const;

export default function Home() {
  return (
    <div className="wero-site">
      <a
        className="sr-only focus:not-sr-only focus:fixed focus:left-4 focus:top-4 focus:z-50 focus:rounded-full focus:bg-surface focus:px-4 focus:py-2.5 focus:text-sm focus:font-bold focus:text-navy"
        href="#utama"
      >
        Lewati ke konten utama
      </a>

      {/* Hero Pembuka "Merapi Saat Fajar" */}
      <section className="fajar-hero" aria-labelledby="hero-heading">
        <div className="fajar-hero-media">
          <Image
            src="/merapi-fajar-web.jpg"
            alt="Ilustrasi pixel art Gunung Merapi saat fajar dengan rumah desa dan sawah terasering"
            fill
            priority
            sizes="100vw"
            className="hidden object-cover object-center md:block"
          />
          <Image
            src="/merapi-fajar-mobile.jpg"
            alt="Ilustrasi pixel art Gunung Merapi saat fajar dengan rumah desa dan sawah terasering"
            fill
            priority
            sizes="100vw"
            className="block object-cover object-center md:hidden"
          />
        </div>
        <div className="fajar-hero-scrim" aria-hidden="true" />

        <PublicNav active="beranda" variant="hero" />

        <div className="fajar-hero-body">
          <div className="fajar-hero-copy">
            <h1 id="hero-heading" className="fajar-hero-title">
              we are hero
            </h1>
            <p className="fajar-hero-desc">
              Platform kesiapsiagaan dan tanggap darurat bencana berbasis spasial dan komunitas untuk Indonesia
            </p>
            <DownloadAndroidCapsuleLink href={apk} label="Download" />
          </div>
        </div>
        <ScenicHeroEdge />
      </section>

      <main id="utama" className="fajar-scenic-main">
        <ScenicBackground />
        {/* Seksi Peta Bantuan & Pilar Kesiapsiagaan */}
        <section id="peta-bantuan" className="fajar-section">
          <div className="fajar-shell">
            <div className="fajar-card-featured overflow-hidden !p-0">
              <div className="relative px-5 py-6 sm:px-8 sm:py-7 bg-surface text-ink border-b border-line">
                <div className="relative flex flex-col gap-5 lg:flex-row lg:items-end lg:justify-between">
                  <div className="max-w-2xl">
                    <span className="inline-flex items-center gap-2 rounded-full border border-navy bg-peach px-3.5 py-1 text-xs font-bold tracking-wide text-navy uppercase">
                      Kabar Resmi &amp; Peta Bantuan Desa
                    </span>
                    <h2 className="mt-3 text-2xl font-bold tracking-tight text-ink sm:text-3xl">
                      Informasi terpilah jelas, bantuan terkoordinasi.
                    </h2>
                    <p className="mt-2 text-sm sm:text-base leading-relaxed text-muted">
                      Wero memisahkan laporan resmi PVMBG, indikator gempa BMKG,
                      kabar komunitas warga, dan simulasi edukasi agar warga
                      maupun posko mengambil langkah tanpa kebingungan sumber.
                    </p>
                  </div>
                  <div className="flex flex-wrap gap-2.5 shrink-0">
                    <Link
                      href="/demo?route=/evacuation"
                      className="inline-flex min-h-[46px] items-center justify-center gap-2 rounded-full border border-outline bg-primary px-5 py-2.5 text-sm font-bold text-on-primary"
                    >
                      <Map className="size-4" aria-hidden="true" />
                      Buka Peta Bantuan
                    </Link>
                    <Link
                      href="/admin/login"
                      className="inline-flex min-h-[46px] items-center justify-center gap-2 rounded-full border border-outline bg-surface px-5 py-2.5 text-sm font-semibold text-ink hover:bg-canvas"
                    >
                      <ShieldCheck className="size-4" aria-hidden="true" />
                      Portal Petugas
                    </Link>
                  </div>
                </div>
              </div>

              <div className="grid gap-3.5 p-4 sm:grid-cols-2 sm:p-6 lg:grid-cols-4 bg-surface">
                {pillars.map(({ Icon, title, body, href, cta }, idx) => (
                  <Link
                    key={title}
                    href={href}
                    className={
                      idx === 1
                        ? "fajar-card-featured group flex flex-col justify-between"
                        : "fajar-card-interactive group flex flex-col justify-between"
                    }
                  >
                    <div>
                      <div className="flex items-center justify-between gap-2">
                        <span className="fajar-icon-disc">
                          <Icon className="size-5" aria-hidden="true" />
                        </span>
                        <span className="fajar-chevron-disc group-hover:bg-peach transition-colors">
                          <ChevronRight className="size-4" aria-hidden="true" />
                        </span>
                      </div>
                      <h3 className="mt-4 text-[18px] font-bold leading-snug text-navy">
                        {title}
                      </h3>
                      <p className="mt-2 text-sm leading-relaxed text-muted">
                        {body}
                      </p>
                    </div>
                    <span className="mt-4 inline-flex items-center gap-1 text-xs font-bold uppercase tracking-wide text-orange">
                      {cta}
                    </span>
                  </Link>
                ))}
              </div>
            </div>
          </div>
        </section>

        {/* Seksi Pratinjau Langsung & Unduhan */}
        <section id="demo" className="fajar-section pt-0" aria-labelledby="demo-heading">
          <div className="fajar-shell fajar-demo-layout">
            <div className="scenic-copy-surface fajar-demo-stage">
              <PhoneMockup className="fajar-demo-device" />
              <Link href="/demo" className="fajar-btn-secondary text-xs">
                Buka pratinjau layar penuh
                <ChevronRight className="size-3.5" aria-hidden="true" />
              </Link>
            </div>

            <div className="scenic-copy-surface fajar-demo-guide">
              <div className="fajar-demo-intro">
                <span className="inline-flex items-center gap-2 rounded-full border border-navy bg-peach px-3.5 py-1 text-xs font-bold tracking-wide text-navy uppercase">
                  <Smartphone className="size-3.5 text-orange" aria-hidden="true" />
                  Aplikasi Warga · Pratinjau Langsung
                </span>
                <h2 id="demo-heading" className="mt-3.5 text-2xl font-bold tracking-tight text-navy sm:text-4xl">
                  Siapkan Wero sebelum dibutuhkan.
                </h2>
                <p className="mt-3 text-sm sm:text-base leading-relaxed text-muted">
                  Coba langsung tampilan pembuka, beranda warga, pantauan MAGMA,
                  peta bantuan, hingga tur gunung 3D melalui pratinjau aplikasi.
                  Masuk dengan akun untuk mencoba aplikasi yang sama dengan versi Android.
                </p>
              </div>

              <div className="fajar-preparation-scroll" tabIndex={0} role="region" aria-label="Tiga langkah menyiapkan Wero">
                <ol className="fajar-preparation-steps">
                  {steps.map(({ Icon, label, title, description }, index) => (
                    <li
                      key={title}
                      className="fajar-card fajar-preparation-step"
                    >
                      <div className="fajar-preparation-heading">
                        <span className="fajar-icon-disc">
                          <Icon className="size-5" aria-hidden="true" />
                        </span>
                        <span className="text-xs font-bold uppercase tracking-wide text-orange">
                          0{index + 1} · {label}
                        </span>
                      </div>
                      <h3 className="fajar-preparation-title text-[17px] font-semibold leading-snug text-navy">
                        {title}
                      </h3>
                      <p className="text-sm leading-relaxed text-muted">
                        {description}
                      </p>
                      {index < steps.length - 1 && (
                        <ChevronRight className="fajar-preparation-connector" aria-hidden="true" />
                      )}
                    </li>
                  ))}
                </ol>
              </div>
              <p className="fajar-preparation-hint text-xs text-muted">Geser untuk melihat langkah berikutnya.</p>

              <div className="mt-6 flex flex-col justify-center gap-2.5 sm:flex-row sm:flex-wrap sm:items-center">
                <a className="fajar-btn-primary w-full sm:w-auto" download href={apk}>
                  <Download className="size-4" aria-hidden="true" />
                  Download Android (.apk)
                </a>
                <IosDownloadModal className="w-full sm:w-auto" />
                <Link
                  href="/cek-update"
                  className="fajar-btn-secondary w-full sm:w-auto"
                >
                  Cek Update
                </Link>
              </div>
              <p className="mt-3 text-center text-xs font-medium text-muted">
                Sumber status gunung api: MAGMA Indonesia, PVMBG. Wero bukan
                kanal peringatan resmi PVMBG.
              </p>
            </div>
          </div>
        </section>

        <section id="video-demo" className="fajar-section pt-0" aria-labelledby="video-demo-heading">
          <DemoVideo url={process.env.YT_URL} />
        </section>

        {/* Seksi Simulasi Edukasi Gunung Api 3D */}
        <section id="simulasi" aria-labelledby="simulasi-heading" className="fajar-section pt-0">
          <div className="fajar-shell">
            <div className="scenic-copy-surface mb-5 w-full text-center">
              <span className="inline-flex items-center gap-2 rounded-full border border-navy bg-peach px-3.5 py-1 text-xs font-bold tracking-wide text-navy uppercase">
                Simulasi Edukasi · Gunung Rekaan
              </span>
              <h2 id="simulasi-heading" className="mt-3 text-2xl font-bold tracking-tight text-navy sm:text-4xl">
                Kenali bahaya gunung api secara visual.
              </h2>
              <p className="mx-auto mt-2 max-w-3xl text-sm sm:text-base leading-relaxed text-muted">
                Gulir atau pilih bagian lereng, kawah, kolom abu, awan panas,
                hingga jalur lahar. Ilustrasi ini murni edukasi dan bukan peta
                kawasan rawan bencana nyata.
              </p>
            </div>
            <VolcanoHero />
          </div>
        </section>

        {/* Seksi Tentang & Pertanyaan Umum */}
        <section id="tentang" className="fajar-section pt-0">
          <div className="fajar-shell grid gap-6 lg:grid-cols-[0.92fr_1.08fr]">
            <article className="fajar-card-featured flex flex-col justify-between">
              <div>
                <span className="inline-flex items-center rounded-full border border-navy bg-peach px-3.5 py-1 text-xs font-bold text-navy uppercase">
                  Tentang Wero
                </span>
                <h2 className="mt-3.5 text-2xl font-bold text-navy sm:text-3xl">
                  Warga dan posko desa, saling terhubung.
                </h2>
                <p className="mt-3 text-sm sm:text-base leading-relaxed text-muted">
                  Aplikasi mobile menemani warga memantau kabar gunung api serta
                  menyimpan panduan kesiapsiagaan. Di sisi posko, dasbor web
                  membantu petugas wilayah dan relawan menanggapi SOS sesuai
                  cakupan wewenang.
                </p>
              </div>
              <div className="mt-6 flex flex-col gap-2.5 sm:flex-row sm:flex-wrap">
                <Link
                  href="/cek-update"
                  className="fajar-btn-primary w-full sm:w-auto"
                >
                  Cek Update
                </Link>
                <Link
                  href="/admin/login"
                  className="fajar-btn-secondary w-full sm:w-auto"
                >
                  Portal Petugas
                </Link>
              </div>
            </article>

            <div className="scenic-copy-surface fajar-faq space-y-3">
              <h2 className="mb-3 text-2xl font-bold text-navy">
                Pertanyaan umum
              </h2>
              {questions.map(([question, answer]) => (
                <details key={question}>
                  <summary>
                    <span>{question}</span>
                    <span className="fajar-chevron-disc">
                      <ChevronDown size={17} aria-hidden="true" />
                    </span>
                  </summary>
                  <p>{answer}</p>
                </details>
              ))}
            </div>
          </div>
        </section>
      </main>

      <footer className="border-t-[1.5px] border-navy bg-surface">
        <div className="fajar-shell flex flex-col gap-4 py-7 text-sm text-muted sm:flex-row sm:flex-wrap sm:items-center sm:justify-between">
          <div className="flex items-center gap-3">
            <span className="theme-brand-logo"><Image className="theme-logo-day" src="/logo-wero.png" width={88} height={36} alt="Wero" /><Image className="theme-logo-night" src="/logo-wero-white.png" width={100} height={31} alt="Wero" /></span>
            <span className="text-xs sm:text-sm">
              Kesiapsiagaan gunung api &amp; koordinasi bantuan desa
            </span>
          </div>
          <nav
            aria-label="Tautan bawah"
            className="flex flex-wrap items-center gap-x-5 gap-y-2 text-xs sm:text-sm font-semibold text-navy"
          >
            <Link href="/" className="hover:text-orange">
              Beranda
            </Link>
            <Link href="/cek-update" className="hover:text-orange">
              Cek Update
            </Link>
            <a href="#peta-bantuan" className="hover:text-orange">
              Peta Bantuan
            </a>
            <Link href="/demo" className="hover:text-orange">
              Demo Mobile
            </Link>
            <Link href="/admin/login" className="hover:text-orange">
              Portal Petugas
            </Link>
          </nav>
        </div>
      </footer>
    </div>
  );
}
