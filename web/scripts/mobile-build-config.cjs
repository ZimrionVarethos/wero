function mobileBuildConfig(env) {
  const values = {
    SUPABASE_URL: env.NEXT_PUBLIC_SUPABASE_URL || '',
    SUPABASE_ANON_KEY: env.NEXT_PUBLIC_SUPABASE_ANON_KEY || env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY || '',
    BACKEND_URL: env.WERO_BACKEND_URL || env.BACKEND_URL || 'https://wero-mu.vercel.app',
  };
  if (!values.SUPABASE_URL || !values.SUPABASE_ANON_KEY) {
    throw Error('Public Supabase configuration is missing');
  }
  if (values.SUPABASE_ANON_KEY.startsWith('sb_secret_')) {
    throw Error('Mobile requires a Supabase publishable or anon key');
  }
  if (values.SUPABASE_ANON_KEY.startsWith('eyJ')) {
    let role;
    try {
      role = JSON.parse(Buffer.from(values.SUPABASE_ANON_KEY.split('.')[1], 'base64url')).role;
    } catch {
      throw Error('Invalid Supabase anon key');
    }
    if (role !== 'anon') throw Error('Mobile requires a Supabase publishable or anon key');
  }
  return values;
}

module.exports = { mobileBuildConfig };
