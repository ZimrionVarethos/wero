import { redirect } from 'next/navigation';

export default async function FormerMonitorPage({ searchParams }: { searchParams: Promise<{ gunung?: string }> }) {
  const query = await searchParams;
  const code = typeof query.gunung === 'string' && /^[A-Za-z0-9]{2,10}$/.test(query.gunung) ? query.gunung.toUpperCase() : null;
  redirect('/cek-update' + (code ? '?gunung=' + encodeURIComponent(code) : ''));
}
