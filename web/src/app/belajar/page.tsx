import Link from "next/link";
import { BookOpen, Download, Mountain, MoveDown, Waves, Activity } from "lucide-react";
import LearningProgressOverview from "@/components/learning/LearningProgress";
import { learningCatalog, learningReviewDate } from "@/lib/learning/content";

const icons = { volcano: Mountain, earthquake: Activity, tsunami: Waves, landslide: MoveDown };

export default function LearningPage() {
  return <>
    <section className="learn-hero">
      <div><span className="learn-eyebrow">Ruang belajar · tanpa login</span><h1>Kenali bahayanya.<br />Siapkan langkahmu.</h1><p>Materi singkat untuk memahami bencana geologi, membaca informasi bersumber, dan menyiapkan diri bersama keluarga.</p>
        <div className="learn-actions"><a className="learn-button" href="#topik"><BookOpen size={17} aria-hidden /> Pilih topik</a><a className="learn-button learn-button-outline" href="/belajar/offline" download><Download size={17} aria-hidden /> Unduh materi offline</a></div>
        <small>Versi {learningCatalog.version} · Diperiksa editorial {learningReviewDate()}</small>
      </div><div className="learn-hero-art" aria-hidden><Mountain size={100} strokeWidth={1.1} /><span>BACA → PAHAMI → LATIH</span></div>
    </section>
    <LearningProgressOverview />
    <section id="topik" aria-labelledby="topics-title"><div className="learn-heading-row"><h2 id="topics-title">Mulai dari lingkunganmu</h2><span>4 topik · 3 pertanyaan per topik</span></div>
      <div className="learn-grid">{learningCatalog.lessons.map(lesson => {
        const Icon = icons[lesson.category as keyof typeof icons] ?? BookOpen;
        return <article className="learn-panel learn-topic" key={lesson.id}><span className="learn-topic-icon"><Icon size={27} aria-hidden /></span><small>{lesson.minutes} menit baca · kuis singkat</small><h3><Link href={`/belajar/${lesson.id}`}>{lesson.title}</Link></h3><p>{lesson.summary}</p><Link className="learn-topic-link" href={`/belajar/${lesson.id}`}>Pelajari topik <span aria-hidden>→</span></Link></article>;
      })}</div>
    </section>
    <section className="learn-grid learn-next-steps"><article className="learn-panel"><span className="learn-eyebrow">Dari model ke pemahaman</span><h2>Jelajahi gunung api 3D</h2><p>Putar model dan pelajari kawah, abu, awan panas, serta lahar. Model merupakan rekaan untuk belajar.</p><Link className="learn-button learn-button-outline" href="/demo?route=/volcano-tour">Buka tur gunung 3D</Link></article><article className="learn-panel"><span className="learn-eyebrow">Dari pemahaman ke informasi</span><h2>Baca laporan gunungmu</h2><p>Periksa sumber, tanggal laporan, dan rekomendasi MAGMA Indonesia, PVMBG. Materi belajar ini tidak memuat status aktivitas terkini.</p><Link className="learn-button learn-button-outline" href="/pantauan">Buka pantauan MAGMA</Link></article></section>
    <aside className="learn-note"><strong>Tentang materi</strong><p>{learningCatalog.reviewNote} Paket offline berisi bacaan dan pembahasan latihan; tautan sumber memerlukan koneksi internet.</p></aside>
  </>;
}
