import type { Metadata } from "next";
import Link from "next/link";
import PhoneMockup from "@/components/landing/PhoneMockup";

export const metadata: Metadata = {
  title: "Demo Wero Mobile",
  description: "Coba aplikasi Wero dan tur gunung api 3D langsung di browser.",
};

export default function MobileDemoPage() {
  return <main className="mx-auto max-w-5xl px-4 py-8 sm:px-8">
    <Link href="/" className="text-sm font-semibold text-navy underline underline-offset-4">← Website Wero</Link>
    <div className="mt-8 grid items-start gap-8 md:grid-cols-2">
      <div className="md:sticky md:top-10">
        <p className="text-xs font-bold uppercase tracking-widest text-accent">Wero Mobile</p>
        <h1 className="mt-3 text-4xl font-bold tracking-tight text-navy">Coba dari browser.</h1>
        <p className="mt-4 leading-7 text-muted">Jelajahi gunung api 3D, putar dan perbesar model, lalu kenali kawah, abu, awan panas, lahar, dan permukiman.</p>
        <p className="mt-4 leading-7 text-muted">Model gunung merupakan ilustrasi edukasi. Pantauan MAGMA menampilkan informasi resmi dengan sumber dan waktu laporan. Wero bukan kanal peringatan resmi PVMBG.</p>
        <p className="mt-4 leading-7 text-muted">Demo menjalankan aplikasi Flutter yang sama dengan versi HP. Fitur akun memakai sesi dan data asli setelah login.</p>
      </div>
      <PhoneMockup />
    </div>
  </main>;
}
