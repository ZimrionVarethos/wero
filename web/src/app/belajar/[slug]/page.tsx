import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import LearningQuiz from "@/components/learning/LearningQuiz";
import { getLearningLesson, learningCatalog, learningReviewDate, volcanoLearningContext } from "@/lib/learning/content";

export function generateStaticParams() {
  return learningCatalog.lessons.map(lesson => ({ slug: lesson.id }));
}

export async function generateMetadata({ params }: { params: Promise<{ slug: string }> }): Promise<Metadata> {
  const lesson = getLearningLesson((await params).slug);
  return { title: lesson ? `${lesson.title} · Belajar Wero` : "Materi tidak ditemukan · Wero" };
}

export default async function LessonPage({ params, searchParams }: {
  params: Promise<{ slug: string }>;
  searchParams: Promise<{ gunung?: string | string[] }>;
}) {
  const lesson = getLearningLesson((await params).slug);
  if (!lesson) notFound();
  const query = await searchParams;
  const code = lesson.id === "gunung-api" && typeof query.gunung === "string" ? volcanoLearningContext(query.gunung) : null;
  return <>
    <Link href="/belajar" className="learn-back">← Semua topik belajar</Link>
    <header className="learn-lesson-header"><span className="learn-eyebrow">{lesson.minutes} menit baca · materi edukasi</span><h1>{lesson.title}</h1><p>{lesson.summary}</p><small>Versi {learningCatalog.version} · Diperiksa editorial {learningReviewDate()}</small></header>
    {code && <aside className="learn-note"><strong>Kode gunung pada tautan: {code}</strong><p>Materi di bawah berlaku umum. Untuk kondisi gunung tersebut, cocokkan nama, rekomendasi, dan waktu pada laporan sumber.</p><Link href={`/pantauan?gunung=${encodeURIComponent(code)}`}>Kembali ke laporan gunung →</Link></aside>}
    <div className="learn-lesson-grid"><article className="learn-reading" aria-label="Materi belajar">
      {lesson.sections.map((section, index) => <section key={section.title} className="learn-panel"><span className="learn-step">0{index + 1}</span><h2>{section.title}</h2><ul>{section.bullets.map(bullet => <li key={bullet}>{bullet}</li>)}</ul></section>)}
      <section className="learn-panel learn-sources"><h2>Rujukan materi</h2><p>{learningCatalog.reviewNote}</p><ul>{lesson.sources.map(source => <li key={source.url}><a href={source.url} target="_blank" rel="noopener noreferrer">{source.label} ↗</a></li>)}</ul><small>Rujukan berbeda dari laporan MAGMA terkini. Bacaan offline tetap memakai versi materi yang diunduh.</small></section>
    </article><aside className="learn-lesson-aside"><div className="learn-panel"><h2>Lanjutkan belajarmu</h2><a className="learn-button" href="#latihan">Kerjakan kuis</a>{lesson.id === "gunung-api" && <Link className="learn-button learn-button-outline" href="/demo?route=/volcano-tour">Coba tur gunung 3D</Link>}<Link className="learn-button learn-button-outline" href={code ? `/pantauan?gunung=${encodeURIComponent(code)}` : "/pantauan"}>Pantauan MAGMA</Link><a href="/belajar/offline" download className="learn-back">Unduh semua materi offline ↓</a><p>Rencana evakuasi dan instruksi untuk wilayahmu mengikuti otoritas setempat.</p></div></aside></div>
    <LearningQuiz key={lesson.id} lesson={lesson} />
  </>;
}
