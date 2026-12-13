import Image from "next/image";
import Link from "next/link";
import {
  ArrowRight,
  BellRing,
  BookOpenCheck,
  ChevronDown,
  Download,
  LifeBuoy,
  Map,
  ShieldCheck,
} from "lucide-react";
import IosDownloadModal from "@/components/landing/IosDownloadModal";
import PhoneMockup from "@/components/landing/PhoneMockup";
import PublicNav, { MulaiCapsuleLink } from "@/components/landing/PublicNav";
import VolcanoHero from "@/components/landing/VolcanoHero";
import "./landing.css";

const apk = process.env.NEXT_PUBLIC_APK_URL ?? "/wero.apk";

const pillars = [
  {
    Icon: BellRing,
    title: "Kabar Gunung · MAGMA",
    body: "Baca status aktivitas (Level I–IV) dan rekomendasi gunung api dari MAGMA Indonesia/PVMBG lengkap dengan sumber serta tanggal laporan.",
    href: "/pantauan",
    cta: "Buka Kabar Merapi",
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
    title: "Panduan & Operasi Posko",
    body: "Panduan kesiapsiagaan tersimpan di perangkat warga, sementara koordinator mengelola antrean SOS dan titik posko melalui dasbor petugas.",
    href: "/admin/login",
    cta: "Portal Petugas",
  },
] as const;

const steps = [
  [
    "Kenali kabar Merapi yang bersumber",
    "Pilih Gunung Merapi atau gunung pantauan lain dari katalog MAGMA untuk membaca level resmi dan rekomendasi PVMBG.",
  ],
  [
    "Simpan laporan dan metadata posko",
    "Siapkan salinan laporan terakhir, panduan darurat, serta daftar titik kumpul di perangkat sebelum jaringan terganggu.",
  ],
  [
    "Jangkau bantuan desa saat dibutuhkan",
    "Periksa label salinan dan waktu sinkronisasi. Saat terhubung, kirim SOS terverifikasi ke posko wilayah setempat.",
  ],
] as const;

const questions = [
  [
    "Apa yang tetap bisa dibaca saat koneksi terputus (offline)?",
    "Salinan laporan MAGMA terakhir, panduan kesiapsiagaan, dan metadata titik posko yang sudah disimpan di perangkat. Tile latar peta, pembaruan laporan terbaru, serta pengiriman SOS memerlukan koneksi internet.",
  ],
  [
    "Apakah simulasi 3D menggambarkan erupsi Merapi hari ini?",
    "Tidak. Tur gunung 3D memakai model gunung rekaan untuk edukasi bagian dan bahaya vulkanik. Untuk kondisi resmi bertanggal, buka halaman Kabar Merapi (Pantauan MAGMA). Wero bukan kanal peringatan resmi PVMBG.",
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
            className="hidden object-cover object-center sm:block"
          />
          <Image
            src="/merapi-fajar-mobile.jpg"
            alt="Ilustrasi pixel art Gunung Merapi saat fajar dengan rumah desa dan sawah terasering"
            fill
            priority
            sizes="100vw"
            className="block object-cover object-center sm:hidden"
          />
        </div>
        <div className="fajar-hero-scrim" aria-hidden="true" />

        <PublicNav active="beranda" variant="hero" />

        <div className="fajar-hero-body">
          <div className="fajar-hero-copy">
            <h1 id="hero-heading" className="fajar-hero-title">
              Kenali Merapi.
              <br />
              Siapkan langkah.
            </h1>
            <p className="fajar-hero-desc">
              Pantau kabar Merapi dan temukan bantuan di desamu.
            </p>
            <MulaiCapsuleLink href="#demo" label="Mulai" />
          </div>
        </div>
      </section>

      <main id="utama">
        {/* Seksi Pratinjau Langsung & Unduhan */}
        <section id="demo" className="fajar-section">
          <div className="fajar-shell grid items-center gap-10 lg:grid-cols-[1.05fr_0.95fr]">
            <div>
              <span className="inline-flex items-center gap-2 rounded-full border border-navy bg-peach px-3.5 py-1 text-xs font-bold tracking-wide text-navy uppercase">
                Aplikasi Warga · Pratinjau Interaktif
              </span>
              <h2 className="mt-4 text-3xl font-bold tracking-tight text-navy sm:text-4xl">
                Siapkan Wero sebelum dibutuhkan.
              </h2>
              <p className="mt-3 text-base leading-relaxed text-muted">
                Coba langsung tampilan pembuka, beranda warga, pantauan MAGMA,
                peta bantuan, hingga tur gunung 3D melalui aplikasi Flutter di
                samping — sama dengan build yang berjalan di perangkat Android.
              </p>

              <div className="mt-6 space-y-3">
                {steps.map(([title, description], index) => (
                  <div
                    key={title}
                    className="fajar-card flex items-start gap-4"
                  >
                    <span className="fajar-icon-disc text-sm font-bold text-orange">
                      {index + 1}
                    </span>
                    <div>
                      <h3 className="text-[17px] font-semibold text-navy">
                        {title}
                      </h3>
                      <p className="mt-1 text-sm leading-relaxed text-muted">
                        {description}
                      </p>
                    </div>
                  </div>
                ))}
              </div>

              <div className="mt-6 flex flex-wrap items-center gap-3">
                <a className="fajar-btn-primary" download href={apk}>
                  <Download className="size-4" aria-hidden="true" />
                  Unduh Android (.apk)
                </a>
                <IosDownloadModal className="!rounded-full !min-h-[48px] !px-5 !bg-navy hover:!bg-[#173554]" />
                <Link href="/pantauan" className="fajar-btn-secondary">
                  Kabar Merapi
                  <ArrowRight className="size-4" aria-hidden="true" />
                </Link>
              </div>
              <p className="mt-3 text-xs font-medium text-muted">
                Sumber status gunung api: MAGMA Indonesia, PVMBG. Wero bukan
                kanal peringatan resmi PVMBG.
              </p>
            </div>

            <div className="fajar-card-featured flex flex-col items-center">
              <PhoneMockup />
              <Link
                href="/demo"
                className="mt-4 text-sm font-semibold text-navy underline underline-offset-4 hover:text-orange"
              >
                Buka pratinjau di halaman khusus →
              </Link>
            </div>
          </div>
        </section>

        {/* Seksi Peta Bantuan & Pilar Kesiapsiagaan */}
        <section
          id="peta-bantuan"
          className="fajar-section border-y border-line bg-surface/60"
        >
          <div className="fajar-shell">
            <div className="flex flex-wrap items-end justify-between gap-4">
              <div className="max-w-2xl">
                <span className="inline-flex items-center gap-2 rounded-full border border-line bg-surface px-3.5 py-1 text-xs font-bold tracking-wide text-navy uppercase">
                  Kabar Resmi &amp; Peta Bantuan Desa
                </span>
                <h2 className="mt-3 text-3xl font-bold tracking-tight text-navy sm:text-4xl">
                  Informasi terpilah jelas, bantuan terkoordinasi.
                </h2>
                <p className="mt-2 text-base leading-relaxed text-muted">
                  Wero memisahkan laporan resmi PVMBG, indikator gempa BMKG,
                  kabar komunitas warga, dan simulasi edukasi agar warga maupun
                  posko mengambil langkah tanpa kebingungan sumber.
                </p>
              </div>
              <div className="flex flex-wrap gap-2.5">
                <Link
                  href="/demo?route=/evacuation"
                  className="fajar-btn-primary"
                >
                  <Map className="size-4" aria-hidden="true" />
                  Buka Peta Bantuan
                </Link>
                <Link href="/admin/login" className="fajar-btn-secondary">
                  <ShieldCheck className="size-4" aria-hidden="true" />
                  Portal Petugas
                </Link>
              </div>
            </div>

            <div className="mt-8 grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
              {pillars.map(({ Icon, title, body, href, cta }, idx) => (
                <article
                  key={title}
                  className={
                    idx === 1
                      ? "fajar-card-featured flex flex-col justify-between"
                      : "fajar-card flex flex-col justify-between"
                  }
                >
                  <div>
                    <span className="fajar-icon-disc">
                      <Icon className="size-5" aria-hidden="true" />
                    </span>
                    <h3 className="mt-4 text-lg font-bold text-navy">
                      {title}
                    </h3>
                    <p className="mt-2 text-sm leading-relaxed text-muted">
                      {body}
                    </p>
                  </div>
                  <Link
                    href={href}
                    className="mt-5 inline-flex items-center gap-1.5 text-sm font-bold text-navy hover:text-orange"
                  >
                    {cta}
                    <ArrowRight className="size-4" aria-hidden="true" />
                  </Link>
                </article>
              ))}
            </div>
          </div>
        </section>

        {/* Seksi Simulasi Edukasi Gunung Api 3D */}
        <section id="simulasi" className="fajar-section">
          <div className="fajar-shell">
            <div className="mb-6 max-w-2xl">
              <span className="inline-flex items-center gap-2 rounded-full border border-navy bg-peach px-3.5 py-1 text-xs font-bold tracking-wide text-navy uppercase">
                Simulasi Edukasi · Gunung Rekaan
              </span>
              <h2 className="mt-3 text-3xl font-bold tracking-tight text-navy sm:text-4xl">
                Kenali bahaya gunung api secara visual.
              </h2>
              <p className="mt-2 text-base leading-relaxed text-muted">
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
          <div className="fajar-shell grid gap-8 lg:grid-cols-[0.9fr_1.1fr]">
            <article className="fajar-card-featured flex flex-col justify-between">
              <div>
                <span className="inline-flex items-center rounded-full border border-line bg-canvas px-3 py-1 text-xs font-bold text-navy uppercase">
                  Tentang Wero
                </span>
                <h2 className="mt-3 text-2xl font-bold text-navy sm:text-3xl">
                  Warga dan posko desa, saling terhubung.
                </h2>
                <p className="mt-3 text-base leading-relaxed text-muted">
                  Aplikasi mobile menemani warga memantau kabar gunung api serta
                  menyimpan panduan kesiapsiagaan. Di sisi posko, dasbor web
                  membantu petugas wilayah dan relawan menanggapi SOS sesuai
                  cakupan wewenang.
                </p>
              </div>
              <div className="mt-6 flex flex-wrap gap-3">
                <Link href="/pantauan" className="fajar-btn-primary">
                  Pantau Kabar Merapi
                </Link>
                <Link href="/admin/login" className="fajar-btn-secondary">
                  Masuk Dasbor Petugas
                </Link>
              </div>
            </article>

            <div className="fajar-faq space-y-3">
              <h2 className="mb-4 text-2xl font-bold text-navy">
                Pertanyaan umum
              </h2>
              {questions.map(([question, answer]) => (
                <details key={question}>
                  <summary>
                    <span>{question}</span>
                    <ChevronDown
                      size={18}
                      className="shrink-0 text-navy"
                      aria-hidden="true"
                    />
                  </summary>
                  <p>{answer}</p>
                </details>
              ))}
            </div>
          </div>
        </section>
      </main>

      <footer className="border-t border-line bg-surface">
        <div className="fajar-shell flex flex-wrap items-center justify-between gap-4 py-8 text-sm text-muted">
          <div className="flex items-center gap-3">
            <Image src="/logo-wero.png" width={92} height={37} alt="Wero" />
            <span>Kesiapsiagaan gunung api &amp; koordinasi bantuan desa</span>
          </div>
          <nav
            aria-label="Tautan bawah"
            className="flex flex-wrap items-center gap-5 font-semibold text-navy"
          >
            <Link href="/" className="hover:text-orange">
              Beranda
            </Link>
            <Link href="/pantauan" className="hover:text-orange">
              Kabar Merapi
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
