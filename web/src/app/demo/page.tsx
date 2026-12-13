import type { Metadata } from "next";
import Link from "next/link";
import PhoneMockup from "@/components/landing/PhoneMockup";
import PublicNav from "@/components/landing/PublicNav";

export const metadata: Metadata = {
  title: "Pratinjau Wero Mobile",
  description:
      "Coba aplikasi Wero Mobile, layar pembuka Merapi Saat Fajar, peta bantuan, dan tur gunung api 3D langsung di browser.",
};

export default async function MobileDemoPage({
  searchParams,
}: {
  searchParams?: Promise<{ route?: string }>;
}) {
  const resolved = searchParams ? await searchParams : undefined;
  const initialRoute = resolved?.route;

  return (
    <div className="min-h-screen bg-canvas text-navy flex flex-col">
      <PublicNav
        active={initialRoute === "/evacuation" ? "peta" : undefined}
        variant="light"
      />
      <main className="mx-auto w-full max-w-[1120px] flex-1 px-5 pb-16 pt-4 sm:px-10">
        <div className="grid items-start gap-8 md:grid-cols-[1fr_auto]">
          <div className="md:sticky md:top-8 rounded-[20px] border border-line bg-surface p-6 sm:p-8">
            <span className="inline-flex items-center rounded-full border border-navy bg-peach px-3.5 py-1 text-xs font-bold uppercase tracking-wider text-navy">
              Wero Mobile · Pratinjau Langsung
            </span>
            <h1 className="mt-4 text-3xl font-bold tracking-tight text-navy sm:text-4xl">
              Coba Wero langsung dari browser.
            </h1>
            <p className="mt-4 text-base leading-relaxed text-muted">
              Pratinjau ini menjalankan aplikasi Flutter yang sama dengan versi
              Android. Tekan <strong>Mulai</strong> pada layar pembuka untuk
              melihat Beranda, Peta Bantuan, Kabar Gunung MAGMA, dan Tur Gunung
              3D dengan navigasi bawah kapsul.
            </p>
            <p className="mt-3 text-sm leading-relaxed text-muted">
              Model gunung 3D merupakan ilustrasi edukasi. Pantauan MAGMA
              menampilkan laporan bersumber PVMBG dengan waktu laporan dan
              sinkronisasi yang terpisah. Wero bukan kanal peringatan resmi
              PVMBG.
            </p>
            <div className="mt-6 flex flex-wrap gap-3">
              <Link
                href="/pantauan"
                className="inline-flex min-h-[48px] items-center justify-center rounded-full bg-navy px-5 text-sm font-semibold text-white hover:bg-[#173554]"
              >
                Buka Kabar Merapi
              </Link>
              <Link
                href="/"
                className="inline-flex min-h-[48px] items-center justify-center rounded-full border border-navy bg-surface px-5 text-sm font-semibold text-navy hover:bg-canvas"
              >
                Kembali ke Beranda
              </Link>
            </div>
          </div>

          <div className="rounded-[20px] border-[1.5px] border-navy bg-surface p-5 shadow-[0_3px_0_#10263D]">
            <PhoneMockup initialRoute={initialRoute} />
          </div>
        </div>
      </main>
    </div>
  );
}
