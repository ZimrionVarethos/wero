import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";
import PhoneMockup from "@/components/landing/PhoneMockup";
import PublicNav from "@/components/landing/PublicNav";
import ScenicBackground from "@/components/landing/ScenicBackground";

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
    <div className="public-scenic-page min-h-screen bg-canvas text-navy flex flex-col">
      <ScenicBackground compact />
      <PublicNav
        active={initialRoute === "/evacuation" ? "peta" : undefined}
        variant="light"
      />
      <main className="mx-auto w-full max-w-[1120px] flex-1 px-4 pb-14 pt-2 sm:px-8">
        <div className="grid items-start gap-6 lg:grid-cols-[1fr_396px]">
          <div className="lg:sticky lg:top-8 overflow-hidden rounded-[20px] border-[1.5px] border-navy bg-surface shadow-[0_3px_0_#10263D]">
            <div className="relative bg-navy-deep px-5 py-6 text-white sm:px-7 border-b-[1.5px] border-navy">
              <Image
                src="/merapi-fajar-web.jpg"
                alt=""
                fill
                sizes="(max-width: 1120px) 100vw, 720px"
                aria-hidden="true"
                className="object-cover object-[center_36%] opacity-40"
              />
              <div
                className="absolute inset-0 bg-gradient-to-r from-[#071B2B]/90 via-[#071B2B]/65 to-[#071B2B]/30"
                aria-hidden="true"
              />
              <div className="relative">
                <span className="inline-flex items-center rounded-full border border-navy bg-peach px-3.5 py-1 text-xs font-bold uppercase tracking-wider text-navy">
                  Wero Mobile · Pratinjau Langsung
                </span>
                <h1 className="mt-3 text-2xl font-bold tracking-tight text-white sm:text-4xl">
                  Coba Wero langsung dari browser.
                </h1>
              </div>
            </div>

            <div className="p-5 sm:p-7">
              <p className="text-sm sm:text-base leading-relaxed text-muted">
                Pratinjau ini menjalankan aplikasi Flutter yang sama dengan
                versi Android. Tekan <strong>Mulai</strong> pada layar pembuka
                untuk melihat Beranda, Peta Bantuan, Kabar Gunung MAGMA, dan Tur
                Gunung 3D dengan navigasi bawah kapsul.
              </p>
              <p className="mt-3 text-xs sm:text-sm leading-relaxed text-muted">
                Model gunung 3D merupakan ilustrasi edukasi. Pantauan MAGMA
                menampilkan laporan bersumber PVMBG dengan waktu laporan dan
                sinkronisasi yang terpisah. Wero bukan kanal peringatan resmi
                PVMBG.
              </p>
              <div className="mt-6 flex flex-col gap-2.5 sm:flex-row sm:flex-wrap">
                <Link
                  href="/pantauan"
                  className="inline-flex min-h-[48px] items-center justify-center rounded-full bg-navy px-5 text-sm font-semibold text-white shadow-[0_2px_0_#071B2B] hover:bg-[#173554]"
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
          </div>

          <div className="mx-auto w-full max-w-[400px] rounded-[20px] border-[1.5px] border-navy bg-surface p-3.5 shadow-[0_3px_0_#10263D] sm:p-5">
            <PhoneMockup initialRoute={initialRoute} />
          </div>
        </div>
      </main>
    </div>
  );
}
