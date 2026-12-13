import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";
import MagmaMonitor from "@/components/MagmaMonitor";
import PublicNav from "@/components/landing/PublicNav";
import ScenicBackground from "@/components/landing/ScenicBackground";

export const metadata: Metadata = {
  title: "Kabar Merapi & Gunung Api · Wero",
  description:
    "Pantau status aktivitas dan rekomendasi resmi gunung api dari MAGMA Indonesia/PVMBG. Wero bukan kanal peringatan resmi PVMBG.",
};

export default function PantauanPage() {
  return (
    <div className="public-scenic-page min-h-screen bg-canvas text-navy flex flex-col">
      <ScenicBackground compact />
      <PublicNav active="kabar" variant="light" />
      <main className="mx-auto w-full max-w-[1040px] flex-1 px-5 pb-16 pt-2 sm:px-10">
        <div className="mb-6 overflow-hidden rounded-[20px] border-[1.5px] border-navy bg-navy-deep text-white shadow-[0_3px_0_#10263D]">
          <div className="relative px-6 py-7 sm:px-8 sm:py-9">
            <Image
              src="/merapi-fajar-web.jpg"
              alt=""
              fill
              sizes="(max-width: 1040px) 100vw, 1040px"
              aria-hidden="true"
              className="object-cover object-[center_35%] opacity-45"
            />
            <div
              className="absolute inset-0 bg-gradient-to-r from-[#071B2B]/90 via-[#071B2B]/65 to-[#071B2B]/30"
              aria-hidden="true"
            />
            <div className="relative max-w-xl">
              <span className="inline-flex items-center rounded-full bg-peach px-3 py-1 text-xs font-bold text-navy">
                Kabar Merapi &amp; Katalog Nasional
              </span>
              <h2 className="mt-3 text-2xl font-bold tracking-tight text-white sm:text-3xl">
                Kenali status gunung dari sumbernya.
              </h2>
              <p className="mt-2 text-sm leading-relaxed text-[#D6EEF2]">
                Tanggal laporan dan waktu sinkronisasi ditampilkan terpisah agar
                warga selalu mengetahui kesegaran informasi.
              </p>
            </div>
          </div>
        </div>

        <MagmaMonitor />
      </main>

      <footer className="border-t border-line bg-surface">
        <div className="mx-auto flex w-full max-w-[1040px] flex-wrap items-center justify-between gap-4 px-5 py-6 text-xs font-semibold text-muted sm:px-10">
          <span>Wero bukan kanal peringatan resmi PVMBG.</span>
          <div className="flex flex-wrap gap-4 text-navy">
            <Link href="/" className="hover:text-orange">
              Beranda
            </Link>
            <Link href="/demo" className="hover:text-orange">
              Demo Mobile
            </Link>
            <Link href="/admin/login" className="hover:text-orange">
              Portal Petugas
            </Link>
          </div>
        </div>
      </footer>
    </div>
  );
}
