import type { LearningLesson, LearningQuestion } from "./content";

export interface LearningResult {
  firstScore: number;
  lastScore: number;
  bestScore: number;
  total: number;
  attempts: number;
  lastCompletedAt: string;
}

export interface LearningProgress {
  version: string;
  results: Record<string, LearningResult>;
}

export const learningProgressKey = "wero_learning_progress_v1";

export function gradeQuiz(questions: LearningQuestion[], answers: number[]) {
  if (answers.length !== questions.length || questions.some((question, i) =>
    !Number.isInteger(answers[i]) || answers[i] < 0 || answers[i] >= question.options.length)) {
    throw Error("Jawab semua pertanyaan terlebih dahulu.");
  }
  return questions.reduce((score, question, index) => score + Number(answers[index] === question.correctIndex), 0);
}

export function parseLearningProgress(raw: string | null, version: string, lessons: LearningLesson[]): LearningProgress {
  const empty = { version, results: {} };
  if (!raw) return empty;
  try {
    const value = JSON.parse(raw);
    if (!value || value.version !== version || !value.results || typeof value.results !== "object") return empty;
    const results: Record<string, LearningResult> = {};
    for (const lesson of lessons) {
      const result = value.results[lesson.id];
      if (!result || result.total !== lesson.quiz.length || !Number.isInteger(result.attempts) || result.attempts < 1 ||
        ![result.firstScore, result.lastScore, result.bestScore].every(score => Number.isInteger(score) && score >= 0 && score <= result.total) ||
        result.bestScore < Math.max(result.firstScore, result.lastScore) ||
        typeof result.lastCompletedAt !== "string" || !Number.isFinite(Date.parse(result.lastCompletedAt))) continue;
      results[lesson.id] = {
        firstScore: result.firstScore, lastScore: result.lastScore, bestScore: result.bestScore,
        total: result.total, attempts: result.attempts, lastCompletedAt: result.lastCompletedAt,
      };
    }
    return { version, results };
  } catch { return empty; }
}

export function recordLearningResult(progress: LearningProgress, lesson: LearningLesson, score: number, completedAt: string): LearningProgress {
  if (!Number.isInteger(score) || score < 0 || score > lesson.quiz.length || !Number.isFinite(Date.parse(completedAt))) {
    throw Error("Hasil latihan tidak valid.");
  }
  const previous = progress.results[lesson.id];
  return { ...progress, results: { ...progress.results, [lesson.id]: {
    firstScore: previous?.firstScore ?? score, lastScore: score,
    bestScore: Math.max(previous?.bestScore ?? 0, score), total: lesson.quiz.length,
    attempts: (previous?.attempts ?? 0) + 1, lastCompletedAt: completedAt,
  } } };
}
