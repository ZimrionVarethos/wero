import catalog from "@/content/learning.json";

export interface LearningQuestion {
  id: string;
  prompt: string;
  options: string[];
  correctIndex: number;
  explanation: string;
}

export interface LearningLesson {
  id: string;
  title: string;
  category: string;
  summary: string;
  minutes: number;
  sections: { title: string; bullets: string[] }[];
  sources: { label: string; url: string }[];
  quiz: LearningQuestion[];
}

export const learningCatalog: {
  version: string;
  reviewedAt: string;
  reviewNote: string;
  lessons: LearningLesson[];
} = catalog;

export function getLearningLesson(id: string) {
  return learningCatalog.lessons.find(lesson => lesson.id === id);
}

export function learningReviewDate() {
  return new Intl.DateTimeFormat("id-ID", { dateStyle: "long", timeZone: "Asia/Jakarta" })
    .format(new Date(`${learningCatalog.reviewedAt}T00:00:00+07:00`));
}

export function volcanoLearningContext(raw?: string): string | null {
  return raw && /^[A-Za-z0-9_-]{1,20}$/.test(raw) ? raw.toUpperCase() : null;
}
