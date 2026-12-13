const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const Module = require('node:module');
const crypto = require('node:crypto');
const ts = require('typescript');
const catalog = require('../src/content/learning.json');

function load(file, stubs = {}) {
  const mod = new Module(file, module);
  mod.paths = module.paths;
  const original = mod.require.bind(mod);
  mod.require = id => Object.hasOwn(stubs, id) ? stubs[id] : original(id);
  mod._compile(ts.transpileModule(fs.readFileSync(file, 'utf8'), { compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2022, esModuleInterop: true } }).outputText, file);
  return mod.exports;
}
const progress = load('src/lib/learning/progress.ts');
const content = load('src/lib/learning/content.ts', { '@/content/learning.json': catalog });
const offline = load('src/lib/learning/offline.ts', { './content': { learningCatalog: catalog } });

test('learning catalog has reviewed geological topics, valid answers, and official HTTPS sources', () => {
  assert.deepEqual(catalog.lessons.map(lesson => lesson.id), ['gunung-api', 'gempa-bumi', 'tsunami', 'gerakan-tanah']);
  const allowed = ['bnpb.go.id', 'www.bnpb.go.id', 'www.bmkg.go.id', 'gaia.bmkg.go.id', 'geologi.esdm.go.id', 'www.usgs.gov'];
  assert.ok(Number.isFinite(Date.parse(catalog.reviewedAt)));
  for (const lesson of catalog.lessons) {
    assert.equal(lesson.quiz.length, 3);
    assert.equal(new Set(lesson.quiz.map(q => q.id)).size, lesson.quiz.length);
    assert.ok(lesson.sources.length > 0);
    for (const source of lesson.sources) {
      const url = new URL(source.url);
      assert.equal(url.protocol, 'https:'); assert.ok(allowed.includes(url.hostname));
    }
    for (const question of lesson.quiz) {
      assert.ok(question.correctIndex >= 0 && question.correctIndex < question.options.length);
      assert.ok(question.explanation.length > 10);
    }
  }
  const digest = crypto.createHash('sha256').update(JSON.stringify(catalog)).digest('hex');
  assert.ok(fs.readFileSync('../lib/data/geology_guides_data.dart', 'utf8').includes(digest), 'Regenerate the Flutter guides after changing learning.json');
});

test('quiz rejects incomplete and tampered answers and calculates the actual score', () => {
  const questions = catalog.lessons[0].quiz;
  assert.throws(() => progress.gradeQuiz(questions, [1]));
  assert.throws(() => progress.gradeQuiz(questions, [1, 0, -1]));
  assert.throws(() => progress.gradeQuiz(questions, [1, 0, 99]));
  assert.equal(progress.gradeQuiz(questions, questions.map(q => q.correctIndex)), 3);
  assert.equal(progress.gradeQuiz(questions, [0, 0, 2]), 2);
});

test('progress preserves first, latest, and best results and resets for new material versions', () => {
  const lesson = catalog.lessons[0];
  const empty = progress.parseLearningProgress(null, catalog.version, catalog.lessons);
  const first = progress.recordLearningResult(empty, lesson, 1, '2026-12-13T02:00:00Z');
  const second = progress.recordLearningResult(first, lesson, 3, '2026-12-13T02:05:00Z');
  const third = progress.recordLearningResult(second, lesson, 2, '2026-12-13T02:10:00Z');
  assert.deepEqual([third.results[lesson.id].firstScore, third.results[lesson.id].lastScore, third.results[lesson.id].bestScore, third.results[lesson.id].attempts], [1, 2, 3, 3]);
  assert.equal(progress.parseLearningProgress(JSON.stringify(third), 'new-version', catalog.lessons).results[lesson.id], undefined);
  assert.deepEqual(progress.parseLearningProgress('{bad json', catalog.version, catalog.lessons).results, {});
  third.results[lesson.id].bestScore = 99;
  assert.deepEqual(progress.parseLearningProgress(JSON.stringify(third), catalog.version, catalog.lessons).results, {});
});

test('offline pack contains all lessons and explanations without runtime scripts or network assets', () => {
  const html = offline.renderOfflineLearning();
  assert.ok(html.includes(catalog.version));
  for (const lesson of catalog.lessons) {
    assert.ok(html.includes(`id="${lesson.id}"`));
    for (const question of lesson.quiz) assert.ok(html.includes(offline.escapeLearningHtml(question.explanation)));
  }
  assert.doesNotMatch(html, /<script|<iframe|<img|<link|<form/i);
  assert.ok(html.includes("default-src 'none'"));
  const changed = structuredClone(catalog);
  changed.lessons[0].title = '<script>alert("unsafe")</script>';
  assert.doesNotMatch(offline.renderOfflineLearning(changed), /<script>/i);
});

test('former web learning download directs visitors to the mobile application information', () => {
  const route = load('src/app/belajar/offline/route.ts');
  const response = route.GET(new Request('https://wero.example/belajar/offline'));
  assert.equal(response.status, 307);
  assert.equal(response.headers.get('location'), 'https://wero.example/about#aplikasi-warga');
  assert.equal(response.headers.get('content-disposition'), null);
});

test('volcano context cannot inject paths into shared learning content', () => {
  assert.equal(content.volcanoLearningContext('mer'), 'MER');
  assert.equal(content.volcanoLearningContext('../../admin'), null);
  assert.equal(content.volcanoLearningContext('<script>'), null);
});
