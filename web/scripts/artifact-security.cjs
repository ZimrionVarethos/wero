const zlib = require('node:zlib');

function containsMapboxToken(content, { publicTokens = true } = {}) {
  const pattern = publicTokens
    ? /\b(?:pk|sk)\.[A-Za-z0-9_-]{15,}\.[A-Za-z0-9_-]{10,}/
    : /\bsk\.[A-Za-z0-9_-]{15,}\.[A-Za-z0-9_-]{10,}/;
  return pattern.test(content.toString('latin1')) || pattern.test(content.toString('utf16le'));
}

function inspectApk(zip, inspect) {
  let end = -1;
  for (let i = zip.length - 22; i >= Math.max(0, zip.length - 65557); i--) {
    if (zip.readUInt32LE(i) === 0x06054b50) { end = i; break; }
  }
  if (end < 0) throw Error('APK ZIP directory missing');
  const count = zip.readUInt16LE(end + 10);
  let cursor = zip.readUInt32LE(end + 16);
  let inspected = 0;
  for (let i = 0; i < count; i++) {
    if (zip.readUInt32LE(cursor) !== 0x02014b50) throw Error('Invalid APK ZIP entry');
    const method = zip.readUInt16LE(cursor + 10);
    const size = zip.readUInt32LE(cursor + 20);
    const nameLength = zip.readUInt16LE(cursor + 28);
    const extra = zip.readUInt16LE(cursor + 30);
    const comment = zip.readUInt16LE(cursor + 32);
    const local = zip.readUInt32LE(cursor + 42);
    const name = zip.toString('utf8', cursor + 46, cursor + 46 + nameLength);
    cursor += 46 + nameLength + extra + comment;
    const start = local + 30 + zip.readUInt16LE(local + 26) + zip.readUInt16LE(local + 28);
    const data = zip.subarray(start, start + size);
    const content = method === 0 ? data : method === 8
      ? zlib.inflateRawSync(data, { maxOutputLength: 100 * 1024 * 1024 }) : null;
    if (!content) throw Error('Unsupported APK compression');
    inspect(content, name);
    inspected++;
  }
  return inspected;
}

module.exports = { containsMapboxToken, inspectApk };
