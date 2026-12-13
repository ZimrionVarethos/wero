"use client";

import { useRef, useState } from "react";
import { learningCatalog, type LearningLesson } from "@/lib/learning/content";
import { gradeQuiz, learningProgressKey, parseLearningProgress, recordLearningResult } from "@/lib/learning/progress";
import { useLearningProgress } from "./LearningProgress";

export default function LearningQuiz({ lesson }: { lesson: LearningLesson }) {
  const [answers, setAnswers] = useState<number[]>(() => lesson.quiz.map(() => -1));
  const [result, setResult] = useState<number | null>(null);
  const [saveError, setSaveError] = useState(false);
  const resultHeading = useRef<HTMLHeadingElement>(null);
  const progress = useLearningProgress();
  const previous = progress.results[lesson.id];
  const answered = answers.filter(answer => answer >= 0).length;

  function submit(event: React.FormEvent) {
    event.preventDefault();
    if (result !== null || answered !== lesson.quiz.length) return;
    const score = gradeQuiz(lesson.quiz, answers);
    setResult(score);
    try {
      const current = parseLearningProgress(window.localStorage.getItem(learningProgressKey), learningCatalog.version, learningCatalog.lessons);
      const next = recordLearningResult(current, lesson, score, new Date().toISOString());
      window.localStorage.setItem(learningProgressKey, JSON.stringify(next));
      window.dispatchEvent(new Event("wero-learning-progress"));
    } catch { setSaveError(true); }
    window.requestAnimationFrame(() => resultHeading.current?.focus());
  }

  return <section id="latihan" className="learn-panel learn-quiz" aria-labelledby="quiz-title">
    <span className="learn-eyebrow">Cek pemahaman</span>
    <h2 id="quiz-title">Coba {lesson.quiz.length} pertanyaan</h2>
    <p>Jawab dari pemahamanmu, lalu baca penjelasannya. Nilai latihan tidak menilai kesiapan menghadapi keadaan darurat.</p>
    {previous && <p className="learn-saved-score">Catatan perangkat: pertama {previous.firstScore}/{previous.total}, terakhir {previous.lastScore}/{previous.total}, terbaik {previous.bestScore}/{previous.total} · {previous.attempts} percobaan.</p>}
    <form onSubmit={submit}>
      {lesson.quiz.map((question, index) => <fieldset key={question.id} disabled={result !== null}>
        <legend>{index + 1}. {question.prompt}</legend>
        {question.options.map((option, optionIndex) => <label className="learn-answer" key={optionIndex}>
          <input type="radio" name={`question-${question.id}`} value={optionIndex} checked={answers[index] === optionIndex} onChange={() => setAnswers(current => current.map((value, i) => i === index ? optionIndex : value))} required />
          <span>{option}</span>
        </label>)}
        {result !== null && <div className="learn-feedback" id={`feedback-${question.id}`}>
          <strong>{answers[index] === question.correctIndex ? "Benar." : "Perlu dipelajari lagi."} Jawaban: {question.options[question.correctIndex]}</strong>
          <p>{question.explanation}</p>
        </div>}
      </fieldset>)}
      {result === null && <div className="learn-heading-row"><span>{answered}/{lesson.quiz.length} terjawab</span><button className="learn-button" type="submit" disabled={answered !== lesson.quiz.length}>Periksa jawaban</button></div>}
    </form>
    {result !== null && <div className="learn-quiz-result" role="status">
      <h3 tabIndex={-1} ref={resultHeading}>Hasil latihan: {result}/{lesson.quiz.length}</h3>
      <p>{result === lesson.quiz.length ? "Semua jawaban benar. Baca kembali rujukan saat memerlukan penjelasan lebih lanjut." : "Baca pembahasan di atas dan ulangi bagian yang belum dipahami."}</p>
      <p>{saveError ? "Hasil terlihat di halaman ini, tetapi browser tidak mengizinkan penyimpanan progres." : "Hasil latihan tersimpan di browser ini."}</p>
      <button className="learn-button learn-button-outline" type="button" onClick={() => {
        setAnswers(lesson.quiz.map(() => -1)); setResult(null); setSaveError(false);
      }}>Latihan lagi</button>
    </div>}
  </section>;
}
