import 'server-only';
import { createClient } from '@/lib/supabase/server';
import { createClient as createSupabaseClient } from '@supabase/supabase-js';
import { HttpError } from '@/lib/admin/session';

export async function requireUser(request: Request) {
  const authorization = request.headers.get('authorization');
  if (authorization?.startsWith('Bearer ')) {
    const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
    const key = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY;
    if (!url || !key) throw new HttpError(503, 'Autentikasi belum tersedia.');
    const client = createSupabaseClient(url,key,{ auth:{ persistSession:false, autoRefreshToken:false } });
    const { data, error } = await client.auth.getUser(authorization.slice(7));
    if (error || !data.user) throw new HttpError(401, 'Silakan masuk kembali.');
    return data.user;
  }
  const client = await createClient();
  const { data, error } = await client.auth.getUser();
  if (error || !data.user) throw new HttpError(401, 'Silakan masuk kembali.');
  return data.user;
}
