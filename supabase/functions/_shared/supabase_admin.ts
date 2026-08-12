import { createClient, type User } from 'npm:@supabase/supabase-js@2';

/** service_role client — bypasses RLS. Every write to `gifts`/`recurring_gifts` goes through this. */
export function createAdminClient() {
  return createClient(
    Deno.env.get('SUPABASE_URL')!,
    Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
  );
}

/** Resolves the calling user from the request's `Authorization` header, verified against Supabase Auth. Null if missing/invalid — the caller decides how to respond. */
export async function getAuthenticatedUser(req: Request): Promise<User | null> {
  const authHeader = req.headers.get('Authorization');
  if (!authHeader) return null;

  const client = createClient(
    Deno.env.get('SUPABASE_URL')!,
    Deno.env.get('SUPABASE_ANON_KEY')!,
    { global: { headers: { Authorization: authHeader } } },
  );
  const { data, error } = await client.auth.getUser();
  if (error) return null;
  return data.user;
}
