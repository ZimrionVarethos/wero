"use client";

import { useSyncExternalStore } from "react";
import Link from "next/link";
import { learningCatalog } from "@/lib/learning/content";
import { learningProgressKey, parseLearningProgress } from "@/lib/learning/progress";

export function useLearningProgress() {
  const raw = useSyncExternalStore(subscribe, snapshot, () => null);
  return parseLearningProgress(raw, learningCatalog.version, learningCatalog.lessons);
}

function snapshot() {
  try { return window.localStorage.getItem(learningProgressKey); } catch { return null; }
}

function subscribe(callback: () => void) {
  window.addEventListener("storage", callback);
  window.addEventListener("wero-learning-progress", callback);
  return () => {
    window.removeEventListener("storage", callback);
    window.removeEventListener("wero-learning-progress", callback);
  };
}

export default function LearningProgressOverview() {
  const progress = useLearningProgress();
  const completed = Object.keys(progress.results).length;
  return <section className="learn-progress" aria-label="Progres belajar perangkat">
    <div className="learn-heading-row"><h2>Langkah belajarmu</h2><strong>{completed}/{learningCatalog.lessons.length} latihan</strong></div>
    <progress value={completed} max={learningCatalog.lessons.length} aria-label="Jumlah topik yang sudah dikerjakan" />
    <p>Hasil tersimpan di browser ini, tanpa mengirim jawaban atau identitas ke server. Versi materi baru memulai progres baru.</p>
    {completed > 0 && <ul className="learn-results">{learningCatalog.lessons.filter(lesson => progress.results[lesson.id]).map(lesson => {
      const result = progress.results[lesson.id];
      return <li key={lesson.id}><Link href={`/belajar/${lesson.id}`}>{lesson.title}</Link><span>Terakhir {result.lastScore}/{result.total} · terbaik {result.bestScore}/{result.total}</span></li>;
    })}</ul>}
    {completed > 0 && <button type="button" className="learn-text-button" onClick={() => {
      try { window.localStorage.removeItem(learningProgressKey); window.dispatchEvent(new Event("wero-learning-progress")); } catch {}
    }}>Hapus progres perangkat</button>}
  </section>;
}
