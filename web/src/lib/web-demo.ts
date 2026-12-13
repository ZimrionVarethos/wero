export interface WebDemoAccount {
  confirmed: boolean;
  privileged: boolean;
  restricted: boolean;
}

export async function webDemoCredentials(
  env: NodeJS.ProcessEnv,
  lookup: (email: string) => Promise<WebDemoAccount | null>,
) {
  const email = env.WERO_WEB_DEMO_EMAIL?.trim().toLowerCase();
  const password = env.WERO_WEB_DEMO_PASSWORD;
  if (!email || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) || !password || password.length < 6) return null;
  const admins = (env.ADMIN_EMAILS ?? '').split(',').map(value => value.trim().toLowerCase());
  if (admins.includes(email)) return null;
  const account = await lookup(email);
  if (!account?.confirmed || account.privileged || account.restricted) return null;
  return { email, password };
}
