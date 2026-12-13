export function youtubeEmbedUrl(value: string | undefined): string | null {
  if (!value?.trim()) return null;
  try {
    const url = new URL(value.trim());
    if (url.protocol !== 'https:' || url.username || url.password || url.port) return null;
    const host = url.hostname;
    const parts = url.pathname.split('/').filter(Boolean);
    let id: string | null = null;
    if (host === 'youtu.be' || host === 'www.youtu.be') {
      if (parts.length === 1) id = parts[0];
    } else if (['youtube.com', 'www.youtube.com', 'm.youtube.com', 'music.youtube.com'].includes(host)) {
      if (url.pathname === '/watch') id = url.searchParams.get('v');
      else if (parts.length === 2 && ['embed', 'shorts', 'live'].includes(parts[0])) id = parts[1];
    } else if (['youtube-nocookie.com', 'www.youtube-nocookie.com'].includes(host)) {
      if (parts.length === 2 && parts[0] === 'embed') id = parts[1];
    }
    return id && /^[A-Za-z0-9_-]{11}$/.test(id)
      ? `https://www.youtube-nocookie.com/embed/${id}?rel=0&playsinline=1`
      : null;
  } catch {
    return null;
  }
}

export function mobileVideoConfig(value: string | undefined) {
  const embedUrl = youtubeEmbedUrl(value);
  if (!embedUrl) return null;
  const id = new URL(embedUrl).pathname.split('/').pop()!;
  return { id, embedUrl, watchUrl: `https://www.youtube.com/watch?v=${id}` };
}
