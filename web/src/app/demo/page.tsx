import type { Metadata } from "next";
import Link from "next/link";
import PhoneMockup from "@/components/landing/PhoneMockup";
import PublicNav from "@/components/landing/PublicNav";
import ScenicBackground from "@/components/landing/ScenicBackground";
import PublicPageHero from "@/components/landing/PublicPageHero";

export const metadata: Metadata = {
  title: "Pratinjau Wero Mobile",
  description:
      "Coba aplikasi Wero Mobile, layar pembuka Merapi Saat Fajar, peta bantuan, dan video mitigasi langsung di browser.",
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
          <div className="lg:sticky lg:top-8">
            <PublicPageHero
              id="mobile-demo-heading"
              eyebrow="Wero Mobile · Pratinjau langsung"
              title={<>Coba Wero langsung dari browser.</>}
              description="Tekan Mulai untuk membuka login. Jika tersedia, akun demo web akan mengisi kolom email dan kata sandi. Tekan Masuk ke Wero untuk mencoba, atau gunakan akunmu sendiri. Video mitigasi melengkapi materi belajar; laporan MAGMA tetap mengikuti sumber PVMBG."
              actions={<>
                <Link href="/cek-update" className="info-button">Cek Update</Link>
                <Link href="/" className="info-button info-button-outline">Kembali ke Beranda</Link>
              </>}
            />
          </div>

          <div className="mx-auto w-full max-w-[400px] rounded-[20px] border-[1.5px] border-navy bg-surface p-3.5 shadow-[0_3px_0_#10263D] sm:p-5">
            <PhoneMockup initialRoute={initialRoute} />
          </div>
        </div>
      </main>
    </div>
  );
}
