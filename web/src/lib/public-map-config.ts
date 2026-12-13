export function publicMapConfig(env: NodeJS.ProcessEnv) {
  const token = (env.NEXT_PUBLIC_MAPBOX_TOKEN || '').trim();
  const available = token.startsWith('pk.');
  const preference = env.MAP_PROVIDER?.trim().toLowerCase();
  const mapProvider = available && (!preference || preference === 'mapbox')
    ? 'mapbox' : 'osm';
  return { mapProvider, mapboxToken: mapProvider === 'mapbox' ? token : '' };
}
