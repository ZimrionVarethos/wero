import type { Metadata } from "next";
import Link from "next/link";
import PublicNav from "@/components/landing/PublicNav";
import ScenicBackground from "@/components/landing/ScenicBackground";
import "./learning.css";

export const metadata: Metadata = {
  title: "Ruang Belajar Mitigasi · Wero",
  description: "Belajar kesiapsiagaan gunung api, gempa, tsunami, dan gerakan tanah dengan rujukan resmi, kuis, serta materi offline.",
};

export default function LearningLayout({ children }: { children: React.ReactNode }) {
  return <div className="learn-page public-scenic-page">
    <ScenicBackground compact />
    <a href="#belajar-utama" className="sr-only focus:not-sr-only">Lewati ke materi belajar</a>
    <PublicNav active="belajar" />
    <main id="belajar-utama" className="learn-main">{children}</main>
    <footer className="learn-footer"><span>Wero bukan kanal peringatan resmi PVMBG.</span><Link href="/belajar">Ruang belajar</Link><Link href="/pantauan">Pantauan MAGMA</Link><Link href="/demo?route=/volcano-tour">Tur 3D</Link></footer>
  </div>;
}
