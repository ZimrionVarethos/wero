const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');

const root = path.resolve(__dirname, '../..');
const contentPath = path.join(root, 'web/src/content/learning.json');
const dartPath = path.join(root, 'lib/data/geology_guides_data.dart');
const dartString = value => JSON.stringify(value).replace(/\$/g, '\\$');

function generateLearningGuides(catalog) {
  const ids = { 'gunung-api': 'guide-gunung-api', 'gempa-bumi': 'guide-gempa', tsunami: 'guide-tsunami', 'gerakan-tanah': 'guide-longsor' };
  const lessons = catalog.lessons.map(lesson => `  EmergencyGuide(\n    id: ${dartString(ids[lesson.id])},\n    title: ${dartString(lesson.title)},\n    category: GuideCategory.${lesson.category},\n    iconName: ${dartString(lesson.category)},\n    summary: ${dartString(lesson.summary)},\n    emergencyNumbers: [],\n    learningSlug: ${dartString(lesson.id)},\n    reviewedAt: ${dartString(catalog.reviewedAt)},\n    revision: ${dartString(catalog.version)},\n    sources: [\n${lesson.sources.map(source => `      GuideSource(label: ${dartString(source.label)}, url: ${dartString(source.url)}),`).join('\n')}\n    ],\n    phases: [\n${lesson.sections.map(section => `      GuidePhase(phaseName: ${dartString(section.title)}, instructions: [\n${section.bullets.map(bullet => `        ${dartString(bullet)},`).join('\n')}\n      ]),`).join('\n')}\n    ],\n  ),`).join('\n');
  const digest = crypto.createHash('sha256').update(JSON.stringify(catalog)).digest('hex');
  return `import '../models/emergency_guide.dart';\n\nconst geologyContentDigest = '${digest}';\n\nconst List<EmergencyGuide> geologyEmergencyGuides = [\n${lessons}\n];\n`;
}

if (require.main === module) {
  const output = generateLearningGuides(JSON.parse(fs.readFileSync(contentPath, 'utf8')));
  if (process.argv.includes('--check')) {
    const digest = output.match(/const geologyContentDigest = '([a-f0-9]+)'/)[1];
    if (!fs.existsSync(dartPath) || !fs.readFileSync(dartPath, 'utf8').includes(digest)) throw Error('Learning content changed. Run node web/scripts/sync-learning-content.cjs.');
  } else {
    fs.writeFileSync(dartPath, output);
    console.log('Flutter geology guides synchronized from the shared learning catalog.');
  }
}

module.exports = { generateLearningGuides };
