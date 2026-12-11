export function resolveBmkgSeverity(magStr: string | number | undefined, potensi = ''): 'AWAS' | 'SIAGA' | 'WASPADA' | 'INFO' {
  const magnitude = typeof magStr === 'number' ? magStr : Number.parseFloat(magStr || '0') || 0;
  const tsunami = /\b(?:berpotensi|potensi)\s+tsunami\b/i.test(potensi) && !/\b(?:tidak|tak)\b/i.test(potensi);
  if (tsunami || magnitude >= 7) return 'AWAS';
  if (magnitude >= 6) return 'SIAGA';
  if (magnitude >= 5) return 'WASPADA';
  return 'INFO';
}
