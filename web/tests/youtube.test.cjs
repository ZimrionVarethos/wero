const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const Module = require('node:module');
const ts = require('typescript');
const mod = new Module('src/lib/youtube.ts', module);
mod._compile(ts.transpileModule(fs.readFileSync('src/lib/youtube.ts', 'utf8'), { compilerOptions: { module: ts.ModuleKind.CommonJS } }).outputText, 'src/lib/youtube.ts');
const { youtubeEmbedUrl } = mod.exports;
const id = 'M7lc1UVf-VE';
const expected = `https://www.youtube-nocookie.com/embed/${id}?rel=0&playsinline=1`;

test('YouTube watch, shared, Shorts, live and embed links become a canonical player URL', () => {
  for (const link of [
    `https://www.youtube.com/watch?v=${id}&feature=shared`,
    `https://m.youtube.com/watch?v=${id}`,
    `https://youtu.be/${id}?si=simulation`,
    `https://youtube.com/shorts/${id}`,
    `https://youtube.com/live/${id}`,
    `https://youtube.com/embed/${id}`,
    `https://www.youtube-nocookie.com/embed/${id}`,
    ` https://www.youtube.com/watch?v=${id} `,
  ]) assert.equal(youtubeEmbedUrl(link), expected);
});

test('missing configuration and unsupported URLs produce no embedded content', () => {
  for (const link of [undefined, '', '  ', 'invalid', 'javascript:alert(1)',
    `http://youtube.com/watch?v=${id}`,
    `https://youtube.com.evil.test/watch?v=${id}`,
    `https://evil.test/?v=${id}`,
    `https://youtube.com@evil.test/watch?v=${id}`,
    `https://user:password@youtube.com/watch?v=${id}`,
    `https://youtube.com:444/watch?v=${id}`,
    'https://youtube.com/playlist?list=simulation',
    'https://youtube.com/watch?v=too-short',
    `https://youtu.be/${id}/extra`,
    `https://youtube.com/watch?v=${encodeURIComponent('<script>bad</script>')}`,
  ]) assert.equal(youtubeEmbedUrl(link), null);
});
